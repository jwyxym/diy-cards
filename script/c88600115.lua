-- 处刑曲・水幕倒悬天 (Passcode: 88600115)
local s,id=GetID()
local SET_EXECUTION_TUNE = 0x777 -- 「处刑曲」字段代码

function s.initial_effect(c)
	-- ①：对方发动场上以外怪兽效果时无效并破坏/贴魔陷区，赋予己方抗性
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.discon)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)

	-- ②：墓地除外，场上·额外表侧11星灵摆回手，之后可从手卡·额外表侧特召11星怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and (loc&LOCATION_ONFIELD==0)
		and Duel.IsChainDisablable(ev)
end

function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	local rc=re:GetHandler()
	if rc:IsDestructable() and rc:IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end

function s.indtg(e,c)
	local b1 = c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsLevel(11)
	local b2 = c:IsFacedown()
	return b1 or b2
end

function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	local c=e:GetHandler()

	-- 1. 尝试无效
	if not Duel.NegateEffect(ev) then
		-- 无效失败，仅给抗性
		s.apply_indestructable(c, tp)
		return
	end

	-- 2. 尝试破坏（场上卡才破坏，手卡/除外不破坏）
	local destroyed = false
	if rc:IsRelateToEffect(re) and rc:IsOnField() and rc:IsDestructable() then
		destroyed = Duel.Destroy(rc, REASON_EFFECT) > 0
	end

	-- 3. 判断是否能贴：破坏成功送墓，或原本就在墓地/除外/手卡
	local can_place = (destroyed and rc:IsLocation(LOCATION_GRAVE))
		or (not destroyed and rc:IsLocation(LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED) and rc:IsRelateToEffect(re))

	if can_place then
		-- 空间检查（以我方为执行主体检查对方魔陷区）
		if Duel.GetLocationCount(1-tp, LOCATION_SZONE, tp, LOCATION_REASON_TOFIELD) > 0
			and Duel.SelectYesNo(tp, aux.Stringid(id,1)) then

			Duel.BreakEffect()

			-- 先改为永续陷阱类型（使用标准 RESETS_STANDARD）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET-RESET_LEAVE)
			rc:RegisterEffect(e1)

			-- 视为「处刑曲」陷阱怪兽
			local e0=Effect.CreateEffect(c)
			e0:SetType(EFFECT_TYPE_SINGLE)
			e0:SetCode(EFFECT_ADD_SETCODE)
			e0:SetValue(SET_EXECUTION_TUNE)
			e0:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET-RESET_LEAVE)
			rc:RegisterEffect(e0)

			-- 再移动到对方魔陷区
			local move = Duel.MoveToField(rc, tp, 1-tp, LOCATION_SZONE, POS_FACEUP, true)
			if move and rc:IsLocation(LOCATION_SZONE) then
				-- 挂列破坏效果（不手动 RaiseEvent）
				local e2=Effect.CreateEffect(c)
				e2:SetDescription(aux.Stringid(id,2))
				e2:SetCategory(CATEGORY_DESTROY)
				e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
				e2:SetCode(EVENT_MOVE)
				e2:SetRange(LOCATION_SZONE)
				e2:SetCountLimit(2)
				e2:SetCondition(s.descon)
				e2:SetTarget(s.destg)
				e2:SetOperation(s.desop)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET-RESET_LEAVE)
				rc:RegisterEffect(e2)
			end
		end
	end

	-- 4. 这个回合自己场上的11星灵摆怪兽以及里侧表示的卡不会被效果破坏（无论是否贴都给）
	s.apply_indestructable(c, tp)
end

-- 提取抗性赋予，避免 goto
function s.apply_indestructable(c, tp)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetTargetRange(LOCATION_ONFIELD,0)
	e3:SetTarget(s.indtg)
	e3:SetValue(1)
	e3:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e3,tp)
end

-- 纵列 3 张卡以上自动炸列
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_SZONE) or not c:IsFaceup() then return false end
	local g=c:GetColumnGroup()
	g:AddCard(c)
	return g:GetCount()>=3
end

function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	local g=c:GetColumnGroup()
	g:AddCard(c)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local g=c:GetColumnGroup()
	g:AddCard(c)
	if #g>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

function s.thfilter(c)
	return c:IsFaceup()
		and c:IsType(TYPE_PENDULUM)
		and c:IsLevel(11)
		and c:IsAbleToHand()
		and (c:IsLocation(LOCATION_EXTRA) or c:IsLocation(LOCATION_MZONE))
end

function s.spfilter(c,e,tp)
	if not c:IsLevel(11) then return false end
	if c:IsLocation(LOCATION_HAND) then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	elseif c:IsLocation(LOCATION_EXTRA) then
		return c:IsFaceup()
			and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	return false
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_MZONE+LOCATION_EXTRA,0,1,nil)
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_MZONE+LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_EXTRA)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_MZONE+LOCATION_EXTRA,0,1,1,nil)
	if #g==0 then return end

	if Duel.SendtoHand(g,nil,REASON_EFFECT)>0
		and g:GetFirst():IsLocation(LOCATION_HAND) then

		Duel.ConfirmCards(1-tp,g)

		local sg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,nil,e,tp)
		if #sg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local sc=sg:Select(tp,1,1,nil):GetFirst()
			if sc then
				Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
