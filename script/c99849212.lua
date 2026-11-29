-- 永不饱足的食欲 (ID:9849212)
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,95265975,82542267)

	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- ① 
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_SZONE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.rmcon)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)

	-- ② 
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_REMOVE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.atkcon)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)

	-- ③ 
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.gravecon)
	e3:SetTarget(s.grave_tg)
	e3:SetOperation(s.grave_op)
	c:RegisterEffect(e3)
end

-- ============================================================


function s.gluttony_filter(c)
	return c:IsCode(95265975) or aux.IsCodeListed(c,95265975)
end


function s.opp_grave_monster_filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end


function s.field_gluttony_filter(c)
	return c:IsFaceup() and s.gluttony_filter(c)
end


function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return false end
	return eg:IsExists(function(tc)
		return tc:IsControler(tp)
			and tc:IsPreviousLocation(LOCATION_GRAVE)
			and s.gluttony_filter(tc)
	end, 1, nil)
end


function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.opp_grave_monster_filter, tp, 0, LOCATION_GRAVE, 1, nil)
	end
	Duel.SetOperationInfo(0, CATEGORY_REMOVE, nil, 1, 0, LOCATION_GRAVE)
end


function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_REMOVE)
	local g = Duel.SelectMatchingCard(tp, s.opp_grave_monster_filter, tp, 0, LOCATION_GRAVE, 1, 1, nil)
	if #g > 0 then
		Duel.Remove(g, POS_FACEUP, REASON_EFFECT)
	end
end


function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return false end
	return eg:IsExists(function(tc)
		return tc:IsPreviousLocation(LOCATION_GRAVE) and tc:GetPreviousControler() == 1-tp
	end, 1, nil)
end


function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c = e:GetHandler()
	local g = Duel.GetMatchingGroup(s.field_gluttony_filter, tp, LOCATION_MZONE, 0, nil)
	for tc in aux.Next(g) do
		local e1 = Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT + RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end


function s.gravecon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end


function s.grave_tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(Card.IsCode, tp, LOCATION_DECK+LOCATION_GRAVE, 0, 1, nil, 82542267)
	end
	Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, nil, 1, tp, LOCATION_GRAVE)
end


function s.grave_op(e,tp,eg,ep,ev,re,r,rp)
 
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
	local g = Duel.SelectMatchingCard(tp, Card.IsCode, tp, LOCATION_DECK+LOCATION_GRAVE, 0, 1, 1, nil, 82542267)
	if #g == 0 then return end
	if Duel.SendtoHand(g, nil, REASON_EFFECT) == 0 then return end
	Duel.ConfirmCards(1-tp, g)


	if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
	if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(Card.IsCode), tp, LOCATION_GRAVE, 0, 1, nil, 95265975) then
		return
	end
	if not Duel.SelectYesNo(tp, aux.Stringid(id,3)) then
		return
	end
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
	local sg = Duel.SelectMatchingCard(tp, aux.NecroValleyFilter(Card.IsCode), tp, LOCATION_GRAVE, 0, 1, 1, nil, 95265975)
	if #sg > 0 then
		Duel.SpecialSummon(sg, 0, tp, tp, false, false, POS_FACEUP)
	end
end