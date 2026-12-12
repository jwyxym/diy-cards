--死荫邪魔 秃鹫
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition1)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.condition2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
		local e3=Effect.CreateEffect(c)
		e3:SetDescription(aux.Stringid(id,15))
		e3:SetCategory(CATEGORY_REMOVE+CATEGORY_LEAVE_GRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e3:SetProperty(EFFECT_FLAG_DELAY)
		e3:SetCode(EVENT_TO_GRAVE)
		e3:SetRange(LOCATION_GRAVE)
		e3:SetCountLimit(1,id+o)
		e3:SetCondition(s.cl_gravecon)
		e3:SetTarget(s.cl_gravetg)
		e3:SetOperation(s.cl_graveop)
		c:RegisterEffect(e3)
		--aux: mark when released by summon procedure
		local e3a=Effect.CreateEffect(c)
		e3a:SetType(EFFECT_TYPE_SINGLE)
		e3a:SetCode(EVENT_TO_GRAVE)
		e3a:SetCondition(s.cl_markcon)
		e3a:SetOperation(s.cl_markop)
		c:RegisterEffect(e3a)
		--aux: clear flag on summon success
		local e3b=Effect.CreateEffect(c)
		e3b:SetType(EFFECT_TYPE_FIELD)
		e3b:SetCode(EVENT_SUMMON_SUCCESS)
		e3b:SetOperation(s.cl_clearop)
		c:RegisterEffect(e3b)
		--aux: clear flag on summon negated
		local e3c=Effect.CreateEffect(c)
		e3c:SetType(EFFECT_TYPE_FIELD)
		e3c:SetCode(EVENT_SUMMON_NEGATED)
		e3c:SetOperation(s.cl_clearop)
		c:RegisterEffect(e3c)
end
function s.condition1(e,tp,eg,ep,ev,re,r,rp)
	return not (Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_GRAVE,1,nil,e,tp))
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
function s.filter1(c,e,tp)
	return c:IsSetCard(0xa03) and c:IsType((TYPE_SPELL|TYPE_TRAP)) and c:IsType(TYPE_CONTINUOUS) and not c:IsForbidden()
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.filter1,tp,(LOCATION_HAND|LOCATION_DECK),0,1,nil,e,tp) end
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g2=Duel.SelectMatchingCard(tp,s.filter1,tp,(LOCATION_HAND|LOCATION_DECK),0,1,1,nil,e,tp)
	local r3=0
	for pc in aux.Next(g2) do
		if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.MoveToField(pc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then r3=r3+1 end
	end
end
function s.condition2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_GRAVE,1,nil,e,tp)
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.filter1,tp,(LOCATION_HAND|LOCATION_DECK),0,1,nil,e,tp) end
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g4=Duel.SelectMatchingCard(tp,s.filter1,tp,(LOCATION_HAND|LOCATION_DECK),0,1,1,nil,e,tp)
	local r5=0
	for pc in aux.Next(g4) do
		if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.MoveToField(pc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then r5=r5+1 end
	end
end
function s.cl_markcon(e,tp,eg,ep,ev,re,r,rp)
	return re==nil and bit.band(r,REASON_SUMMON+REASON_RELEASE)~=0
end
function s.cl_markop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id,RESET_PHASE+PHASE_END,0,1)
end
function s.cl_clearop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) then
		c:ResetFlagEffect(id)
	end
end
function s.cl_gravecon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return false end
	if eg:IsContains(c) then return false end
	if c:GetFlagEffect(id)>0 and re==nil and bit.band(r,REASON_SUMMON+REASON_RELEASE)~=0 then
		return false
	end
	return eg:IsExists(function(tc) return tc~=c end,1,nil)
end
function s.cl_fusmg(e,tp)
	return Duel.GetMatchingGroup(aux.NecroValleyFilter(function(mc)
		return mc:IsType(TYPE_MONSTER) and mc:IsCanBeFusionMaterial() and mc:IsAbleToRemove() and not mc:IsImmuneToEffect(e)
	end),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
end
function s.cl_samename(fc,tp)
	return Duel.IsExistingMatchingCard(function(sc)
		return sc:IsCode(fc:GetCode())
	end,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
end
function s.cl_fusfilter(fc,e,tp,mg,c,chkf)
	return fc:IsType(TYPE_FUSION) and fc:IsSetCard(0xa03)
		and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and not s.cl_samename(fc,tp)
		and fc:CheckFusionMaterial(mg,c,chkf)
end
function s.cl_gravetg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if not c:IsLocation(LOCATION_GRAVE) then return false end
		if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return false end
		local mg=s.cl_fusmg(e,tp)
		if not mg:IsContains(c) then return false end
		local chkf=tp
		return Duel.IsExistingMatchingCard(function(fc) return s.cl_fusfilter(fc,e,tp,mg,c,chkf) end,tp,LOCATION_EXTRA,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.cl_graveop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return end
	if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return end
	local chkf=tp
	local mg=s.cl_fusmg(e,tp)
	if not mg:IsContains(c) then return end
	local sg=Duel.GetMatchingGroup(function(fc) return s.cl_fusfilter(fc,e,tp,mg,c,chkf) end,tp,LOCATION_EXTRA,0,nil)
	if sg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,c,chkf)
	if not mat or mat:GetCount()==0 then return end
	tc:SetMaterial(mat)
	Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
