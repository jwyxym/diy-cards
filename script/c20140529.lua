local s,id,o=GetID()
s.has_text_type=TYPE_SPIRIT
function s.initial_effect(c)
	if not s.global_check then
		s.global_check=true
		local ge=Effect.CreateEffect(c)
		ge:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge:SetCode(EVENT_TO_HAND)
		ge:SetOperation(s.checkop)
		Duel.RegisterEffect(ge,0)
	end
	local e0=Effect.CreateEffect(c)
	e0:SetCategory(CATEGORY_SUMMON+CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e0:SetCost(s.actcost)
	e0:SetOperation(s.activate)
	c:RegisterEffect(e0)
	local eh=Effect.CreateEffect(c)
	eh:SetDescription(aux.Stringid(id,3))
	eh:SetType(EFFECT_TYPE_SINGLE)
	eh:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	eh:SetCondition(s.handcon)
	c:RegisterEffect(eh)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCost(aux.bfgcost)
	e3:SetCondition(s.gycon)
	e3:SetTarget(s.gytg)
	e3:SetOperation(s.gyop)
	c:RegisterEffect(e3)
end
function s.retfilter(c)
	return c:IsPreviousLocation(LOCATION_ONFIELD)
end
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	if not eg:IsExists(s.retfilter,1,nil) then return end
	if Duel.GetFlagEffect(0,id)==0 then Duel.RegisterFlagEffect(0,id,RESET_PHASE+PHASE_END,0,1) end
	if Duel.GetFlagEffect(1,id)==0 then Duel.RegisterFlagEffect(1,id,RESET_PHASE+PHASE_END,0,1) end
end
function s.handcon(e)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),id)>0
end
function s.illfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_ILLUSION) and c:IsSummonable(true,nil)
end
function s.monolyn_activation(tp,source,e)
	if Duel.GetMatchingGroupCount(s.illfilter,tp,LOCATION_HAND,0,nil)>0
		and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
		local tg=Duel.SelectMatchingCard(tp,s.illfilter,tp,LOCATION_HAND,0,1,1,nil):GetFirst()
		if tg then
			local ea=Effect.CreateEffect(source)
			ea:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			ea:SetCode(EVENT_SUMMON_SUCCESS)
			ea:SetOperation(s.after_summon)
			ea:SetLabelObject(tg)
			ea:SetReset(RESET_PHASE+PHASE_END)
			Duel.RegisterEffect(ea,tp)
			local eb=Effect.CreateEffect(source)
			eb:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			eb:SetCode(EVENT_SUMMON_NEGATED)
			eb:SetOperation(s.reset_listener)
			eb:SetLabelObject(ea)
			eb:SetReset(RESET_PHASE+PHASE_END)
			Duel.RegisterEffect(eb,tp)
			Duel.Summon(tp,tg,true,nil)
		end
	end
end
function s.register_return(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(1104)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e1:SetTarget(s.endtg)
	e1:SetOperation(s.endop)
	c:RegisterEffect(e1)
end
function s.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	s.register_return(e:GetHandler())
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	s.monolyn_activation(tp,e:GetHandler(),e)
end
function s.addfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x2b0f) and c:IsAbleToHand()
end
function s.after_summon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	if tc~=e:GetLabelObject() then return end
	e:Reset()
	if tc:IsType(TYPE_SPIRIT)
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.addfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.addfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
			Duel.ShuffleHand(tp)
		end
	end
end
function s.reset_listener(e,tp,eg,ep,ev,re,r,rp)
	local e1=e:GetLabelObject()
	if e1 then e1:Reset() end
	e:Reset()
end
function s.endtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
function s.endop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
function s.spiritfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPIRIT)
end
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.spiritfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
function s.gyfilter(c)
	return c:IsSetCard(0x2b0f) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_DECK,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
		Duel.ShuffleHand(tp)
	end
end
