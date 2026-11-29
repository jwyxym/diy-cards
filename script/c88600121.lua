-- 镨莉米昂 (Passcode: 88600121)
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

	-- 怪兽效果 ①：双方回合展示盖放的「处刑曲」陷阱，在同纵列主要怪兽区特召
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o*100) -- 怪兽效果 ① HOPT (规范1.6)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)

	-- 怪兽效果 ②：同纵列「处刑曲」陷阱卡发动时，给该效果追加效果（完全不入连锁）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS) -- 修正：严格采用不入连锁的连续效果
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.addcon)
	e3:SetOperation(s.addop)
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

function s.costfilter(c,tp)
	if not (c:IsFacedown() and c:IsControler(tp) and c:IsLocation(LOCATION_SZONE) and c:GetSequence()<=4) then return false end
	local seq=c:GetSequence()
	return Duel.CheckLocation(tp,LOCATION_MZONE,seq)
		and c:IsSetCard(SET_EXECUTION_TUNE) and c:IsType(TYPE_TRAP)
end

function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_SZONE,0,1,nil,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_SZONE,0,1,1,nil,tp)
	Duel.ConfirmCards(1-tp,g)
	e:SetLabel(g:GetFirst():GetSequence())
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local seq=e:GetLabel()
	if c:IsRelateToEffect(e) and Duel.CheckLocation(tp,LOCATION_MZONE,seq) then
		local zone=1<<seq
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zone)
	end
end

-- ==================== 怪兽效果 ② 逻辑（不入连锁追加效果） ====================

function s.setfilter(c)
	return c:IsSetCard(SET_EXECUTION_TUNE) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end

function s.addcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	-- 校验自身本回合尚未消耗独立 HOPT
	if Duel.GetFlagEffect(tp,id+o*200)>0 then return false end
	-- 必须是同纵列发动的「处刑曲」陷阱卡
	return re:IsActiveType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and rc:IsSetCard(SET_EXECUTION_TUNE)
		and c:GetColumnGroup():IsContains(rc)
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
end

function s.addop(e,tp,eg,ep,ev,re,r,rp)
	-- 双重安全过滤
	if not s.addcon(e,tp,eg,ep,ev,re,r,rp) then return end

	-- 不入连锁直接弹窗询问玩家是否为该陷阱追加效果
	if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 消耗本回合该效果独立使用次数
		Duel.RegisterFlagEffect(tp,id+o*200,RESET_PHASE+PHASE_END,0,1)
		Duel.Hint(HINT_CARD,0,id)

		-- 原生底层改写：直接替换链条 ev 的处理函数，完全不增加连锁块！
		local op=re:GetOperation()
		local custom_op=function(e,tp,eg,ep,ev,re,r,rp)
			-- 1. 先执行原陷阱自身的效果处理
			if op then op(e,tp,eg,ep,ev,re,r,rp) end

			-- 2. ●那之后，可以选卡组１张「处刑曲」陷阱卡在自己场上盖放
			if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
				and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
				and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
				Duel.BreakEffect()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
				local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
				if #g>0 then
					Duel.SSet(tp,g)
				end
			end
		end
		Duel.ChangeChainOperation(ev,custom_op)
	end
end