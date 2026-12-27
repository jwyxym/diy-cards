local s,id=GetID()
local id_inf = 58850000
local id_rabbit = 58850200

function s.is_dream_mentioned(c)
    local code=c:GetCode()
    return code==id_inf or aux.IsCodeListed(c, id_inf)
        or code==58850065 or code==58850015 or code==58850055
        or code==58850045 or code==58850075
end

function s.initial_effect(c)
    aux.AddCodeList(c, id_inf, id_rabbit)

    -- 装备限制：风属性且念动力族·幻想魔族
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_SINGLE)
    e0:SetCode(EFFECT_EQUIP_LIMIT)
    e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetValue(s.eqlimit)
    c:RegisterEffect(e0)

    -- ①：以自己场上1只风属性且念动力族·幻想魔族怪兽为对象才能发动。把这张卡装备。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_EQUIP)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ③：自己的主要阶段，把场上表侧表示的这张卡和装备怪兽除外（COST），卡组特召光念动力效果无效（1回合1次）
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCountLimit(1,id)
    e3:SetCost(s.cost3)
    e3:SetTarget(s.tg3)
    e3:SetOperation(s.op3)
    c:RegisterEffect(e3)
end

function s.eqlimit(e,c)
    return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WIND)
        and (c:IsRace(RACE_PSYCHO) or c:IsRace(RACE_ILLUSION))
end
function s.eqfilter1(c)
    return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WIND)
        and (c:IsRace(RACE_PSYCHO) or c:IsRace(RACE_ILLUSION))
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.eqfilter1(chkc) end
    if chk==0 then return Duel.IsExistingTarget(s.eqfilter1,tp,LOCATION_MZONE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
    Duel.SelectTarget(tp,s.eqfilter1,tp,LOCATION_MZONE,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=Duel.GetFirstTarget()
    if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
        if Duel.Equip(tp,c,tc) then
            s.addeq(tc,c)
        end
    end
end

-- ②：赋予装备怪兽效果，1回合最多使用3次
function s.addeq(tc,ec)
    if tc:GetFlagEffect(id)>0 then return end
    local e2=Effect.CreateEffect(ec)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_CHAINING)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(3) -- 1回合最多3次
    e2:SetLabelObject(ec)
    e2:SetCondition(s.con2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    e2:SetReset(RESET_EVENT+RESETS_STANDARD)
    tc:RegisterEffect(e2)
    tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
    local tc=e:GetHandler()
    local ec=e:GetLabelObject()
    if not ec or not ec:IsFaceup() or ec:GetEquipTarget()~=tc then return false end
    local rc=re:GetHandler()
    return rc and rc~=tc and rc~=ec
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local rc=re:GetHandler()
        return rc and rc:IsAbleToRemove()
    end
    local g=Group.FromCards(re:GetHandler())
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local rc=re:GetHandler()
    if rc and rc:IsAbleToRemove() then
        Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
    end
    -- 自己场上有「「理想」的兔子洞」的场合，可以从卡组把1张「梦想无限大！」或记述卡除外
    if Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(id_rabbit) end,tp,LOCATION_ONFIELD,0,1,nil)
        and Duel.IsExistingMatchingCard(function(c) return c:IsAbleToRemove() and s.is_dream_mentioned(c) end,tp,LOCATION_DECK,0,1,nil) then
        if Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
            local g=Duel.SelectMatchingCard(tp,function(c) return c:IsAbleToRemove() and s.is_dream_mentioned(c) end,tp,LOCATION_DECK,0,1,1,nil)
            if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
        end
    end
end

function s.cost3(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    local tc=c:GetEquipTarget()
    if chk==0 then
        return tc and tc:IsFaceup() and c:IsFaceup()
            and c:IsAbleToRemoveAsCost() and tc:IsAbleToRemoveAsCost()
    end
    local g=Group.FromCards(c,tc)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.spfilter3(c,e,tp)
    return c:IsRace(RACE_PSYCHO) and c:IsAttribute(ATTRIBUTE_LIGHT)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.spfilter3,tp,LOCATION_DECK,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.op3(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter3,tp,LOCATION_DECK,0,1,1,nil,e,tp)
    if #g>0 then
        local sc=g:GetFirst()
        if Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)~=0 then
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_DISABLE)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD)
            sc:RegisterEffect(e1)
            local e2=e1:Clone()
            e2:SetCode(EFFECT_DISABLE_EFFECT)
            sc:RegisterEffect(e2)
        end
    end
end