-- ENIS·克里斯塔利娜
-- ID: 12960011
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    
    -- 手写特召手续
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetCondition(s.spcon)
    e0:SetTarget(s.sptg)
    e0:SetOperation(s.spop)
    c:RegisterEffect(e0)
    
    -- 防死苏/超融合拦截
    local e00=Effect.CreateEffect(c)
    e00:SetType(EFFECT_TYPE_SINGLE)
    e00:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e00:SetCode(EFFECT_SPSUMMON_CONDITION)
    e00:SetValue(s.fuslimit) 
    c:RegisterEffect(e00)

    -- ① 特召成功，贴永续陷阱，除外对方墓地
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tgtg1)
    e1:SetOperation(s.tgop1)
    c:RegisterEffect(e1)

    -- ② 抗性
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCode(EFFECT_IMMUNE_EFFECT)
    e2:SetValue(s.immval)
    c:RegisterEffect(e2)
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e3:SetValue(s.indval)
    c:RegisterEffect(e3)

    -- ③ 回收并特召
    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
    e4:SetType(EFFECT_TYPE_QUICK_O)
    e4:SetCode(EVENT_FREE_CHAIN)
    e4:SetRange(LOCATION_MZONE)
    e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e4:SetCountLimit(1,id+1000)
    e4:SetTarget(s.tgtg4)
    e4:SetOperation(s.tgop4)
    c:RegisterEffect(e4)
end

function s.fuslimit(e,se,sp,st)
    return se and se:GetHandler()==e:GetHandler()
end

-- 素材过滤
function s.spfilter1(c) 
    return c:IsSetCard(0x918) and c:IsRace(RACE_DRAGON) and (c:IsAbleToDeck() or c:IsAbleToExtraAsCost()) 
end
function s.spfilter2(c) 
    return c:IsAttack(100) and c:IsLevel(1) and c:IsAttribute(ATTRIBUTE_LIGHT) and (c:IsAbleToDeck() or c:IsAbleToExtraAsCost()) 
end
function s.allmatfilter(c) 
    return s.spfilter1(c) or s.spfilter2(c) 
end

function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    local mg=Duel.GetMatchingGroup(s.allmatfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
    return mg:IsExists(s.spfilter1,1,nil) and mg:FilterCount(s.spfilter2,nil)>=2
end

-- 【核心修复】使用 SelectSubGroup 一次性选齐，绝不丢失
function s.fselect(g,tp)
    return g:IsExists(s.spfilter1,1,nil) 
       and g:FilterCount(s.spfilter2,nil)>=2
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    if chk==0 then return true end
    local mg=Duel.GetMatchingGroup(s.allmatfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local sg=mg:SelectSubGroup(tp,s.fselect,false,3,99)
    if sg and sg:GetCount()>=3 then
        sg:KeepAlive()
        e:SetLabelObject(sg)
        return true
    end
    return false
end

function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if not g or g:GetCount()<3 then return end
    local graveyard=g:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
    local onfield=g:Filter(Card.IsLocation,nil,LOCATION_ONFIELD)
    if #graveyard>0 then Duel.SendtoDeck(graveyard,nil,SEQ_DECKSHUFFLE,REASON_SPSUMMON) end
    if #onfield>0 then Duel.SendtoDeck(onfield,nil,SEQ_DECKSHUFFLE,REASON_SPSUMMON) end
    g:DeleteGroup()
end

-- ①
function s.tgtg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 
        and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_TRAP) and c:IsType(TYPE_CONTINUOUS) end,tp,LOCATION_DECK,0,1,nil) end
end
function s.tgop1(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_TRAP) and c:IsType(TYPE_CONTINUOUS) end,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        local tc=g:GetFirst()
        if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
            if Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) 
                and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
                local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
                if #sg>0 then Duel.Remove(sg,POS_FACEUP,REASON_EFFECT) end
            end
        end
    end
end

-- ②
function s.immval(e,te)
    return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and (te:IsActiveType(TYPE_SPELL) or te:IsActiveType(TYPE_TRAP))
end
function s.indval(e,re,rp)
    if rp~=e:GetHandlerPlayer() and re and re:IsActiveType(TYPE_MONSTER) then
        local r = re:GetCode()
        if r==CATEGORY_DESTROY or r==CATEGORY_REMOVE then return true end
    end
    return false
end

-- ③
function s.thfilter(c) 
    return c:IsSetCard(0x918) and c:IsAbleToHand() 
end
function s.spfilter3(c,e,tp)
    return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.tgtg4(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
end
function s.tgop4(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
        
        if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
            and Duel.IsExistingMatchingCard(s.spfilter3,tp,LOCATION_HAND,0,1,nil,e,tp) then
            Duel.BreakEffect()
            local sg=Duel.SelectMatchingCard(tp,s.spfilter3,tp,LOCATION_HAND,0,1,1,nil,e,tp)
            if #sg>0 then
                Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
            end
        end
    end
end