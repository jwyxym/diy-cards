-- 贪食的盛宴准备 (ID:9849209)
local s, id = GetID()
function s.initial_effect(c)
	aux.AddCodeList(c, 95265975, 82542267)


	local e1 = Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id, 0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON + CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0, TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1, id)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)

	
	local e2 = Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id, 1))
	e2:SetCategory(CATEGORY_LEAVE_GRAVE + CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1, id + 10000)
	e2:SetCondition(s.condition2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
end


function s.filter1_show(c)
	return c:IsType(TYPE_MONSTER) and (c:IsCode(95265975) or aux.IsCodeListed(c, 95265975))
end


function s.spfilter(c, e, tp)
	return c:IsCode(95265975) and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end


function s.target1(e, tp, eg, ep, ev, re, r, rp, chk)
	if chk == 0 then
		return Duel.IsExistingMatchingCard(s.filter1_show, tp, LOCATION_HAND, 0, 1, nil)
			and Duel.IsExistingMatchingCard(s.spfilter, tp, LOCATION_GRAVE, 0, 1, nil, e, tp)
	end
	Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, nil, 1, tp, LOCATION_GRAVE)
end


function s.operation1(e, tp, eg, ep, ev, re, r, rp)

	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SHOW)
	local g1 = Duel.SelectMatchingCard(tp, s.filter1_show, tp, LOCATION_HAND, 0, 1, 1, nil)
	if #g1 == 0 then return end
	Duel.ConfirmCards(1 - tp, g1)
	Duel.ShuffleHand(tp)


	local g = Duel.GetMatchingGroup(s.spfilter, tp, LOCATION_GRAVE, 0, nil, e, tp)
	if #g == 0 then return end
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
	local sg = g:Select(tp, 1, 1, nil)
	if #sg == 0 then return end
	if Duel.SpecialSummon(sg, 0, tp, tp, false, false, POS_FACEUP) == 0 then return end


	if Duel.IsExistingMatchingCard(Card.IsCode, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, nil, 82542267)
		and Duel.SelectYesNo(tp, aux.Stringid(id, 2)) then
		Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
		local rg = Duel.SelectMatchingCard(tp, Card.IsCode, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, 1, nil, 82542267)
		if #rg > 0 then
			Duel.SendtoHand(rg, nil, REASON_EFFECT)
			Duel.ConfirmCards(1 - tp, rg)
		end
	end
end


function s.condition2(e, tp, eg, ep, ev, re, r, rp)
	local ph = Duel.GetCurrentPhase()
	return ph == PHASE_MAIN1 or ph == PHASE_MAIN2
end


function s.cost2(e, tp, eg, ep, ev, re, r, rp, chk)
	local c = e:GetHandler()
	if chk == 0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c, POS_FACEUP, REASON_COST)
end


function s.filter2(c)
	return aux.IsCodeListed(c, 95265975) and c:IsType(TYPE_SPELL + TYPE_TRAP)
end


function s.target2(e, tp, eg, ep, ev, re, r, rp, chk)
	if chk == 0 then
		return Duel.IsExistingMatchingCard(s.filter2, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, nil)
	end
	Duel.SetOperationInfo(0, CATEGORY_LEAVE_GRAVE, nil, 1, tp, LOCATION_DECK + LOCATION_GRAVE)
end


function s.operation2(e, tp, eg, ep, ev, re, r, rp)
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SET)
	local g = Duel.SelectMatchingCard(tp, s.filter2, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, 1, nil)
	if #g > 0 then
		Duel.SSet(tp, g)
	end
end