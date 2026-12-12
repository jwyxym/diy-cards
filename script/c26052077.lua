-- 幽闻诡录 扭来扭去
-- ID: 26052077
-- 字段：幽闻诡录 0x917
local s,id=GetID()
function s.initial_effect(c)
    -- 连接召唤：幻想魔族怪兽2只以上
    local e0=aux.AddLinkProcedure(c,s.lfilter,2,99)
    e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SET_AVAILABLE)
    c:EnableReviveLimit()

    -- 魔陷区的表侧表示幻想魔族怪兽当作连接素材
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
    e1:SetCode(EFFECT_EXTRA_LINK_MATERIAL)
    e1:SetRange(LOCATION_EXTRA)
    e1:SetTargetRange(LOCATION_SZONE,0)
    e1:SetValue(s.matval)
    c:RegisterEffect(e1)

    -- 召唤誓约限制
    local e1_2=Effect.CreateEffect(c)
    e1_2:SetType(EFFECT_TYPE_SINGLE)
    e1_2:SetCode(EFFECT_SPSUMMON_COST)
    e1_2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    e1_2:SetCost(s.spcost)
    e1_2:SetOperation(s.spcop)
    c:RegisterEffect(e1_2)

    -- ①：连接召唤的场合，以墓地最多2只幻想魔族为对象，当永续魔法放置
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_TOGRAVE)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetCountLimit(1,id)
    e2:SetCondition(s.plcon2)
    e2:SetTarget(s.pltg2)
    e2:SetOperation(s.plop2)
    c:RegisterEffect(e2)

    -- ②：双方回合，送墓1张永续魔法，无效对方场上1张卡效果
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_DISABLE)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_FREE_CHAIN)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+1000)
    e3:SetCost(s.discost)
    e3:SetTarget(s.distg)
    e3:SetOperation(s.disop)
    c:RegisterEffect(e3)

    -- ③：只要这张卡在场上存在，对方不能把卡除外
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_FIELD)
    e4:SetCode(EFFECT_CANNOT_REMOVE)
    e4:SetRange(LOCATION_MZONE+LOCATION_SZONE)
    e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e4:SetTargetRange(0,1)
    c:RegisterEffect(e4)
end

function s.lfilter(c) return c:IsRace(RACE_ILLUSION) end
function s.matval(e,lc,mg,c,tp)
    if e:GetHandler()~=lc then return false,nil end
    return c:IsFaceup() and (c:IsRace(RACE_ILLUSION) or c:GetOriginalRace()==RACE_ILLUSION)
        and (c:GetOriginalType()&TYPE_MONSTER)~=0, true
end
function s.spcost(e,c,tp)
    return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SUMMON)==0 and Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
end
function s.splimit(e,c) return not c:IsRace(RACE_ILLUSION) end
function s.spcop(e,tp,eg,ep,ev,re,r,rp)
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetTargetRange(1,0)
    e1:SetTarget(s.splimit)
    e1:SetReset(RESET_PHASE+PHASE_END)
    Duel.RegisterEffect(e1,tp)
    local e2=e1:Clone()
    e2:SetCode(EFFECT_CANNOT_SUMMON)
    Duel.RegisterEffect(e2,tp)
end

-- ①
function s.plcon2(e,tp,eg,ep,ev,re,r,rp) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end
function s.plfilter2(c) return c:IsRace(RACE_ILLUSION) and c:IsAbleToGrave() end
function s.pltg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.plfilter2(chkc) end
    local ft = Duel.GetLocationCount(tp,LOCATION_SZONE)
    -- 【修复】改为最多2只，因此最低1只即可发动
    if chk==0 then return ft>0
        and Duel.IsExistingTarget(s.plfilter2,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
    local g=Duel.SelectTarget(tp,s.plfilter2,tp,LOCATION_GRAVE,0,1,math.min(ft,2),nil)
end
function s.plop2(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
    if g:GetCount()>0 then
        for tc in aux.Next(g) do
            if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
                local e1=Effect.CreateEffect(e:GetHandler())
                e1:SetCode(EFFECT_CHANGE_TYPE)
                e1:SetType(EFFECT_TYPE_SINGLE)
                e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
                e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
                e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
                tc:RegisterEffect(e1)
            end
        end
    end
end

-- ②
function s.costfilter(c) return c:IsFaceup() and c:IsType(TYPE_CONTINUOUS) and c:IsAbleToGraveAsCost() end
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_SZONE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_SZONE,0,1,1,nil)
    Duel.SendtoGrave(g,REASON_COST)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsFaceup() end
    if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
        -- 无效效果
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_DISABLE)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e1)
        
        if tc:IsType(TYPE_MONSTER) then
            local e2=Effect.CreateEffect(c)
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_DISABLE_EFFECT)
            e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            tc:RegisterEffect(e2)
            
            -- 不能作为 4 种素材的限制
            local e3=Effect.CreateEffect(c)
            e3:SetType(EFFECT_TYPE_SINGLE)
            e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
            e3:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
            e3:SetRange(LOCATION_MZONE)
            e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            e3:SetValue(1)
            tc:RegisterEffect(e3)
            
            local e4=e3:Clone()
            e4:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
            e4:SetValue(1)
            tc:RegisterEffect(e4)
            
            local e5=e3:Clone()
            e5:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
            tc:RegisterEffect(e5)
            
            local e6=e3:Clone()
            e6:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
            tc:RegisterEffect(e6)
        end
    end
end