--风雪月神 黑白对弈
function c38030194.initial_effect(c)
	--act in set turn
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(38030194,2))
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCondition(c38030194.actcon)
	c:RegisterEffect(e0)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,38030194+1)
	e1:SetCondition(c38030194.condition)
	e1:SetTarget(c38030194.target)
	e1:SetOperation(c38030194.activate)
	c:RegisterEffect(e1)
	--atk
	local e2=Effect.CreateEffect(c)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,38030194)
	e2:SetCondition(aux.dscon)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c38030194.atktg)
	e2:SetOperation(c38030194.atkop)
	c:RegisterEffect(e2)
	--
	if not c38030194.global_check then
		c38030194.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SSET)
		ge1:SetOperation(c38030194.checkop)
		Duel.RegisterEffect(ge1,0)
	end
end
function c38030194.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:GetPreviousRaceOnField()&RACE_WINDBEAST~=0 or not c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsRace(RACE_WINDBEAST)
end
function c38030194.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c38030194.cfilter,1,nil,tp)-- and not eg:IsContains(e:GetHandler())
end
function c38030194.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(2)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
	--Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end
function c38030194.activate(e,tp,eg,ep,ev,re,r,rp)
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	if Duel.Draw(p,2,REASON_EFFECT)==2 then
		Duel.ShuffleHand(tp)
		Duel.BreakEffect()
		Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT+REASON_DISCARD)
	end
end
function c38030194.tfilter(c)
	return c:IsRace(RACE_WINDBEAST) and c:IsFaceup()
end
function c38030194.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c38030194.tfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(c38030194.tfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,c38030194.tfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function c38030194.atkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and not tc:IsImmuneToEffect(e) then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(tc:GetAttack()*2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc:RegisterFlagEffect(38030194,RESET_EVENT+RESETS_STANDARD,0,1)
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e2:SetCountLimit(1)
		e2:SetLabelObject(tc)
		e2:SetCondition(c38030194.descon)
		e2:SetOperation(aux.EPDestroyOperation)
		Duel.RegisterEffect(e2,tp)
	end
end
function c38030194.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffect(38030194)~=0 then
		return true
	else
		e:Reset()
		return false
	end
end
function c38030194.checkop(e,tp,eg,ep,ev,re,r,rp)
	if not re or not re:GetHandler():IsSetCard(0x6616) or not re:IsActiveType(TYPE_MONSTER) then return end
	for tc in aux.Next(eg) do
		tc:RegisterFlagEffect(38030194,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
function c38030194.actcon(e)
	return e:GetHandler():GetFlagEffect(38030194)>0
end
