--决胜一击
function c38030172.initial_effect(c)
	--act in hand
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(c38030172.excondition)
	e0:SetDescription(aux.Stringid(38030172,2))
	c:RegisterEffect(e0)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,38030172+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c38030172.condition)
	e1:SetTarget(c38030172.target)
	e1:SetOperation(c38030172.activate)
	c:RegisterEffect(e1)
end
function c38030172.excondition(e)
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),0,LOCATION_ONFIELD)>=3
end
function c38030172.chkfilter(c,tp)
	return c:IsControler(tp) and c:IsOnField()-- and c:IsAbleToHand()
end
function c38030172.condition(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return tg and tg:IsExists(Card.IsOnField,1,nil) and #tg==1
end
function c38030172.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS):GetFirst()
	if chk==0 then return tc:IsAbleToHand() end
	Duel.SetTargetCard(tc)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,tc,1,0,0)
end
function c38030172.tfilter(c,ev)
	return Duel.CheckChainTarget(ev,c)
end
function c38030172.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToChain() or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_HAND) then return end
	local g=Duel.GetMatchingGroup(c38030172.tfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,ev)
	if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(38030172,0)) then return end
	Duel.BreakEffect()
	if #g>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		g=g:Select(tp,1,1,nil)
	end
	Duel.HintSelection(g)
	Duel.ChangeTargetCard(ev,g)
end
