-- 紧急陷阱大加码！ (Passcode: 88600108)
local s,id=GetID()

function s.initial_effect(c)
	-- 对方先攻第1回合可从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(s.handcon)
	c:RegisterEffect(e0)

	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	local ge1=Effect.CreateEffect(c)
	ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge1:SetCode(EVENT_CHAINING)
	ge1:SetOperation(s.chainop)
	Duel.RegisterEffect(ge1,0)
end

function s.handcon(e)
	local tp=e:GetHandlerPlayer()
	-- 第1回合 且 当前回合不是自己（=对方先攻）
	return Duel.GetTurnCount()==1 and Duel.GetTurnPlayer()~=tp
end

function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsActiveType(TYPE_MONSTER) then
		local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
		if loc==LOCATION_HAND then
			Duel.RegisterFlagEffect(ep,id+100,RESET_PHASE+PHASE_END,0,1)
		end
	end
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 场上发动：手卡怪效flag 或 对方先攻第1回合
	local hand_flag = Duel.GetFlagEffect(tp,id+100)>0 or Duel.GetFlagEffect(1-tp,id+100)>0
	local first_turn = Duel.GetTurnCount()==1 and Duel.GetTurnPlayer()~=tp
	return hand_flag or first_turn
end

-- ★ 修正点：仅通常陷阱，排除永续和反击
function s.costfilter(c)
	return c:IsType(TYPE_TRAP)
		and not c:IsType(TYPE_CONTINUOUS)
		and not c:IsType(TYPE_COUNTER)
		and c:IsSSetable()
end

function s.unique_pool(tp)
	local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_DECK,0,nil)
	local codes={}
	local res=Group.CreateGroup()
	local tc=g:GetFirst()
	while tc do
		local cd=tc:GetCode()
		if not codes[cd] then
			codes[cd]=true
			res:AddCard(tc)
		end
		tc=g:GetNext()
	end
	return res
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and s.unique_pool(tp):GetCount()>=1
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_DECK)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end

	local pool=s.unique_pool(tp)
	if pool:GetCount()==0 then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local cand=pool:Select(tp,1,3,nil)
	if not cand or cand:GetCount()==0 then return end
	Duel.ConfirmCards(1-tp,cand)

	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SET)
	local sgm=cand:Select(1-tp,1,1,nil)
	local sc=sgm:GetFirst()
	if not sc then return end

	if Duel.SSet(tp,sc)>0 then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		sc:RegisterEffect(e1)

		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_CHAINING)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetLabelObject(sc)
		e2:SetLabel(tp)
		e2:SetCondition(s.bpcon)
		e2:SetOperation(s.bpop)
		e2:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e2,tp)
	end

	cand:RemoveCard(sc)
	local remg=cand:Filter(Card.IsLocation,nil,LOCATION_DECK)
	if remg:GetCount()>0 then
		Duel.Remove(remg,POS_FACEUP,REASON_EFFECT)
	end
end

function s.bpcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc and re:GetHandler()==tc and re:IsHasType(EFFECT_TYPE_ACTIVATE)
end

function s.bpop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetLabel()
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BP)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN)
	Duel.RegisterEffect(e1,p)

	local tc=e:GetLabelObject()
	if tc and tc:IsOnField() and tc:IsFaceup() then
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
	e:Reset()
end
