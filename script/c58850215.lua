local s,id=GetID()
local id_inf = 58850000
local id_love = 58850085

function s.is_dream_mentioned(c)
    return c:IsCode(id_inf) or aux.IsCodeListed(c, id_inf)
end

function s.initial_effect(c)
    c:EnableReviveLimit()
    aux.AddCodeList(c, id_love, id_inf)

    -- ①：仪式召唤成功，场上魔陷全部除外，抽自己卡被除外数量的卡
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.con1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ②：自己场上的念动力族怪兽成为效果对象时，丢1手卡，那个效果无效并除外，之后可选除外区念动力族特召
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_HANDES+CATEGORY_DISABLE+CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_BECOME_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.con2)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)

    -- ③：属性叠加除外区记述梦想无限大怪兽的属性
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e3:SetRange(LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED)
    e3:SetCode(EFFECT_CHANGE_ATTRIBUTE)
    e3:SetLabel(c:GetAttribute())
    e3:SetValue(s.attrval)
    c:RegisterEffect(e3)
end

function s.con1(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end

function s.rmfilter(c)
    return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToRemove()
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,0,LOCATION_ONFIELD)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
    if #g==0 then return end

    -- 先记录自己场上的魔陷数量
    local count=0
    for tc in aux.Next(g) do
        if tc:IsControler(tp) then
            count=count+1
        end
    end

    local rg=g:Clone()
    if Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)>0 then
        if count>0 then
            Duel.Draw(tp,count,REASON_EFFECT)
        end
    end
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(function(c)
        return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_PSYCHO)
    end,1,nil)
end

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil)
    end
    Duel.DiscardHand(tp,Card.IsDiscardable,1,1,nil,REASON_COST+REASON_DISCARD)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsChainDisablable(ev) or Duel.IsChainNegatable(ev)
    end
    Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,0,0)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
    if Duel.IsChainDisablable(ev) then
        Duel.NegateActivation(ev)
    elseif Duel.IsChainNegatable(ev) then
        Duel.NegateEffect(ev)
    end

    local rc=re:GetHandler()
    if rc and rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then
        Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
    elseif rc and not rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then
        Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
    end

    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(function(c)
            return c:IsRace(RACE_PSYCHO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
        end,tp,LOCATION_REMOVED,0,1,nil) then
        if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
            local g=Duel.SelectMatchingCard(tp,function(c)
                return c:IsRace(RACE_PSYCHO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
            end,tp,LOCATION_REMOVED,0,1,1,nil)
            if #g>0 then
                Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
            end
        end
    end
end

function s.attrval(e,c)
    local base=e:GetLabel()
    local attr=base
    local tp=e:GetHandler():GetControler()
    local rg=Duel.GetMatchingGroup(s.is_dream_mentioned,tp,LOCATION_REMOVED,0,nil)
    for tc in aux.Next(rg) do
        attr=bit.bor(attr,tc:GetAttribute())
    end
    return attr
end