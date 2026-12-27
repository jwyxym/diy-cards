-- 鹤立鸡群
local s,id,o=GetID()
function s.initial_effect(c)
	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START
		+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

-- =====================================================

-- =====================================================


function s.lowbirdfilter(c)
	return c:IsFaceup()
		and c:IsRace(RACE_WINDBEAST)
		and c:IsLevelBelow(4)
end


function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetMatchingGroupCount(s.lowbirdfilter,tp,
		LOCATION_MZONE,0,nil)>=2
end


function s.thfilter(c)
	return c:IsRace(RACE_WINDBEAST)
		and c:IsLevelAbove(8)
		and c:IsAbleToHand()
end


function s.sumfilter(c)
	return c:IsRace(RACE_WINDBEAST)
		and c:IsSummonable(true,nil)
end

-- =====================================================
-- ① 
-- =====================================================

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,
			LOCATION_DECK,0,1,nil)
	end

	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)


	if Duel.IsExistingMatchingCard(s.sumfilter,tp,
		LOCATION_HAND,0,1,nil) then
		Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,tp,LOCATION_HAND)
	end
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)

  
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,
		LOCATION_DECK,0,1,1,nil)

	if #g==0 then return end

	local tc=g:GetFirst()
	if Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 then return end

	Duel.ConfirmCards(1-tp,tc)

 
	local sg=Duel.GetMatchingGroup(s.sumfilter,tp,
		LOCATION_HAND,0,nil)

	if #sg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
		local sc=sg:Select(tp,1,1,nil):GetFirst()
		if sc then
	   
			Duel.Summon(tp,sc,true,nil)
		end
	end
end