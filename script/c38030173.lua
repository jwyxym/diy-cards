--风雪月神 冰结之蒂娜
function c38030173.initial_effect(c)
	--
	c:EnableReviveLimit()
	aux.AddCodeList(c,38030191)
	--ritual summon
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38030173,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,38030173)
	e1:SetTarget(c38030173.rstg)
	e1:SetOperation(c38030173.rsop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c38030173.rscon)
	c:RegisterEffect(e2)
	--release
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(38030173,1))
	e3:SetCategory(CATEGORY_RELEASE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,38030173+1)
	e3:SetCondition(c38030173.rlcon)
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c38030173.rltg)
	e3:SetOperation(c38030173.rlop)
	c:RegisterEffect(e3)
end
function c38030173.rscon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) and not e:GetHandler():IsReason(REASON_RELEASE)
end
function c38030173.rfilter(c,e,tp)
	return c:IsRace(RACE_WINDBEAST)
end
function c38030173.mfilter(c)
	return c:IsLevelAbove(1) and c:IsRace(RACE_WINDBEAST) and c:IsAbleToRemove()
end
function c38030173.rstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg1=Group.CreateGroup()--Duel.GetRitualMaterial(tp)
		local mg2=Duel.GetMatchingGroup(c38030173.mfilter,tp,LOCATION_GRAVE,0,e:GetHandler())
		return Duel.IsExistingMatchingCard(aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,nil,c38030173.rfilter,e,tp,mg1,mg2,Card.GetLevel,"Equal")
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_GRAVE)
end
function c38030173.rsop(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	local mg1=Group.CreateGroup()--Duel.GetRitualMaterial(tp)
	local mg2=Duel.GetMatchingGroup(aux.NecroValleyFilter(c38030173.mfilter),tp,LOCATION_GRAVE,0,aux.ExceptThisCard(e))
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,1,nil,c38030173.rfilter,e,tp,mg1,mg2,Card.GetLevel,"Equal")
	local tc=g:GetFirst()
	if tc then
		local mg=mg2:Clone()--mg1:Filter(Card.IsCanBeRitualMaterial,tc,tc)
		--mg:Merge(mg2)
		if tc.mat_filter then
			mg=mg:Filter(tc.mat_filter,tc,tp)
		else
			mg:RemoveCard(tc)
		end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		aux.GCheckAdditional=aux.RitualCheckAdditional(tc,tc:GetLevel(),"Equal")
		local mat=mg:SelectSubGroup(tp,aux.RitualCheck,true,1,tc:GetLevel(),tp,tc,tc:GetLevel(),"Equal")
		aux.GCheckAdditional=nil
		if not mat then goto cancel end
		tc:SetMaterial(mat)
		--local mat2=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE):Filter(Card.IsRace,nil,RACE_WARRIOR+RACE_FAIRY)
		--mat:Sub(mat2)
		--Duel.ReleaseRitualMaterial(mat)
		Duel.HintSelection(mat)
		Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		Duel.BreakEffect()
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
function c38030173.chkfilter(c,tp)
	return c:IsRace(RACE_WINDBEAST) and c:IsType(TYPE_RITUAL) and c:IsFaceup() and c:IsSummonPlayer(tp)
end
function c38030173.rlcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c38030173.chkfilter,1,nil,tp)
end
function c38030173.rlfilter(c)
	return c:IsAttribute(ATTRIBUTE_WIND) and c:IsReleasableByEffect()
end
function c38030173.rltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030173.rlfilter,tp,LOCATION_DECK,0,1,nil) end
end
function c38030173.rlop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,c38030173.rlfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.Release(g,REASON_EFFECT)
	end
end
