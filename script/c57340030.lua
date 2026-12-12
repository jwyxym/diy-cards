-- 东南之天
local s,id,o=GetID()
local SET=0x575

function s.tunerfilter(c)
	return c:IsType(TYPE_TUNER) and (c:IsSetCard(SET) or c:IsRace(RACE_WYRM))
end
function s.gyfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(SET) and c:IsAbleToHand()
end
function s.deckwyrm(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_WYRM) and c:IsAbleToHand()
end
function s.ssfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsLevelBelow(5)
		and (c:IsSetCard(SET) or c:IsRace(RACE_WYRM))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.initial_effect(c)
	aux.AddSynchroProcedure(c,s.tunerfilter,aux.NonTuner(nil),1,99)
	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+1)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetFlagEffect(id)>0 and Duel.IsExistingMatchingCard(s.deckwyrm,tp,LOCATION_DECK,0,1,nil) then
		return true
	end
	return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bgy=Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil)
	local bdk=c:GetFlagEffect(id)>0 and Duel.IsExistingMatchingCard(s.deckwyrm,tp,LOCATION_DECK,0,1,nil)
	if bdk and (not bgy or Duel.SelectYesNo(tp,aux.Stringid(id,2))) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.deckwyrm,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if not c:IsReleasable() then return false end
		if Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_HAND,0,1,nil,e,tp) then return true end
		return c:IsSummonType(SUMMON_TYPE_SYNCHRO)
			and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp)
	end
	e:SetLabel(c:IsSummonType(SUMMON_TYPE_SYNCHRO) and 1 or 0)
	Duel.Release(c,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if not e:GetHandler():IsReleasable() then return false end
		if Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_HAND,0,1,nil,e,tp) then return true end
		return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
			and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.ssfilter,tp,LOCATION_HAND,0,nil,e,tp)
	if e:GetLabel()==1 then g:Merge(Duel.GetMatchingGroup(s.ssfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)) end
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if tc then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
