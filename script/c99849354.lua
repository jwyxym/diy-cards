-- 完美的蛇葬
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,99849351)

	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW+CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START
		+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.activate1)
	c:RegisterEffect(e1)


	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+100000)
	e2:SetCondition(s.con2)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.activate2)
	c:RegisterEffect(e2)
end

-- ==========================================================================================================================================================================================================================================

function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,0,1,nil,TYPE_EFFECT)
end

function s.setfilter(c)
	return c:IsCode(99849351)  and c:IsSSetable()
end

-- ① 
function s.trap_filter(c)
	return c:IsType(TYPE_TRAP) and c:IsAbleToDeck()
end

-- ① 
function s.gy_monster_filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end

-- ① 
function s.get_snake_count()
	return Duel.GetMatchingGroupCount(Card.IsCode, 0,
		LOCATION_ONFIELD+LOCATION_GRAVE,
		LOCATION_ONFIELD+LOCATION_GRAVE,
		nil, 99849351)
end

-- ==================== ① ================

function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.trap_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	end

	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)

	local ct = s.get_snake_count()
	if ct >= 1 then
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,1-tp,1)
	end
	if ct >= 2 then
		if Duel.IsExistingMatchingCard(s.gy_monster_filter,tp,LOCATION_GRAVE,0,1,nil) then
			Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
		end
	end
	if ct >= 3 then
		Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,3000)
	end
end

function s.activate1(e,tp,eg,ep,ev,re,r,rp)

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local tg = Duel.SelectMatchingCard(tp,s.trap_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,2,nil)
	if tg:GetCount()>0 then
		Duel.SendtoDeck(tg,tp,SEQ_DECKBOTTOM,REASON_EFFECT)
	end


	local ct = s.get_snake_count()

	-- ● 1张以上
	if ct >= 1 then
		Duel.BreakEffect()
		local dg = Duel.GetDecktopGroup(1-tp, 1)
		if dg:GetCount() > 0 then
			Duel.ConfirmDecktop(1-tp, 1)
			Duel.SendtoHand(dg, tp, REASON_EFFECT)
		end
	end

	-- ● 2张以上
	if ct >= 2 then
		local gy_g = Duel.GetMatchingGroup(s.gy_monster_filter,tp,LOCATION_GRAVE,0,nil)
		if gy_g:GetCount() > 0 then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
			local sg = gy_g:Select(tp,1,math.min(2,gy_g:GetCount()),nil)
			if sg:GetCount() > 0 then
				Duel.SendtoDeck(sg,tp,SEQ_DECKBOTTOM,REASON_EFFECT)
			end
		end
	end

	-- ● 3张以上
	if ct >= 3 then
		Duel.BreakEffect()
		Duel.Recover(tp,3000,REASON_EFFECT)
	end
end

-- ==================== ② ====================

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end

function s.activate2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		Duel.SSet(tp,tc)
		
		if not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,0,1,nil,TYPE_EFFECT) then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
			e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			
			local e2=e1:Clone()
			e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
			tc:RegisterEffect(e2)
		end
	end
end