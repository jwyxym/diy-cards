-- 贪食的饕餮盛宴 (ID:9849211)
local s, id = GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,95265975)

	local e1 = Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id, 0))
	e1:SetCategory(CATEGORY_OVERLAY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0, TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1, id)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)

	local e2 = Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id, 1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1, id + 10000)
	e2:SetCondition(s.condition2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
end

function s.xyzfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsRace(RACE_ZOMBIE)
end

function s.materialfilter(c)
	return c:IsType(TYPE_MONSTER)
end

function s.target1(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.xyzfilter(chkc) end
	if chk == 0 then
		if not Duel.IsExistingTarget(s.xyzfilter, tp, LOCATION_MZONE, 0, 1, nil) then return false end
		return Duel.GetMatchingGroupCount(s.materialfilter, tp, LOCATION_GRAVE, 0, nil)
			 + Duel.GetMatchingGroupCount(s.materialfilter, 1 - tp, LOCATION_GRAVE, 0, nil) >= 2
	end
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
	local target = Duel.SelectTarget(tp, s.xyzfilter, tp, LOCATION_MZONE, 0, 1, 1, nil)
	e:SetLabelObject(target)
	Duel.SetOperationInfo(0, CATEGORY_OVERLAY, target, 1, 0, 0)
end


function s.operation1(e, tp, eg, ep, ev, re, r, rp)
	local c = e:GetHandler()
   
	local e1 = Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1, 0)
	e1:SetTarget(function(e, c) return not c:IsRace(RACE_ZOMBIE) end)
	e1:SetReset(RESET_PHASE + PHASE_END)
	Duel.RegisterEffect(e1, tp)

	
	local tc = Duel.GetFirstTarget()
	if not tc or not tc:IsFaceup() or not tc:IsType(TYPE_XYZ) or not tc:IsRace(RACE_ZOMBIE) or tc:IsImmuneToEffect(e) then return end

	local g1 = Duel.GetMatchingGroup(s.materialfilter, tp, LOCATION_GRAVE, 0, nil)
	local g2 = Duel.GetMatchingGroup(s.materialfilter, 1 - tp, LOCATION_GRAVE, 0, nil)
	local mg = g1:Clone()
	mg:Merge(g2)
	if #mg < 2 then return end
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_MATERIAL)
	local sg = mg:Select(tp, 2, 2, nil)
	if #sg < 2 then return end

	Duel.Overlay(tc, sg)
end


function s.condition2(e, tp, eg, ep, ev, re, r, rp)
	return Duel.GetCurrentPhase() == PHASE_MAIN1 or Duel.GetCurrentPhase() == PHASE_MAIN2
end

function s.cost2(e, tp, eg, ep, ev, re, r, rp, chk)
	local c = e:GetHandler()
	if chk == 0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c, POS_FACEUP, REASON_COST)
end

function s.spfilter2(c, e, tp)
	return c:IsCode(95265975) and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end

function s.target2(e, tp, eg, ep, ev, re, r, rp, chk)
	if chk == 0 then
		return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
			and Duel.IsExistingMatchingCard(s.spfilter2, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, nil, e, tp)
	end
	Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, nil, 1, tp, LOCATION_DECK + LOCATION_GRAVE)
end

function s.operation2(e, tp, eg, ep, ev, re, r, rp)
	if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
	local g = Duel.SelectMatchingCard(tp, s.spfilter2, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, 1, nil, e, tp)
	if #g > 0 then
		Duel.SpecialSummon(g, 0, tp, tp, false, false, POS_FACEUP)
	end
end