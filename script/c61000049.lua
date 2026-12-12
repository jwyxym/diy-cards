-- 云剑·探云（ID: 61000049）通常陷阱
-- 效果文本：
--   这个卡名的①②的效果1回合只能有1次使用其中任意1个。自己回合，这张卡的发动从手卡也能用。
--   ①：把卡组的1张「云剑」卡送去墓地才能发动（这个效果发动的回合，自己若非不能通常召唤的怪兽则不能特殊召唤，也不能把那个的怪兽效果发动）。从卡组把1张「云剑」卡在自己场上盖放。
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
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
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

function s.qfilter(c)
	return c:IsSetCard(s.setcode) and c:IsAbleToGrave()
end

-- 费用：卡组1张「云剑」卡送墓
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.qfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.qfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end

function s.setfilter(c)
	return c:IsSetCard(s.setcode) and c:IsSSetable()
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
	local g=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_DECK,0,nil)
	Duel.SetOperationInfo(0,CATEGORY_SSET,g,1,tp,LOCATION_DECK)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	s.applylimit(e,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SSet(tp,g)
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
