--无底沼的界碑
local s,id,o=GetID()
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetCategory(CATEGORY_SSET)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e0:SetOperation(s.cl_a_op)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EFFECT_DESTROY_REPLACE)
	e1:SetRange(LOCATION_SZONE)
	e1:SetValue(s.repval3)
	e1:SetTarget(s.reptg1)
	e1:SetOperation(s.repop1)
	c:RegisterEffect(e1)
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SSET+CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.cl_endtg)
	e3:SetOperation(s.cl_endop)
	c:RegisterEffect(e3)
end
function s.cl_a_filter(c)
    return c:IsSetCard(0xa06) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end

function s.cl_a_op(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
    local g=Duel.GetMatchingGroup(s.cl_a_filter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
    if g:GetCount()==0 then return end
    if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local sg=g:Select(tp,1,1,nil)
    local tc=sg:GetFirst()
    if not tc then return end
    if Duel.SSet(tp,tc)~=0 and tc:IsType(TYPE_TRAP) then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetDescription(aux.Stringid(id,1))
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
        e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        tc:RegisterEffect(e1)
    end
end
function s.filter1(c,e,tp)
	return c:IsSetCard(0xa06)
end
function s.repfilter2(c,tp)
	return c:IsControler(tp) and c:IsOnField() and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE) and s.filter1(c,nil,tp)
end
function s.repval3(e,c)
	return s.repfilter2(c,e:GetHandlerPlayer())
end
function s.reptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(s.repfilter2,1,nil,tp) and e:GetHandler():IsAbleToDeckOrExtraAsCost() end
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function s.repop1(e,tp,eg,ep,ev,re,r,rp)
	Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_REPLACE)
end
function s.cl_endfilter(c,tp)
    return c:IsControler(tp) and c:IsSetCard(0xa06) and c:IsType(TYPE_SPELL+TYPE_TRAP)
        and (not c:IsLocation(LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE) or c:IsFaceup())
end

function s.cl_endtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    local onf=LOCATION_ONFIELD+LOCATION_FZONE
    local gy=LOCATION_GRAVE+LOCATION_REMOVED
    local full=Duel.GetLocationCount(tp,LOCATION_SZONE)<=0
    if chkc then
        return chkc:IsLocation(onf+gy) and s.cl_endfilter(chkc,tp)
    end
    if chk==0 then
        if full then
            return Duel.IsExistingTarget(s.cl_endfilter,tp,onf,0,1,nil,tp)
        end
        return Duel.IsExistingTarget(s.cl_endfilter,tp,onf+gy,0,1,nil,tp)
    end
    if full then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
        Duel.SelectTarget(tp,s.cl_endfilter,tp,onf,0,1,1,nil,tp)
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
        Duel.SelectTarget(tp,s.cl_endfilter,tp,gy,0,0,2,nil,tp)
    else
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
        Duel.SelectTarget(tp,s.cl_endfilter,tp,onf+gy,0,1,3,nil,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_SZONE)
end

function s.cl_endop(e,tp,eg,ep,ev,re,r,rp)
    local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
    if not tg then return end
    local g=tg:Filter(Card.IsRelateToEffect,nil,e)
    if g:GetCount()==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local sg=g:Select(tp,1,1,nil)
    local sc=sg:GetFirst()
    if not sc then return end
    local rg=g:Clone()
    rg:Sub(sg)
    if rg:GetCount()>0 then
        Duel.SendtoDeck(rg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
    end
    if not sc:IsRelateToEffect(e) then return end
    if sc:IsLocation(LOCATION_ONFIELD+LOCATION_FZONE) then
        if sc:IsFaceup() then
            Duel.ChangePosition(sc,POS_FACEDOWN_DEFENSE)
        end
    elseif Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
        Duel.SSet(tp,sc)
    end
end
