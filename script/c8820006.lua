-- 轮转的帝王 (Passcode: 88600014)
local s,id,o=GetID()
local SET_MONARCH = 0xbe -- 「帝王」字段

function s.initial_effect(c)
	-- 卡的发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- ①：自己主要阶段发动，选以下1个效果适用
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,id) -- 1效果 HOPT (使用 id)
	e1:SetCondition(s.effcon)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	c:RegisterEffect(e1)

	-- ②：自己回合主要阶段，对方发动的怪兽效果处理时，解放手卡·场上1只攻2400以上/守1000怪兽将该效果无效并破坏
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.discon)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)

	-- ③：只要这张卡在魔陷区域存在，自己不能从额外卡组把怪兽特殊召唤
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetTargetRange(1,0)
	e3:SetTarget(s.splimit)
	c:RegisterEffect(e3)
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.effcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsMainPhase()
end

function s.tdfilter(c)
	local is_monarch = c:IsSetCard(SET_MONARCH) and c:IsType(TYPE_SPELL+TYPE_TRAP)
	return is_monarch and c:IsAbleToDeck()
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end

function s.sumfilter(c)
	return c:IsSummonable(true,nil,1)
end

function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsPlayerCanDraw(tp,1)
		and Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,3,nil)
	local b2=Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
	elseif b1 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1))
	else
		op=Duel.SelectOption(tp,aux.Stringid(id,2))+1
	end
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
		Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,3,tp,LOCATION_GRAVE+LOCATION_REMOVED)
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	else
		e:SetCategory(CATEGORY_SUMMON)
		Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
	end
end

function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==0 then
		-- 分支 1：选3张按喜欢顺序置于卡组最下并抽1张
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		if #g<3 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local sg=g:Select(tp,3,3,nil)
		Duel.HintSelection(sg)
		-- 采用官方标准 aux.PlaceCardsOnDeckBottom：自动弹出排序窗口并移至卡组底
		if aux.PlaceCardsOnDeckBottom(tp,sg)==3 then
			Duel.BreakEffect()
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	else
		-- 分支 2：进行1只怪兽的上级召唤
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
		local g=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			Duel.Summon(tp,tc,true,nil,1)
		end
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

function s.cfilter(c)
	return c:IsType(TYPE_MONSTER) and c:GetAttack()>=2400 and c:GetDefense()==1000 and c:IsReleasableByEffect()
end

function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp and Duel.IsMainPhase() and rp==1-tp
		and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainDisablable(ev)
		and Duel.GetFlagEffect(tp,id+o*100)==0 -- 独立 HOPT 防撞车限制
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil)
end

function s.disop(e,tp,eg,ep,ev,re,r,rp)
	if not s.discon(e,tp,eg,ep,ev,re,r,rp) then return end
	if Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.RegisterFlagEffect(tp,id+o*100,RESET_PHASE+PHASE_END,0,1)
		Duel.Hint(HINT_CARD,0,id)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
		if #g>0 and Duel.Release(g,REASON_EFFECT)>0 then
			if Duel.NegateEffect(ev) then
				local rc=re:GetHandler()
				if rc and rc:IsRelateToEffect(re) then
					Duel.Destroy(rc,REASON_EFFECT)
				end
			end
		end
	end
end

-- ==================== 效果 ③ 额外封锁逻辑 ====================

function s.splimit(e,c,sump,sumtype,sumpos,target_p)
	return c:IsLocation(LOCATION_EXTRA)
end