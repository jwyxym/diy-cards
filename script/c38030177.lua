--风雪月神 黄昏之和平天使
function c38030177.initial_effect(c)
	--
	c:EnableReviveLimit()
	aux.AddCodeList(c,38030191)
	--search
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38030177,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,38030177)
	e1:SetCost(c38030177.thcost)
	e1:SetTarget(c38030177.thtg)
	e1:SetOperation(c38030177.thop)
	c:RegisterEffect(e1)
	--dis damage
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(38030177,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,38030177+1)
	e2:SetCondition(c38030177.damcon)
	e2:SetOperation(c38030177.damop)
	c:RegisterEffect(e2)
end
function c38030177.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsReleasable,tp,LOCATION_HAND,0,1,c) and c:IsReleasable() end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,Card.IsReleasable,tp,LOCATION_HAND,0,1,1,c)
	e:SetLabel(g:GetFirst():IsRace(RACE_WINDBEAST) and 1 or 0)
	g:AddCard(c)
	Duel.Release(g,REASON_COST)
end
function c38030177.thfilter(c)
	return c:IsSetCard(0x6616) and c:IsAbleToHand()
end
function c38030177.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030177.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c38030177.thfilter2(c)
	return c:IsLevel(4,8) and c:IsRace(RACE_WINDBEAST) and c:IsType(TYPE_RITUAL) and c:IsAbleToHand()
end
function c38030177.thop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	e:SetLabel(0)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(c38030177.actlimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	--
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,c38030177.thfilter,tp,LOCATION_DECK,0,1,1,nil,1):GetFirst()
	if not tc then return end
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tc)
	if ct==0 or not Duel.IsExistingMatchingCard(c38030177.thfilter2,tp,LOCATION_DECK,0,1,nil) or not Duel.SelectYesNo(tp,aux.Stringid(38030177,2)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tg=Duel.SelectMatchingCard(tp,c38030177.thfilter2,tp,LOCATION_DECK,0,1,1,nil,1)
	Duel.SendtoHand(tg,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tg)
end
function c38030177.actlimit(e,re,rp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and rc:IsOnField() and not rc:IsRace(RACE_WINDBEAST)
end
function c38030177.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
function c38030177.damop(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,1)
	e1:SetValue(0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_NO_EFFECT_DAMAGE)
	Duel.RegisterEffect(e2,tp)
end
