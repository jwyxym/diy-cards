--拉比林斯迷宫欢送欢送大欢送
local s,id=GetID()
function s.initial_effect(c)
    --Activate
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOGRAVE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
    e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_SINGLE)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
    --Return to deck and set
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+EFFECT_COUNT_CODE_SINGLE)
    e2:SetCost(s.tdcost)
    e2:SetTarget(s.tdtg)
    e2:SetOperation(s.tdop)
    c:RegisterEffect(e2)
end

--Target for effect 1
function s.tgfilter(c,e,tp)
    return c:IsAbleToGrave() and Duel.IsExistingTarget(s.setfilter1,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,c,e,tp)
end
function s.setfilter1(c,cc,e,tp)
    return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable() and (Duel.GetLocationCount(tp,LOCATION_SZONE)>0 or c:IsType(TYPE_FIELD))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return false end
    if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,e,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g1=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil,e,tp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local g2=Duel.SelectTarget(tp,s.setfilter1,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,g1:GetFirst(),e,tp)
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g1,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g2,1,0,0)
    e:SetCategory(CATEGORY_TOGRAVE)
end

--Operation for effect 1
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local tg=Duel.GetTargetsRelateToChain()
    local tc1=tg:Filter(Card.IsLocation,nil,LOCATION_ONFIELD):GetFirst()
    local tc2=tg:Filter(Card.IsLocation,nil,LOCATION_GRAVE):GetFirst()
    if tc1 and Duel.SendtoGrave(tc1,REASON_EFFECT)~=0 and tc1:IsLocation(LOCATION_GRAVE) and tc2 then
        Duel.SSet(tp,tc2)
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_CANNOT_TRIGGER)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        e1:SetValue(1)
        tc2:RegisterEffect(e1)
    end
end

--Cost for effect 2
function s.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() end
    Duel.SendtoDeck(e:GetHandler(),nil,0,REASON_COST)
end

--Target for effect 2
function s.setfilter(c,tp,rc)
    if rc and rc:IsCode(c:GetCode()) then return false end
    return c:IsSetCard(0x17e) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,nil)
            and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_ONFIELD)
end

--Operation for effect 2
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
    local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,1,nil)
    if #g>0 then
        local tc=g:GetFirst()
        if Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_HAND) then
            local g2=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_DECK,0,nil,tp,tc)
            if #g2>0 then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
                local sg=g2:Select(tp,1,1,nil)
                if #sg>0 then
                    local sc=sg:GetFirst()
                    Duel.SSet(tp,sc)
                    --Allow the set card to be activated in the same turn
                    local e1=Effect.CreateEffect(e:GetHandler())
                    e1:SetType(EFFECT_TYPE_SINGLE)
                    e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
                    e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
                    e1:SetReset(RESET_EVENT+RESETS_STANDARD)
                    sc:RegisterEffect(e1)
                end
            end
        end
    end
end