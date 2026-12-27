local s,id,o=GetID()
s.has_text_type=TYPE_SPIRIT
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetCategory(CATEGORY_SUMMON)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e0:SetCost(s.actcost)
	e0:SetOperation(s.activate)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetCategory(CATEGORY_RELEASE+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.retcon)
	e1:SetCost(s.retcost)
	e1:SetTarget(s.rettg)
	e1:SetOperation(s.retop)
	c:RegisterEffect(e1)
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
function s.after_summon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	if tc~=e:GetLabelObject() then return end
	e:Reset()
	if tc:IsType(TYPE_SPIRIT) then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e1:SetRange(LOCATION_MZONE)
		e1:SetValue(aux.tgoval)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
function s.reset_listener(e,tp,eg,ep,ev,re,r,rp)
	local e1=e:GetLabelObject()
	if e1 then e1:Reset() end
	e:Reset()
end
function s.retfilter(c)
	return c:IsPreviousLocation(LOCATION_ONFIELD)
end
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.retfilter,1,nil)
end
function s.relfilter(c)
	return (c:IsSetCard(0x2b0f) and c:IsType(TYPE_MONSTER) or c:IsType(TYPE_SPIRIT))
		and c:IsReleasable() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
function s.retcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetReleaseGroup(tp,true):Filter(s.relfilter,nil)
	local max=math.min(g:GetCount(),Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD))
	if chk==0 then return max>0 end
	if max==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local sg=g:Select(tp,1,max,nil)
	if not sg or sg:GetCount()==0 then return end
	local hg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
	local fg=sg-hg
	if hg:GetCount()>0 then Duel.ConfirmCards(1-tp,hg) end
	if fg:GetCount()>0 then Duel.HintSelection(fg) end
	if hg:GetCount()>0 then Duel.ShuffleHand(tp) end
	sg:KeepAlive()
	e:SetLabelObject(sg)
end
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local g=Duel.GetReleaseGroup(tp,true):Filter(s.relfilter,nil)
		return g:GetCount()>0 and Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0
	end
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local sg=e:GetLabelObject()
	if not sg or sg:GetCount()==0 then return end
	local ct=Duel.Release(sg,REASON_EFFECT)
	if ct==0 then return end
	local og=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
	if og:GetCount()<ct then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tg=og:Select(tp,ct,ct,nil)
	if tg:GetCount()>0 then
		Duel.HintSelection(tg)
		Duel.SendtoGrave(tg,REASON_EFFECT)
	end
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
