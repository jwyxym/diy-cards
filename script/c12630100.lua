-- 阿尔戈☆群星-月光之库伊斯
local s,id=GetID()
local SET_ARGOSTARS=0x1c1

function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SUMMON+CATEGORY_ATKCHANGE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.sumcon1)
    e1:SetCost(s.sumcost1)
    e1:SetTarget(s.sumtg1)
    e1:SetOperation(s.sumop1)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOGRAVE)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+100)
    e2:SetTarget(s.tgtg2)
    e2:SetOperation(s.tgop2)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_SSET)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+200)
    e3:SetCost(aux.bfgcost)
    e3:SetTarget(s.sstg3)
    e3:SetOperation(s.ssop3)
    c:RegisterEffect(e3)
end

function s.sumcon1(e,tp,eg,ep,ev,re,r,rp)
    local ph=Duel.GetCurrentPhase()
    if Duel.GetTurnPlayer()~=tp then return false end
    if ph~=PHASE_MAIN1 and ph~=PHASE_MAIN2 then return false end
    return Duel.IsExistingMatchingCard(Card.IsType,tp,0,LOCATION_MZONE,1,nil,TYPE_MONSTER)
end

function s.sumcost1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return true end
    Duel.ConfirmCards(1-tp,c)
    Duel.ShuffleHand(tp)
end

function s.sumfilter1(c)
    return c:IsSetCard(SET_ARGOSTARS) and c:IsType(TYPE_MONSTER)
        and c:IsSummonable(true,nil)
end

function s.sumtg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.sumfilter1,tp,LOCATION_HAND,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,tp,LOCATION_HAND)
    if Duel.IsExistingMatchingCard(aux.nzatk,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then
        Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,nil,1,0,0)
    end
end

function s.sumop1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
    local g=Duel.SelectMatchingCard(tp,s.sumfilter1,tp,LOCATION_HAND,0,1,1,nil)
    if #g==0 then return end
    local tc=g:GetFirst()
    Duel.Summon(tp,tc,true,nil)
    local ag=Duel.GetMatchingGroup(aux.nzatk,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
    if #ag>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
        local sg=ag:Select(tp,1,1,nil)
        local ac=sg:GetFirst()
        if ac then
            Duel.HintSelection(sg)
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_UPDATE_ATTACK)
            e1:SetValue(-1000)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            ac:RegisterEffect(e1)
        end
    end
end

function s.tgfilter2(c)
    return c:IsSetCard(SET_ARGOSTARS) and c:IsAbleToGrave()
end

function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.tgfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end

function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.tgfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoGrave(g,REASON_EFFECT)
    end
end

function s.ssfilter3(c,tp)
    return c:IsSetCard(SET_ARGOSTARS)
        and c:IsAllTypes(TYPE_TRAP+TYPE_CONTINUOUS)
        and c:IsSSetable()
end

function s.sstg3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
            and Duel.IsExistingMatchingCard(s.ssfilter3,tp,LOCATION_GRAVE,0,1,nil,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_GRAVE)
end

function s.ssop3(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local g=Duel.SelectMatchingCard(tp,s.ssfilter3,tp,LOCATION_GRAVE,0,1,1,nil,tp)
    if #g>0 then
        local tc=g:GetFirst()
        Duel.SSet(tp,tc,tp,false)
        if tc:IsLocation(LOCATION_SZONE) then
            Duel.ChangePosition(tc,POS_FACEUP)
        end
    end
end