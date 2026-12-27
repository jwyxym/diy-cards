local s,id,o=GetID()
s.has_text_type=TYPE_SPIRIT
local USED=id+o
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
	e0:SetCategory(CATEGORY_SUMMON+CATEGORY_TOHAND)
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
function s.after_summon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	if tc~=e:GetLabelObject() then return end
	e:Reset()
	if not tc:IsType(TYPE_SPIRIT) then return end
	if Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
		for tc2 in aux.Next(g) do
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_ADD_TYPE)
			e1:SetValue(TYPE_SPIRIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc2:RegisterEffect(e1)
		end
		g:KeepAlive()
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetCountLimit(1)
		e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e2:SetLabelObject(g)
		e2:SetCondition(s.spreturncon)
		e2:SetOperation(s.return_spirits)
		Duel.RegisterEffect(e2,tp)
	end
end
function s.spreturncon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	if g and g:Filter(Card.IsLocation,nil,LOCATION_MZONE):GetCount()>0 then return true end
	e:Reset()
	return false
end
function s.return_spirits(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	local g=e:GetLabelObject()
	if not g then
		e:Reset()
		return
	end
	local sg=g:Filter(Card.IsLocation,nil,LOCATION_MZONE)
	if sg:GetCount()>0 then
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
	if g:Filter(Card.IsLocation,nil,LOCATION_MZONE):GetCount()==0 then
		e:Reset()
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
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	s.register_tribute_permission(tp,e:GetHandler())
end
function s.extra_filter(e,c)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),USED)==0 and c:IsType(TYPE_MONSTER)
end
function s.add_extra(tc)
	if tc:GetFlagEffect(id+o*3)>0 then return end
	tc:RegisterFlagEffect(id+o*3,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	local e1=Effect.CreateEffect(tc)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetTarget(s.extra_filter)
	e1:SetValue(POS_FACEUP_ATTACK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1,true)
end
function s.addcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(tp,USED)==0
		and eg:IsExists(function(c) return c:IsType(TYPE_SPIRIT) and c:IsLocation(LOCATION_HAND) and c:IsControler(tp) end,1,nil)
end
function s.addop(e,tp,eg,ep,ev,re,r,rp)
	for tc in aux.Next(eg) do
		if tc:IsType(TYPE_SPIRIT) and tc:IsLocation(LOCATION_HAND) and tc:IsControler(tp) then
			s.add_extra(tc)
		end
	end
end
function s.usedcon(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,USED)~=0 then return false end
	if bit.band(r,REASON_SUMMON+REASON_MATERIAL)~=(REASON_SUMMON+REASON_MATERIAL) then return false end
	return eg:IsExists(function(c) return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(1-tp) end,1,nil)
end
function s.usedop(e,tp,eg,ep,ev,re,r,rp)
	Duel.RegisterFlagEffect(tp,USED,RESET_PHASE+PHASE_END,0,1)
end
function s.register_tribute_permission(tp,src)
	local hg=Duel.GetMatchingGroup(function(c) return c:IsType(TYPE_SPIRIT) and c:IsLocation(LOCATION_HAND) end,tp,LOCATION_HAND,0,nil)
	for tc in aux.Next(hg) do s.add_extra(tc) end
	local ea=Effect.CreateEffect(src)
	ea:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ea:SetCode(EVENT_TO_HAND)
	ea:SetCondition(s.addcon)
	ea:SetOperation(s.addop)
	ea:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(ea,tp)
	local eu=Effect.CreateEffect(src)
	eu:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	eu:SetCode(EVENT_RELEASE)
	eu:SetCondition(s.usedcon)
	eu:SetOperation(s.usedop)
	eu:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(eu,tp)
end
