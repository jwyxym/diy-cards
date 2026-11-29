--骸孽缘灭
local s,id,o=GetID()
local SET_WANGQUAN=0xd87 --「忘泉」字段
local SEQ_BOT=SEQ_DECKBOTTOM or 1
local SEQ_SHF=SEQ_DECKSHUFFLE or 2

function s.initial_effect(c)
	--卡的发动（常规翻开，结束阶段可同步选择发动②效果）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,3))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_SUMMON+TIMING_SPSUMMON+TIMING_MAIN_END+TIMING_END_PHASE)
	e1:SetTarget(s.acttg)
	c:RegisterEffect(e1)

	--①-A（翻开同时发动，不入连锁特召）：对方从墓地·除外状态把怪兽特殊召唤之际，那个无效并回卡组
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_SPSUMMON)
	e2:SetCondition(s.negcon_sp1)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg_sp)
	e2:SetOperation(s.negop_sp)
	c:RegisterEffect(e2)

	--①-A（已在场上表侧发动，不入连锁特召）：同上
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.negcon_sp2)
	c:RegisterEffect(e3)

	--①-B（翻开同时发动，入连锁特召效果）：对方发动包含从墓地·除外状态特殊召唤的效果时，那个发动无效并回卡组
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_TODECK)
	e4:SetType(EFFECT_TYPE_ACTIVATE)
	e4:SetCode(EVENT_CHAINING)
	e4:SetCondition(s.negcon_ch1)
	e4:SetCost(s.negcost)
	e4:SetTarget(s.negtg_ch)
	e4:SetOperation(s.negop_ch)
	c:RegisterEffect(e4)

	--①-B（已在场上表侧发动，入连锁特召效果）：同上
	local e5=e4:Clone()
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCondition(s.negcon_ch2)
	c:RegisterEffect(e5)

	--②（已在场上表侧发动）：自己·对方的结束阶段，对象墓地·除外「忘泉」怪兽回手，之后给予己方海龙族融合数量×300伤害
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_TOHAND+CATEGORY_DAMAGE+CATEGORY_GRAVE_ACTION)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e6:SetCode(EVENT_FREE_CHAIN)
	e6:SetRange(LOCATION_SZONE)
	e6:SetHintTiming(0,TIMING_END_PHASE)
	e6:SetCondition(s.thcon)
	e6:SetTarget(s.thtg)
	e6:SetOperation(s.thop)
	c:RegisterEffect(e6)

	--记录属于本卡名①效果的全部Effect实例（含不入连锁与入连锁），并建立全局动态次数计数与无效回滚
	if not s.eff1 then s.eff1={} end
	s.eff1[e2]=true
	s.eff1[e3]=true
	s.eff1[e4]=true
	s.eff1[e5]=true
	if not s.global_check then
		s.global_check=true
		s.use_chains={[0]={},[1]={}}
		local ge0=Effect.CreateEffect(c)
		ge0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge0:SetCode(EVENT_PHASE_START+PHASE_DRAW)
		ge0:SetOperation(s.resetop)
		Duel.RegisterEffect(ge0,0)
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.chainop)
		Duel.RegisterEffect(ge1,0)
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_CHAIN_NEGATED)
		ge2:SetOperation(s.negop_rollback)
		Duel.RegisterEffect(ge2,0)
	end
end

-- ==================== 全局动态次数追踪与回滚 ====================

function s.resetop(e,tp,eg,ep,ev,re,r,rp)
	s.use_chains[0]={}
	s.use_chains[1]={}
end

function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	if s.eff1[re] then
		local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
		s.use_chains[rp][cid]=true
	end
end

function s.negop_rollback(e,tp,eg,ep,ev,re,r,rp)
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	local p=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_PLAYER)
	if p==0 or p==1 then
		s.use_chains[p][cid]=nil
	end
end

function s.get_used_count(tp)
	local ct=0
	for _ in pairs(s.use_chains[tp]) do
		ct=ct+1
	end
	return ct
end

