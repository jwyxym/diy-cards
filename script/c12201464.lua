--死荫邪魔的再生
local s,id,o=GetID()
function s.initial_effect(c)
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON+CATEGORY_REMOVE)
		e1:SetType(EFFECT_TYPE_ACTIVATE)
		e1:SetCode(EVENT_FREE_CHAIN)
		e1:SetCountLimit(1,id+o)
		e1:SetTarget(s.cl_revtg)
		e1:SetOperation(s.cl_revop)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,1))
		e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		e2:SetType(EFFECT_TYPE_IGNITION)
		e2:SetRange(LOCATION_GRAVE)
		e2:SetCountLimit(1,id+o)
		e2:SetCost(s.cl_gycost)
		e2:SetTarget(s.cl_gytg)
		e2:SetOperation(s.cl_gyop)
		c:RegisterEffect(e2)
end
function s.cl_revfilter(fc,e,tp)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER) and fc:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.cl_revtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_revfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.cl_revop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.cl_revfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()==0 then return end
	local tc=g:GetFirst()
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		local function otherfc(fc)
			return fc~=tc and fc:IsSetCard(0xa03) and fc:IsType(TYPE_FUSION)
		end
		local function rmfilter(fc)
			return fc:IsAbleToRemove()
		end
		if Duel.IsExistingMatchingCard(otherfc,tp,LOCATION_MZONE,0,1,nil)
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(rmfilter),tp,0,LOCATION_GRAVE,1,nil) then
			if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
				local rg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(rmfilter),tp,0,LOCATION_GRAVE,1,1,nil)
				if rg:GetCount()>0 then
					Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
				end
			end
		end
	end
end
function s.cl_revfilter(fc,e,tp)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER) and fc:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.cl_revtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_revfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.cl_revop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.cl_revfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()==0 then return end
	local tc=g:GetFirst()
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		local function otherfc(fc)
			return fc~=tc and fc:IsSetCard(0xa03) and fc:IsType(TYPE_FUSION)
		end
		local function rmfilter(fc)
			return fc:IsAbleToRemove()
		end
		if Duel.IsExistingMatchingCard(otherfc,tp,LOCATION_MZONE,0,1,nil)
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(rmfilter),tp,0,LOCATION_GRAVE,1,nil) then
			if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
				local rg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(rmfilter),tp,0,LOCATION_GRAVE,1,1,nil)
				if rg:GetCount()>0 then
					Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
				end
			end
		end
	end
end
function s.cl_gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler()
	if chk==0 then
		return tc:IsAbleToRemove() and aux.NecroValleyFilter(aux.TRUE)(tc)
	end
	Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
function s.cl_gyfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER) and fc:IsAbleToHand()
end
function s.cl_gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cl_gyfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.cl_gyop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.cl_gyfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
