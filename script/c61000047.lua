-- 云剑·飞刺（ID: 61000047）通常陷阱
-- 效果文本：
--   这个卡名的①②的效果1回合只能有1次使用其中任意1个。自己回合，这张卡的发动从手卡也能用。
--   ①：选这张卡以外的手卡·场上的1张魔法·陷阱卡送去墓地才能发动（这个效果发动的回合，自己若非不能通常召唤的怪兽则不能特殊召唤，也不能把那个的怪兽效果发动）。场上1只怪兽破坏。连锁「云剑」卡的效果把这张卡发动的场合，可以再选场上1张卡破坏。
--   ②：这张卡在墓地存在，自己在把「云剑」卡的效果发动时才能发动。这张卡加入手卡。
local s,id,o=GetID()
s.setcode=0xa7c0

function s.initial_effect(c)
	-- 手卡发动（只限自己回合）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(s.handcon)
	c:RegisterEffect(e0)

	-- ① 卡的发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 墓地回收（二速：连锁响应）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.gycon)
	e2:SetTarget(s.gytg)
	e2:SetOperation(s.gyop)
	c:RegisterEffect(e2)
end

function s.handcon(e)
	return Duel.GetTurnPlayer()==e:GetHandlerPlayer()
end

-- 费用：这张卡以外的手卡·场上1张魔法·陷阱卡送墓
function s.cfilter(c,ec)
	return c~=ec and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost()
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil,e:GetHandler())
	Duel.SendtoGrave(g,REASON_COST)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsDestructable() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsDestructable,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 这张卡是不是连锁「云剑」卡的效果发动
	-- 连锁「云剑」卡 = 前一个连锁（ct 是自己这一条）
	local ct=Duel.GetCurrentChain()
	local prev=ct-1
	local te=prev>0 and Duel.GetChainInfo(prev,CHAININFO_TRIGGERING_EFFECT)
	local h=te and te:GetHandler()
	Duel.SetTargetParam((h and h:IsSetCard(s.setcode)) and 1 or 0)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,Card.IsDestructable,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	s.applylimit(e,tp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0
		and Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)==1 then
		if Duel.GetMatchingGroupCount(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then Duel.Destroy(g,REASON_EFFECT) end
	end
end

-- 自肃：这个效果发动的回合，自己若不把手卡·场上的1张卡送去墓地则不能把怪兽的效果发动
--   参考 6855503：EFFECT_ACTIVATE_COST，costchk 判能否支付，costop 实际支付
--   同一回合只登记一次，多张本家卡不会叠成「一次送两张」
s.lockcode = 0x5c0de

function s.applylimit(e,tp)
	local c=e:GetHandler()
	if Duel.GetFlagEffect(tp,s.lockcode)>0 then return end
	Duel.RegisterFlagEffect(tp,s.lockcode,RESET_PHASE+PHASE_END,0,1)
	local el=Effect.CreateEffect(c)
	el:SetType(EFFECT_TYPE_FIELD)
	el:SetCode(EFFECT_ACTIVATE_COST)
	el:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	el:SetTargetRange(1,0)
	el:SetTarget(s.costtg)
	el:SetCost(s.costchk)
	el:SetOperation(s.costop)
	el:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(el,tp)
end

-- 只对怪兽的效果发动追加费用
function s.costtg(e,te,tp)
	if te==nil then return false end
	return te:IsActiveType(TYPE_MONSTER)
end

function s.gyfilter(c)
	return c:IsAbleToGraveAsCost()
end

function s.costchk(e,te_or_c,tp)
	return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil)
end

function s.costop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil)
	if g:GetCount()>0 then Duel.SendtoGrave(g,REASON_COST) end
end

-- ② 条件：自己把「云剑」卡的效果发动
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	if re==nil then return false end
	local h=re:GetHandler()
	return h~=nil and h:IsSetCard(s.setcode) and h:GetControler()==tp
end

function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end

function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	end
end
