--登临风雪月神之刻
function c38030200.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c38030200.target)
	e1:SetOperation(c38030200.activate)
	c:RegisterEffect(e1)
	--set
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,38030200)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c38030200.settg)
	e2:SetOperation(c38030200.setop)
	c:RegisterEffect(e2)
end
function c38030200.rlfilter(c)
	return c:IsSetCard(0x9616) and c:IsType(TYPE_MONSTER) and c:IsReleasableByEffect()
end
function c38030200.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WINDBEAST) and c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function c38030200.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(c38030200.rlfilter,tp,LOCATION_DECK,0,1,nil) and Duel.GetFlagEffect(tp,38030200)==0
	local b2=Duel.IsExistingMatchingCard(c38030200.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) and Duel.GetMZoneCount(tp)>0 and Duel.GetFlagEffect(tp,38030201)==0
	if chk==0 then return b1 or b2 end
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(38030200,0)},
		{b2,aux.Stringid(38030200,1)})
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_RELEASE)
		Duel.RegisterFlagEffect(tp,38030200,RESET_PHASE+PHASE_END,0,1)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		Duel.RegisterFlagEffect(tp,38030201,RESET_PHASE+PHASE_END,0,1)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	end
end
function c38030200.activate(e,tp,eg,ep,ev,re,r,rp,op)
	local op=e:GetLabel()
	if op==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		local g=Duel.SelectMatchingCard(tp,c38030200.rlfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.Release(g,REASON_EFFECT)
		end
	elseif Duel.GetMZoneCount(tp)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=Duel.SelectMatchingCard(tp,c38030200.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
		if tc then
			tc:SetMaterial(nil)
			Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
			tc:CompleteProcedure()
		end
	end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(c38030200.actlimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function c38030200.actlimit(e,re,rp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and rc:IsOnField() and not rc:IsAttribute(ATTRIBUTE_WIND)
end
function c38030200.setfilter(c)
	return c:IsSetCard(0x9616) and not c:IsCode(38030200) and c:IsSSetable()
end
function c38030200.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030200.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function c38030200.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local sc=Duel.SelectMatchingCard(tp,c38030200.setfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if sc then Duel.SSet(tp,sc) end
end
