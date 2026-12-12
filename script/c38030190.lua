--风雪月神 冰之华
function c38030190.initial_effect(c)
	aux.AddCodeList(c,38030191)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,38030190+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c38030190.cost)
	e1:SetTarget(c38030190.target)
	e1:SetOperation(c38030190.activate)
	c:RegisterEffect(e1)
end
function c38030190.costfilter(c)
	return c:IsRace(RACE_WINDBEAST)-- and not c:IsCode(38030190)
end
function c38030190.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if Duel.CheckReleaseGroupEx(tp,c38030190.costfilter,1,REASON_COST,true,nil) and Duel.SelectYesNo(tp,aux.Stringid(38030190,1)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		local g=Duel.SelectReleaseGroupEx(tp,c38030190.costfilter,1,1,REASON_COST,true,nil)
		Duel.Release(g,REASON_COST)
		e:SetLabel(38030190)
	end
end
function c38030190.thfilter(c,chk)
	return c:IsRace(RACE_WINDBEAST) and c:IsType(TYPE_RITUAL) and c:IsAbleToHand() and (chk==0 or aux.NecroValleyFilter()(c))-- and c:IsFaceupEx() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function c38030190.thfilter2(c)
	return c:IsCode(38030190) and c:IsAbleToHand()
end
function c38030190.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030190.thfilter,tp,LOCATION_DECK,0,1,nil,0) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c38030190.activate(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	e:SetLabel(0)
	--
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,c38030190.thfilter,tp,LOCATION_DECK,0,1,1,nil,1):GetFirst()
	if not tc then return end
	--Duel.HintSelection(Group.FromCards(tc))
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tc)
	if ct~=38030190 or not Duel.IsExistingMatchingCard(c38030190.thfilter2,tp,LOCATION_DECK,0,1,nil) or not Duel.SelectYesNo(tp,aux.Stringid(38030190,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tg=Duel.SelectMatchingCard(tp,c38030190.thfilter2,tp,LOCATION_DECK,0,1,1,nil,1)
	Duel.BreakEffect()
	Duel.SendtoHand(tg,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tg)
end
