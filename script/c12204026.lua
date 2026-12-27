--缚灵蛛仔
local s,id,o=GetID()
function s.initial_effect(c)
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e1:SetType(EFFECT_TYPE_QUICK_O)
		e1:SetCode(EVENT_FREE_CHAIN)
		e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
		e1:SetCountLimit(1,id)
		e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
		e1:SetCondition(s.cl_spcon)
		e1:SetTarget(s.cl_sptg)
		e1:SetOperation(s.cl_spop)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e2:SetRange(LOCATION_MZONE)
		e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
		e2:SetTarget(s.cl_attrtg)
		e2:SetValue(ATTRIBUTE_EARTH)
		c:RegisterEffect(e2)
		local e3=Effect.CreateEffect(c)
		e3:SetDescription(aux.Stringid(id,1))
		e3:SetCategory(CATEGORY_DISABLE)
		e3:SetType(EFFECT_TYPE_QUICK_O)
		e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
		e3:SetCode(EVENT_CHAINING)
		e3:SetRange(LOCATION_MZONE)
		e3:SetCountLimit(1,id+1)
		e3:SetCondition(s.cl_negcon)
		e3:SetCost(s.cl_negcost)
		e3:SetTarget(s.cl_negtg)
		e3:SetOperation(s.cl_negop)
		c:RegisterEffect(e3)
end
function s.cl_linkfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_LINK)
end
function s.cl_linkzones(tp)
	local zones=0
	for tc in aux.Next(Duel.GetMatchingGroup(s.cl_linkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)) do
		zones=bit.bor(zones,tc:GetLinkedZone(tp))
	end
	return zones
end
function s.cl_freezones(tp)
	local zones=s.cl_linkzones(tp)
	if zones==0 then return 0 end
	return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zones)
end
function s.cl_spcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function s.cl_sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local zones=s.cl_linkzones(tp)
		return zones~=0 and s.cl_freezones(tp)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zones)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.cl_spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local zones=s.cl_linkzones(tp)
	if zones==0 then return end
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zones)
end
function s.cl_attrtg(e,ec)
	local h=e:GetHandler()
	return ec:IsFaceup() and ec:IsType(TYPE_LINK) and ec:GetLinkedGroup():IsContains(h)
end
function s.cl_negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not re then return false end
	if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return false end
	if not Duel.IsChainNegatable(ev) then return false end
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	return c:IsLinkState()
end
function s.cl_negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
function s.cl_negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.cl_negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end
function s.cl_linkfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_LINK)
end
function s.cl_linkzones(tp)
	local zones=0
	for tc in aux.Next(Duel.GetMatchingGroup(s.cl_linkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)) do
		zones=bit.bor(zones,tc:GetLinkedZone(tp))
	end
	return zones
end
function s.cl_freezones(tp)
	local zones=s.cl_linkzones(tp)
	if zones==0 then return 0 end
	return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zones)
end
function s.cl_spcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function s.cl_sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local zones=s.cl_linkzones(tp)
		return zones~=0 and s.cl_freezones(tp)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zones)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.cl_spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local zones=s.cl_linkzones(tp)
	if zones==0 then return end
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zones)
end
function s.cl_attrtg(e,ec)
	local h=e:GetHandler()
	return ec:IsFaceup() and ec:IsType(TYPE_LINK) and ec:GetLinkedGroup():IsContains(h)
end
function s.cl_negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not re then return false end
	if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return false end
	if not Duel.IsChainNegatable(ev) then return false end
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	return c:IsLinkState()
end
function s.cl_negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
function s.cl_negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.cl_negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end
function s.cl_linkfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_LINK)
end
function s.cl_linkzones(tp)
	local zones=0
	for tc in aux.Next(Duel.GetMatchingGroup(s.cl_linkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)) do
		zones=bit.bor(zones,tc:GetLinkedZone(tp))
	end
	return zones
end
function s.cl_freezones(tp)
	local zones=s.cl_linkzones(tp)
	if zones==0 then return 0 end
	return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zones)
end
function s.cl_spcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function s.cl_sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local zones=s.cl_linkzones(tp)
		return zones~=0 and s.cl_freezones(tp)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zones)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.cl_spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local zones=s.cl_linkzones(tp)
	if zones==0 then return end
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zones)
end
function s.cl_attrtg(e,ec)
	local h=e:GetHandler()
	return ec:IsFaceup() and ec:IsType(TYPE_LINK) and ec:GetLinkedGroup():IsContains(h)
end
function s.cl_negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not re then return false end
	if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return false end
	if not Duel.IsChainNegatable(ev) then return false end
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	return c:IsLinkState()
end
function s.cl_negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
function s.cl_negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.cl_negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end
