--诺亚 魔法剑防御
local s,id,o=GetID()
function s.initial_effect(c)
	--① 对方把卡的效果发动时：解放1只怪兽或丢弃1张手牌，无效并除外，限制非诺亚效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.negcon)
	e1:SetCost(s.negcost)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)

	--② 对方怪兽直接攻击宣言时：除外墓地这张卡，战斗阶段结束
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end

-- ① 发动条件
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and Duel.IsChainNegatable(ev)
end

-- ① Cost：二选一（解放或丢弃）
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1 = Duel.CheckReleaseGroup(tp, aux.TRUE, 1, nil)
	local b2 = Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil)
	if chk==0 then return b1 or b2 end
	
	local op=0
	if b1 and b2 then
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2),1}, -- 提示文字：解放
			{b2,aux.Stringid(id,3),2}) -- 提示文字：丢弃
	elseif b1 then
		op=1
	else
		op=2
	end
	
	if op==1 then
		local g=Duel.SelectReleaseGroup(tp,aux.TRUE,1,1,nil)
		Duel.Release(g,REASON_COST)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
		local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil)
		Duel.SendtoGrave(dg,REASON_COST+REASON_DISCARD)
	end
end

-- ① Target
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end

-- ① 处理：无效并除外 + 回合限制
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)
	end
	
	-- 这张卡的发动后，直到回合结束时自己不能把「诺亚」怪兽以外的怪兽的效果发动
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.actlimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.actlimit(e,re,rp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and not (rc:IsSetCard(0x232) or rc:IsSetCard(0x1232))
end

-- ② 直接攻击宣言条件
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local at=Duel.GetAttacker()
	return at and at:IsControler(1-tp) and Duel.GetAttackTarget()==nil
end

-- ② 处理：战斗阶段结束
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 参考「战斗推进者」官方写法，跳过战斗阶段
	Duel.BreakEffect()
	Duel.SkipPhase(1-tp, PHASE_BATTLE, RESET_PHASE+PHASE_BATTLE_STEP, 1)
end