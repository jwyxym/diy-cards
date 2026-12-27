--风雪·月神
function c38030202.initial_effect(c)
	--special summon-self
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38030202,0))
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_RELEASE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,38030202)
	e1:SetCondition(c38030202.spscon)
	e1:SetTarget(c38030202.spstg)
	e1:SetOperation(c38030202.spsop)
	c:RegisterEffect(e1)
	--special summon-other
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(38030202,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,38030202+1)
	e2:SetCondition(c38030202.spcon)
	e2:SetTarget(c38030202.sptg)
	e2:SetOperation(c38030202.spop)
	c:RegisterEffect(e2)
	--check
	if not c38030202.global_check then
		c38030202.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_RELEASE)
		ge1:SetOperation(c38030202.checkop)
		Duel.RegisterEffect(ge1,0)
	end
end
function c38030202.checkop(e,tp,eg,ep,ev,re,r,rp)
	for tc in aux.Next(eg) do
		if tc:IsType(TYPE_MONSTER) then
			Duel.RegisterFlagEffect(0,38030202,RESET_PHASE+PHASE_END,0,1)
		end
	end
end
function c38030202.spscon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(0,38030202)>=5
end
function c38030202.spstg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) and Duel.GetMZoneCount(tp)>0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function c38030202.spsop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() or not c38030202.spstg(e,tp,eg,ep,ev,re,r,rp,0) then return end
	c:SetMaterial(nil)
	Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
	c:CompleteProcedure()
	local g=Duel.GetMatchingGroup(Card.IsReleasableByEffect,tp,LOCATION_MZONE,LOCATION_MZONE,c)
	if #g>0 then
		Duel.BreakEffect()
		Duel.Release(g,REASON_EFFECT)
	end
end
function c38030202.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_RITUAL) and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsPreviousControler(tp) and c:GetReasonPlayer()==1-tp
end
function c38030202.spfilter(c,e,tp,chk)
	return c:IsLevelAbove(1) and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WINDBEAST) and c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and (chk==0 or aux.NecroValleyFilter()(c))
end
function c38030202.gcheck(g)
	return g:GetClassCount(Card.GetLocation)==#g and g:GetSum(Card.GetLevel)==12 and aux.dncheck(g)
end
function c38030202.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.IsPlayerAffectedByEffect(tp,59822133) and 1 or Duel.GetMZoneCount(tp)
	local g=Duel.GetMatchingGroup(c38030202.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp,0)
	if chk==0 then return Duel.GetMZoneCount(tp)>0 and g:CheckSubGroup(c38030202.gcheck,1,ft) end--Duel.IsPlayerAffectedByEffect(tp,59822133)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
function c38030202.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetMZoneCount(tp)<=0 then return end
	local ft=Duel.IsPlayerAffectedByEffect(tp,59822133) and 1 or Duel.GetMZoneCount(tp)
	local g=Duel.GetMatchingGroup(c38030202.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp,1)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:SelectSubGroup(tp,c38030202.gcheck,false,1,ft)
	if sg and #sg>0 then
		Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEUP)
	end
end
