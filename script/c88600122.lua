-- 阿方索洁 (Passcode: 88600122)
local s,id,o=GetID()
local SET_EXECUTION_TUNE = 0x777 -- 「处刑曲」字段代码

function s.initial_effect(c)
	-- 开启灵摆刻度手续
	aux.EnablePendulumAttribute(c)

	-- 灵摆效果 ①：检索11星灵摆，自身回卡组
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id) -- 灵摆效果 HOPT
	e1:SetCondition(s.pencon)
	e1:SetTarget(s.pentg)
	e1:SetOperation(s.penop)
	c:RegisterEffect(e1)

	-- 怪兽效果 ①：同纵列2张以上魔陷发动时手卡特召，赋予本回合盖放发动「处刑曲」陷阱权限
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id+o*100) -- 怪兽效果 ① HOPT (规范1.6)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)

	-- 怪兽效果 ②：对方连锁己方「处刑曲」发动怪兽·陷阱时，场上·额外表侧除外自身无效
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE+LOCATION_EXTRA)
	e3:SetCountLimit(1,id+o*200) -- 怪兽效果 ② HOPT (规范1.6)
	e3:SetCondition(s.discon)
	e3:SetCost(s.discost)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end

-- ==================== 灵摆效果 ① 逻辑 ====================

function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsMainPhase()
end

function s.thfilter(c)
	return c:IsType(TYPE_PENDULUM) and c:IsLevel(11) and not c:IsCode(id) and c:IsAbleToHand()
end

function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end

function s.penop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,g)
		local c=e:GetHandler()
		if c:IsRelateToEffect(e) then
			Duel.BreakEffect()
			Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end

-- ==================== 怪兽效果 ① 逻辑 ====================

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 校验发动的是魔法·陷阱卡，且该卡所在纵列卡片总数在2张以上
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and rc:IsOnField()
		and rc:GetColumnGroup():GetCount()+1>=2
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.actarget(e,c)
	return c:IsSetCard(SET_EXECUTION_TUNE) and c:IsType(TYPE_TRAP)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 参照《白银之城的钟表》官方源码：赋予本回合把1张「处刑曲」陷阱卡在盖放回合发动的权限
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		e1:SetTargetRange(1,0)
		e1:SetCountLimit(1)
		e1:SetTarget(s.actarget)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end

-- ==================== 怪兽效果 ② 逻辑 ====================

function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 必须存在前一链条
	local prev_ev=ev-1
	if prev_ev<=0 then return false end
	local pe=Duel.GetChainInfo(prev_ev,CHAININFO_TRIGGERING_EFFECT)
	local pp=Duel.GetChainInfo(prev_ev,CHAININFO_TRIGGERING_PLAYER)

	-- 对方连锁自己「处刑曲」卡的效果发动怪兽·陷阱卡的效果
	return ep==1-tp and re:IsActiveType(TYPE_MONSTER+TYPE_TRAP)
		and pp==tp and pe:GetHandler():IsSetCard(SET_EXECUTION_TUNE)
		and Duel.IsChainDisablable(ev)
end

function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsFaceup() and c:IsAbleToRemoveAsCost()
			and (c:IsLocation(LOCATION_MZONE) or c:IsLocation(LOCATION_EXTRA))
	end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end

function s.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end