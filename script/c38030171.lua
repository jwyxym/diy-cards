--骗到你啦？
function c38030171.initial_effect(c)
	--act in hand
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(c38030171.excondition)
	e0:SetCost(c38030171.excost)
	e0:SetDescription(aux.Stringid(38030171,2))
	c:RegisterEffect(e0)
	--change effect
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38030171,0))
	--e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,38030171+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c38030171.condition)
	e1:SetTarget(c38030171.target)
	e1:SetOperation(c38030171.activate)
	c:RegisterEffect(e1)
	--destroy replace
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,38030171)
	e2:SetTarget(c38030171.reptg)
	e2:SetValue(c38030171.repval)
	e2:SetOperation(c38030171.repop)
	c:RegisterEffect(e2)
end
function c38030171.excondition(e)
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),0,LOCATION_ONFIELD)>0
end
function c38030171.excost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,nil)
end
function c38030171.condition(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return false end
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	return ex and (tg~=nil or tc>0)
end
function c38030171.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(0,1) and Duel.IsPlayerCanDraw(1,1) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,1)
end
function c38030171.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=Group.CreateGroup()
	Duel.ChangeTargetCard(ev,g)
	Duel.ChangeChainOperation(ev,c38030171.drop)
end
function c38030171.drop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_OPSELECTED,0,aux.Stringid(38030171,0))
	Duel.Hint(HINT_OPSELECTED,1,aux.Stringid(38030171,0))
	Duel.BreakEffect()
	for p in aux.TurnPlayers() do Duel.Draw(p,1,REASON_EFFECT) end
end
function c38030171.repfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsReason(REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
function c38030171.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(c38030171.repfilter,1,nil,tp) end
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function c38030171.repval(e,c)
	return c38030171.repfilter(c,e:GetHandlerPlayer())
end
function c38030171.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
	Duel.Hint(HINT_OPSELECTED,0,aux.Stringid(38030171,1))
	Duel.Hint(HINT_OPSELECTED,1,aux.Stringid(38030171,1))
end
