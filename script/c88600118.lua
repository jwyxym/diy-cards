-- 今夜的处刑是？ (Passcode: 88600118)
local s,id,o=GetID()
local SET_EXECUTION_TUNE  = 0x777    -- 「处刑曲」字段代码
local CARD_STAGE_ASCENDING = 88600119 -- 「舞台升起」卡号

function s.initial_effect(c)
	-- 记述卡名：「舞台升起」
	aux.AddCodeList(c,CARD_STAGE_ASCENDING)

	-- ①：从卡组把1只11星灵摆怪兽加入手卡；本回合已发动过灵摆卡效果的场合重新盖放
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id) -- ①效果 HOPT
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ②：这张卡被效果送去墓地的场合才能发动。选卡组「处刑曲」陷阱卡或「舞台升起」加入手卡或盖放
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+o*100) -- ②效果独立 HOPT (规范1.6)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)

	-- 全局监听：统计双方本回合是否发动过灵摆怪兽卡的效果
	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.chainop)
		Duel.RegisterEffect(ge1,0)
	end
end

-- ==================== 全局灵摆效果发动监听 ====================

function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsActiveType(TYPE_PENDULUM) or re:GetHandler():IsType(TYPE_PENDULUM) then
		Duel.RegisterFlagEffect(rp,id,RESET_PHASE+PHASE_END,0,1)
	end
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.thfilter(c)
	return c:IsType(TYPE_PENDULUM) and c:IsLevel(11) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end

	-- 自己这个回合已经发动过灵摆怪兽卡的效果的场合，这张卡发动后不去墓地而是重新盖放
	local c=e:GetHandler()
	if Duel.GetFlagEffect(tp,id)>0 and c:IsRelateToEffect(e) and c:IsCanTurnSet() then
		Duel.BreakEffect()
		c:CancelToGrave()
		Duel.ChangePosition(c,POS_FACEDOWN)
		Duel.RaiseEvent(c,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end

function s.setfilter(c,tp)
	local b1 = c:IsSetCard(SET_EXECUTION_TUNE) and c:IsType(TYPE_TRAP)
	local b2 = c:IsCode(CARD_STAGE_ASCENDING)
	if not (b1 or b2) then return false end
	local can_th  = c:IsAbleToHand()
	local can_set = c:IsSSetable() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
	return can_th or can_set
end

function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil,tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
	local tc=g:GetFirst()
	if not tc then return end

	local b1 = tc:IsAbleToHand()
	local b2 = tc:IsSSetable() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0

	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b1 then
		op=0
	else
		op=1
	end

	if op==0 then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	else
		Duel.SSet(tp,tc)
	end
end