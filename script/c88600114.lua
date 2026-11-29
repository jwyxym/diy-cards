-- 处刑曲・犹大之吻 (Passcode: 88600114)
local s,id,o=GetID()
local SET_EXECUTION_TUNE = 0x777 -- 「处刑曲」字段代码

function s.initial_effect(c)
	-- ①：以对方场上1只怪兽为对象无效，同纵列有灵摆怪兽时可追加扩散无效并封锁空格
	--     这个卡名的效果①一回合只能使用一次
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,{id,1})
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	-- ②：额外表侧灵摆3张以上，墓地除外抽1张
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(s.drcon)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and aux.NegateMonsterFilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
	local g=Duel.SelectTarget(tp,aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end

function s.colpfilter(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end

function s.lv11filter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsLevel(11)
end

function s.negate_card(c,e)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DISABLE_EFFECT)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not (tc:IsRelateToEffect(e) and tc:IsFaceup() and not tc:IsDisabled()) then return end

	-- 1. 无效目标怪兽
	s.negate_card(tc,e)

	-- 2. 检查同纵列是否有灵摆怪兽（优化：直接取目标怪兽纵列）
	local col = aux.GetColumn(tc, tp)
	local col_pend = false
	if col then
		local g = Duel.GetFieldGroup(tp, LOCATION_MZONE, LOCATION_MZONE)
		g:Merge(Duel.GetFieldGroup(tp, LOCATION_SZONE, LOCATION_SZONE))
		col_pend = g:IsExists(function(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and aux.GetColumn(c, tp) == col end, 1, nil)
	end
	if not col_pend then return end

	-- 3. 计算扩散次数（我方场上的Lv11灵摆怪兽数量，最多3次）
	local rep_max = Duel.GetMatchingGroupCount(s.lv11filter,tp,LOCATION_MZONE,0,nil)
	rep_max = math.min(rep_max,3)
	if rep_max<=0 then return end

	-- 4. 扩散逻辑
	local cur_negated=Group.FromCards(tc)
	local total_dis_zone=0
	local processed_zones={}

	for step=1,rep_max do
		-- 【修复点】原 aux.Stringbr 改为 aux.Stringid，兼容所有核心
		if not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then break end
		Duel.BreakEffect()

		local new_negated=Group.CreateGroup()

		for neg_c in aux.Next(cur_negated) do
			local p = neg_c:GetControler()
			local loc = neg_c:GetLocation()
			local seq = neg_c:GetSequence()

			-- (A) 同纵列
			local ccol = aux.GetColumn(neg_c,p)
			if ccol then
				local column_targets = {
					{p, LOCATION_MZONE, ccol},
					{p, LOCATION_SZONE, ccol},
					{1-p, LOCATION_MZONE, ccol},
					{1-p, LOCATION_SZONE, ccol},
				}
				for _,z in ipairs(column_targets) do
					local key = z[1].."_"..z[2].."_"..z[3]
					if not processed_zones[key] then
						processed_zones[key]=true
						s.process_zone(z[1],z[2],z[3],e,new_negated,function(mask) total_dis_zone = total_dis_zone | mask end,tp)
					end
				end
			end

			-- (B) 相邻区域
			if seq<=4 then
				if seq>0 then
					local key = p.."_"..loc.."_"..(seq-1)
					if not processed_zones[key] then
						processed_zones[key]=true
						s.process_zone(p,loc,seq-1,e,new_negated,function(mask) total_dis_zone = total_dis_zone | mask end,tp)
					end
				end
				if seq<4 then
					local key = p.."_"..loc.."_"..(seq+1)
					if not processed_zones[key] then
						processed_zones[key]=true
						s.process_zone(p,loc,seq+1,e,new_negated,function(mask) total_dis_zone = total_dis_zone | mask end,tp)
					end
				end
			end
		end

		cur_negated:Merge(new_negated)
	end

	-- 5. 封锁空格
	if total_dis_zone>0 then
		local e_dis=Effect.CreateEffect(c)
		e_dis:SetType(EFFECT_TYPE_FIELD)
		e_dis:SetCode(EFFECT_DISABLE_FIELD)
		e_dis:SetValue(total_dis_zone)
		e_dis:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e_dis,tp)
	end
end

-- 核心：不处理自己场上的格子（只处理对方区域）
function s.process_zone(p,loc,seq,e,new_negated,add_mask_fn,tp)
	if p == tp then return end

	local card = Duel.GetFieldCard(p,loc,seq)
	if card then
		if card:IsFaceup() and not card:IsDisabled() then
			s.negate_card(card,e)
			new_negated:AddCard(card)
		end
	else
		local bit = 0
		if loc==LOCATION_MZONE then
			bit = math.floor(2^seq)
		elseif loc==LOCATION_SZONE then
			bit = math.floor(2^(seq+8))
		end
		if p==1 then
			bit = bit * math.floor(2^16)
		end
		add_mask_fn(bit)
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

function s.exfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end

function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetMatchingGroupCount(s.exfilter,tp,LOCATION_EXTRA,0,nil)>=3
end

function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.drop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Draw(tp,1,REASON_EFFECT)
end