-- ==================== 常规卡的发动（含结束阶段同步②） ====================

function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.thfilter(chkc) end
	if chk==0 then return true end
	e:SetCategory(0)
	e:SetProperty(0)
	e:SetOperation(nil)
	if Duel.GetCurrentPhase()==PHASE_END
		and Duel.IsExistingTarget(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_DAMAGE+CATEGORY_GRAVE_ACTION)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		e:SetOperation(s.thop)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
		local dam=Duel.GetMatchingGroupCount(s.damfilter,tp,LOCATION_MZONE,0,nil)*300
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
	end
end

-- ==================== 效果 ① 共用校验与 Cost ====================

--自己场上表侧「忘泉」融合怪兽过滤
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_WANGQUAN) and c:IsType(TYPE_FUSION)
end

function s.has_count(tp)
	local maxc=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE,0,nil)
	return s.get_used_count(tp)<maxc
end

function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeckAsCost,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeckAsCost,tp,LOCATION_HAND,0,1,1,nil)
	Duel.SendtoDeck(g,nil,SEQ_BOT,REASON_COST)
end

-- ==================== 效果 ①-A：不入连锁特殊召唤（EVENT_SPSUMMON） ====================

function s.spcheck(c,p)
	return c:IsSummonPlayer(p)
		and (c:IsSummonLocation(LOCATION_GRAVE+LOCATION_REMOVED) or c:IsPreviousLocation(LOCATION_GRAVE+LOCATION_REMOVED))
end

function s.negcon_sp1(e,tp,eg,ep,ev,re,r,rp)
	return s.has_count(tp) and eg:IsExists(s.spcheck,1,nil,1-tp)
end

function s.negcon_sp2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsStatus(STATUS_EFFECT_ENABLED) or c:IsStatus(STATUS_CHAINING) then return false end
	return s.negcon_sp1(e,tp,eg,ep,ev,re,r,rp)
end

function s.negtg_sp(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,#eg,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,eg,#eg,0,0)
end

function s.negop_sp(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	Duel.NegateSummon(eg)
	Duel.SendtoDeck(eg,nil,SEQ_SHF,REASON_EFFECT)
end

-- ==================== 效果 ①-B：入连锁特召效果（EVENT_CHAINING） ====================

function s.negcon_ch1(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not s.has_count(tp) or not Duel.IsChainNegatable(ev) then return false end
	local ex,tg,tc,p,loc=Duel.GetOperationInfo(ev,CATEGORY_SPECIAL_SUMMON)
	if not ex then return false end
	return (loc&(LOCATION_GRAVE+LOCATION_REMOVED))~=0
		or (tg and tg:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE+LOCATION_REMOVED))
end

function s.negcon_ch2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsStatus(STATUS_EFFECT_ENABLED) or c:IsStatus(STATUS_CHAINING) then return false end
	return s.negcon_ch1(e,tp,eg,ep,ev,re,r,rp)
end

function s.negtg_ch(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsAbleToDeck() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_TODECK,eg,1,0,0)
	end
end

function s.negop_ch(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.SendtoDeck(eg,nil,SEQ_SHF,REASON_EFFECT)
	end
end

-- ==================== 效果 ② 结束阶段回手烧血逻辑 ====================

function s.thfilter(c)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsSetCard(SET_WANGQUAN) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end

function s.damfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_SEASERPENT) and c:IsType(TYPE_FUSION)
end

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return Duel.GetCurrentPhase()==PHASE_END
		and c:IsStatus(STATUS_EFFECT_ENABLED) and not c:IsStatus(STATUS_CHAINING)
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.thfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	local dam=Duel.GetMatchingGroupCount(s.damfilter,tp,LOCATION_MZONE,0,nil)*300
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
		local ct=Duel.GetMatchingGroupCount(s.damfilter,tp,LOCATION_MZONE,0,nil)
		if ct>0 then
			Duel.BreakEffect()
			Duel.Damage(1-tp,ct*300,REASON_EFFECT)
		end
	end
end