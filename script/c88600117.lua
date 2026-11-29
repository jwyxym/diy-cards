-- 处刑曲目！生死大舞台 (Passcode: 88600117)
local s,id,o=GetID()
local SET_EXECUTION_TUNE = 0x777 -- 「处刑曲」字段代码

function s.initial_effect(c)
	-- 这个卡名的卡１回合只能发动１张
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e0)

	-- ①：只要自己场上只存在11星·11阶灵摆怪兽或者连接怪兽，对方特召怪兽时使用的怪兽区域由自己选择
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCondition(s.zonecon)
	e1:SetOperation(s.zoneop)
	c:RegisterEffect(e1)

	-- ②：１回合１次，自己把「处刑曲」陷阱卡发动的场合，场上·额外表侧1只灵摆回手
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)

	-- ③：结束阶段抽发动的陷阱数量后洗回，对方可支付1000生命值把效果变成「自己选墓地1张陷阱卡盖放」
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.endcon)
	e3:SetTarget(s.endtg)
	e3:SetOperation(s.endop)
	c:RegisterEffect(e3)

	-- 全局统计：记录本回合自己发动「处刑曲」陷阱卡的数量
	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.regop)
		Duel.RegisterEffect(ge1,0)
	end
end

-- ==================== 全局统计逻辑 ====================

function s.regop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsActiveType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and re:GetHandler():IsSetCard(SET_EXECUTION_TUNE) then
		Duel.RegisterFlagEffect(rp,id,RESET_PHASE+PHASE_END,0,1)
	end
end

-- ==================== 效果 ① 相关逻辑 ====================

-- 校验怪兽是否为“11星·11阶灵摆怪兽或者连接怪兽”以外的怪兽
function s.notvalidfilter(c)
	local is_p11  = c:IsFaceup() and c:IsType(TYPE_PENDULUM) and (c:IsLevel(11) or c:IsRank(11))
	local is_link = c:IsFaceup() and c:IsType(TYPE_LINK)
	return not (is_p11 or is_link)
end

function s.oppospfilter(c,p)
	return c:IsSummonPlayer(p) and c:IsLocation(LOCATION_MZONE)
end

function s.zonecon(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	-- 场上必须有怪兽存在，且不存在任何非规定类型的怪兽
	return #g>0 and not g:IsExists(s.notvalidfilter,1,nil)
		and eg:IsExists(s.oppospfilter,1,nil,1-tp)
end

function s.zoneop(e,tp,eg,ep,ev,re,r,rp)
	local oppo=1-tp
	local sg=eg:Filter(s.oppospfilter,nil,oppo)
	for tc in aux.Next(sg) do
		-- 计算对方主要怪兽区当前可用空格与怪兽当前所在格
		local avail_mask = 0
		for seq=0,4 do
			if Duel.CheckLocation(oppo,LOCATION_MZONE,seq) or seq==tc:GetSequence() then
				avail_mask = avail_mask | (1 << seq)
			end
		end

		if avail_mask>0 then
			Duel.Hint(HINT_CARD,0,id)
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
			-- 对齐 ocgcore 底层：对方玩家0~4格对应高位 16~20 位
			local filter = ~ (avail_mask << 16)
			local zone_bit = Duel.SelectDisableField(tp,1,0,LOCATION_MZONE,filter)
			local new_seq = 0
			for i=0,4 do
				if ((zone_bit >> 16) & (1 << i)) ~= 0 then
					new_seq = i
					break
				end
			end
			if new_seq ~= tc:GetSequence() then
				Duel.MoveSequence(tc,new_seq)
			end
		end
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==tp and re:IsActiveType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and re:GetHandler():IsSetCard(SET_EXECUTION_TUNE)
end

function s.thfilter(c)
	return (c:IsLocation(LOCATION_MZONE) or (c:IsLocation(LOCATION_EXTRA) and c:IsFaceup()))
		and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_MZONE+LOCATION_EXTRA,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_MZONE+LOCATION_EXTRA)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_MZONE+LOCATION_EXTRA,0,1,1,nil)
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ==================== 效果 ③ 相关逻辑 ====================

function s.endcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(tp,id)>0
end

function s.endtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=Duel.GetFlagEffect(tp,id)
	if chk==0 then return ct>0 and Duel.IsPlayerCanDraw(tp,ct) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,ct,tp,LOCATION_HAND)
end

function s.setfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsSSetable()
end

function s.endop(e,tp,eg,ep,ev,re,r,rp)
	local oppo=1-tp
	-- 对方可以支付 1000 生命值将该效果变更为「自己选墓地1张陷阱卡盖放」
	local can_change = Duel.CheckLPCost(oppo,1000)

	if can_change and Duel.SelectYesNo(oppo,aux.Stringid(id,3)) then
		Duel.PayLPCost(oppo,1000)
		-- 效果变为：自己（tp）选墓地1张陷阱卡在自己场上盖放
		if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
			local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
			if #g>0 then
				Duel.SSet(tp,g)
			end
		end
	else
		-- 正常抽卡后洗回手卡
		local ct=Duel.GetFlagEffect(tp,id)
		if ct>0 and Duel.Draw(tp,ct,REASON_EFFECT)==ct then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
			local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,ct,ct,nil)
			if #sg>0 then
				Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
			end
		end
	end
end