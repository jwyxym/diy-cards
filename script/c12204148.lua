--缚灵蛛母
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddLinkProcedure(c,nil,2)
	c:EnableReviveLimit()
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
		-- ②：不处于连接状态时，自己主要阶段的起动效果
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,1))
		e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE)
		e2:SetType(EFFECT_TYPE_IGNITION)
		e2:SetCode(EVENT_FREE_CHAIN)
		e2:SetRange(LOCATION_MZONE)
		e2:SetCountLimit(1,id+1)
		e2:SetCondition(s.cl_igncon)
		e2:SetCost(s.cl_spcost)
		e2:SetTarget(s.cl_sptg)
		e2:SetOperation(s.cl_spop)
		c:RegisterEffect(e2)
		-- ②：处于连接状态时，复制前面的效果，覆盖效果类型、事件与发动条件（变为二速）
		local e3=e2:Clone()
		e3:SetType(EFFECT_TYPE_QUICK_O)
		e3:SetCode(EVENT_FREE_CHAIN)
		e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
		e3:SetCondition(s.cl_quiccon)
		c:RegisterEffect(e3)
end
function s.filter1(c,e,tp)
	return c:IsSetCard(0xa09) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter1,tp,(LOCATION_DECK|LOCATION_GRAVE),0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,(LOCATION_DECK|LOCATION_GRAVE))
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g2=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter1),tp,(LOCATION_DECK|LOCATION_GRAVE),0,1,1,nil,e,tp)
	local r3=0
	if #g2>0 then
		r3=Duel.SendtoHand(g2,nil,REASON_EFFECT)
		if r3>0 then Duel.ConfirmCards(1-tp,g2) end
	end
end
function s.cl_igncon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsLinkState()
end
function s.cl_quiccon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLinkState()
end
function s.cl_spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
function s.cl_spfilter(c,e,tp)
	return c:IsSetCard(0xa09) and c:IsType(TYPE_MONSTER) and not c:IsCode(12204148)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.cl_sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
function s.cl_disfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_splimit(e,c,tp,sumtp,sumpos)
	if not c then return false end
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_INSECT) and not c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.cl_splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	local ct=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ct<=0 then return end
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=1 end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,e,tp)
	if g:GetCount()==0 then return end
	if g:GetCount()>ct then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		g=g:Select(tp,ct,ct,nil)
	end
	if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	local sg=Duel.GetMatchingGroup(s.cl_disfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,nil)
	if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(12204148,2)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local tc=Duel.SelectMatchingCard(tp,s.cl_disfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,1,1,nil):GetFirst()
		if tc then
			local er1=Effect.CreateEffect(c)
			er1:SetType(EFFECT_TYPE_SINGLE)
			er1:SetCode(EFFECT_DISABLE)
			er1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(er1)
			local er2=Effect.CreateEffect(c)
			er2:SetType(EFFECT_TYPE_SINGLE)
			er2:SetCode(EFFECT_DISABLE_EFFECT)
			er2:SetValue(RESET_TURN_SET)
			er2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(er2)
		end
	end
end
