-- 炎帝之臣仆 贝利塔罗斯 (Passcode: 88600012)
local s,id,o=GetID()

function s.initial_effect(c)
	-- ①：展示手卡自身发动。选1个效果适用。这个回合不能从额外卡组特召
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.activate1)
	c:RegisterEffect(e1)

	-- ②：送去墓地时动态注册下个回合准备阶段的处理（参考《弧光勇烈龙》官方标准架构）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+o*100) -- HOPT 防冲突限制
	e2:SetOperation(s.regop)
	c:RegisterEffect(e2)

	-- 全局统计：本回合己方是否从额外卡组特殊召唤过怪兽
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)

	-- 全局统计：严格记录每回合双方上级召唤的次数（纯净数组，绝无多重结转Bug）
	if not s.global_check then
		s.global_check=true
		s.adv_count={}
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SUMMON_SUCCESS)
		ge1:SetOperation(s.checkop)
		Duel.RegisterEffect(ge1,0)
	end
end

function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA)
end

-- ==================== 全局统计上级召唤次数 ====================

function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	while tc do
		if tc:IsSummonType(SUMMON_TYPE_ADVANCE) then
			local turn=Duel.GetTurnCount()
			s.adv_count[turn]=(s.adv_count[turn] or 0)+1
		end
		tc=eg:GetNext()
	end
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.splimit(e,c,sump,sumtype,sumpos,target_p,se)
	return c:IsLocation(LOCATION_EXTRA)
end

function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return not c:IsPublic() and Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
	end
	Duel.ConfirmCards(1-tp,c)
	-- 誓约限制：这个回合，自己不能把额外卡组的怪兽特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH+EFFECT_FLAG_CLIENT_HINT)
	e1:SetDescription(aux.Stringid(id,4))
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local b2=c:IsAbleToGrave() and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_HAND,1,nil,tp,POS_FACEUP)
	if chk==0 then return b1 or b2 end

	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
	elseif b1 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1))
		op=0
	else
		op=Duel.SelectOption(tp,aux.Stringid(id,2))
		op=1
	end
	e:SetLabel(op)

	if op==0 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	else
		e:SetCategory(CATEGORY_TOGRAVE+CATEGORY_REMOVE)
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,c,1,0,0)
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_HAND)
	end
end

function s.activate1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	if op==0 then
		-- 分支 1：这张卡特殊召唤，那之后对方失去1000点基本分
		if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
			Duel.BreakEffect()
			local lp=Duel.GetLP(1-tp)
			Duel.SetLP(1-tp,math.max(0,lp-1000))
		end
	else
		-- 分支 2：这张卡送去墓地，那之后把对方手卡随机选1张直到这个回合的结束阶段表侧除外
		if c:IsRelateToEffect(e) and Duel.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
			local g=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
			if #g>0 then
				local sg=g:Filter(Card.IsAbleToRemove,nil,tp,POS_FACEUP):RandomSelect(tp,1)
				local tc=sg:GetFirst()
				if tc then
					Duel.BreakEffect()
					Duel.Remove(tc,POS_FACEUP,REASON_EFFECT+REASON_TEMPORARY)
					-- 结束阶段回归手卡
					local e1=Effect.CreateEffect(c)
					e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
					e1:SetCode(EVENT_PHASE+PHASE_END)
					e1:SetReset(RESET_PHASE+PHASE_END)
					e1:SetLabelObject(tc)
					e1:SetCountLimit(1)
					e1:SetOperation(s.retop)
					Duel.RegisterEffect(e1,tp)
				end
			end
		end
	end
end

function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc and tc:IsLocation(LOCATION_REMOVED) then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

-- 送墓时触发：动态注册下个回合准备阶段生效的一次性效果
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,3))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1)
	-- 核心防死锁 1：跨回合重置保护，下下回合前自动清空
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,2)
	e1:SetCondition(s.spcon2)
	e1:SetTarget(s.sptg2)
	e1:SetOperation(s.spop2)
	c:RegisterEffect(e1)
end

-- 核心防抢跑 2：判定当前回合数绝对不能等于送墓时的回合数！当次回合 100% 不会发动！
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnCount()~=e:GetHandler():GetTurnID()
end

function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 核心防死锁 3：一旦发动立刻物理自毁该效果，绝无触发第 2 次的可能性！
	e:Reset()
	local turn=Duel.GetTurnCount()
	local prev_ct=s.adv_count[turn-1] or 0
	if prev_ct*800>=2000 then
		e:SetCategory(CATEGORY_REMOVE)
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_HAND)
	else
		e:SetCategory(0)
	end
end

function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 精确读取上个回合（当前回合 - 1）的上级召唤总次数
	local turn=Duel.GetTurnCount()
	local prev_ct=s.adv_count[turn-1] or 0
	local lose_val=prev_ct*800
	if lose_val>0 then
		local lp=Duel.GetLP(1-tp)
		Duel.SetLP(1-tp,math.max(0,lp-lose_val))

		-- 失去2000以上基本分的场合，再把对方手卡确认并选1张直到结束阶段除外
		if lose_val>=2000 then
			local hg=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
			if #hg>0 then
				Duel.BreakEffect()
				Duel.ConfirmCards(tp,hg)
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
				local sg=hg:FilterSelect(tp,Card.IsAbleToRemove,1,1,nil,tp,POS_FACEUP)
				local tc=sg:GetFirst()
				if tc then
					Duel.Remove(tc,POS_FACEUP,REASON_EFFECT+REASON_TEMPORARY)
					-- 结束阶段回归手卡
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
					e1:SetCode(EVENT_PHASE+PHASE_END)
					e1:SetReset(RESET_PHASE+PHASE_END)
					e1:SetLabelObject(tc)
					e1:SetCountLimit(1)
					e1:SetOperation(s.retop)
					Duel.RegisterEffect(e1,tp)
				end
				Duel.ShuffleHand(1-tp)
			end
		end
	end
end