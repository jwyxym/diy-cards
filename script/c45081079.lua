--幻奏的华歌神 盛放之阿卡贝拉
-- ←0 【灵摆】 0→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：自己主要阶段才能发动。这张卡破坏，从自己的卡组·额外卡组（表侧）·墓地·除外的卡之中
--	 把这张卡以外的1张「幻奏」卡加入手卡。
-- 【怪兽效果】
-- 「幻奏」融合怪兽+光属性怪兽2只
-- ①：这张卡融合·灵摆召唤的场合才能发动。对方场上的表侧表示卡全部效果无效并破坏。
--	 这个效果把龙族怪兽破坏的场合，那之后，给予对方这个效果送去墓地的卡的数量×600伤害。
-- ②：这张卡的攻击力上升场上·额外卡组（表侧）·墓地·除外状态的怪兽数量×100，不能用对方的效果除外。
-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
--
-- 灵摆部分照官方 c26435595（圣菓使 考维曲天使）：EnablePendulumAttribute + MoveToField(LOCATION_PZONE)
local s,id,o=GetID()
local SET_MELO=0x9b   -- 「幻奏」

function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 融合素材：「幻奏」融合怪兽1只 + 光属性怪兽2只
	-- 必须是「幻奏」字段 且 融合怪兽，两者都要判（Card.IsFusionSetCard 只管字段、不管类型）
	aux.AddFusionProcMix(c,false,false,
		s.fmat_melo_fusion,
		aux.FilterBoolFunction(Card.IsFusionAttribute,ATTRIBUTE_LIGHT),
		aux.FilterBoolFunction(Card.IsFusionAttribute,ATTRIBUTE_LIGHT))
	-- 视为灵摆卡（不注册灵摆卡的发动效果）
	aux.EnablePendulumAttribute(c,false)

	-- 灵摆效果①：这张卡破坏，检索1张「幻奏」卡
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e0:SetType(EFFECT_TYPE_IGNITION)
	e0:SetRange(LOCATION_PZONE)
	e0:SetCountLimit(1,id)
	e0:SetTarget(s.pthtg)
	e0:SetOperation(s.pthop)
	c:RegisterEffect(e0)

	-- ①：融合·灵摆召唤的场合，对方场上表侧表示卡全部无效并破坏
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)

	-- ②：攻击力上升场上·额外（表侧）·墓地·除外怪兽数量×100，不能用对方的效果除外
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e2b=Effect.CreateEffect(c)
	e2b:SetType(EFFECT_TYPE_SINGLE)
	e2b:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2b:SetRange(LOCATION_MZONE)
	e2b:SetCode(EFFECT_CANNOT_REMOVE)
	e2b:SetValue(s.rmval)
	c:RegisterEffect(e2b)

	-- ③：怪兽区域的这张卡被破坏的场合，放置到自己的灵摆区域
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.pencon)
	e3:SetTarget(s.pentg)
	e3:SetOperation(s.penop)
	c:RegisterEffect(e3)
end

-- 融合素材：「幻奏」融合怪兽
function s.fmat_melo_fusion(c,fc,subm,mg,sg)
	return c:IsFusionSetCard(SET_MELO) and c:IsFusionType(TYPE_FUSION)
end

-- ===== 灵摆效果① =====
-- 「幻奏」卡（这张卡以外）
function s.pthfilter(c)
	return c:IsSetCard(SET_MELO) and not c:IsCode(id) and c:IsAbleToHand()
end
function s.pthtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsDestructable()
			and Duel.IsExistingMatchingCard(s.pthfilter,tp,
				LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,
		LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.pthop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsDestructable() then return end
	if Duel.Destroy(c,REASON_EFFECT)==0 then return end
	-- 从卡组·额外（表侧）·墓地·除外把1张「幻奏」卡加入手卡
	local g=Duel.GetMatchingGroup(s.pthfilter,tp,
		LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 then
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,sg)
	end
end

-- ===== ① =====
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
		or e:GetHandler():IsSummonType(SUMMON_TYPE_PENDULUM)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil)
	end
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
	if g:GetCount()==0 then return end
	-- 全部效果无效
	for tc in aux.Next(g) do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		tc:RegisterEffect(e2)
	end
	-- 并破坏
	Duel.BreakEffect()
	if Duel.Destroy(g,REASON_EFFECT)==0 then return end
	-- 这个效果把龙族怪兽破坏的场合：给予对方送去墓地的卡的数量×600伤害
	-- 注意：GetOperatedGroup 在没有操作结果时可能为 nil，必须先判空再 Filter
	local og=Duel.GetOperatedGroup()
	if not og or og:GetCount()==0 then return end
	local dg=og:Filter(s.drfilter,nil)
	if dg and dg:GetCount()>0 then
		Duel.BreakEffect()
		Duel.Damage(1-tp,dg:GetCount()*600,REASON_EFFECT)
	end
end
-- 被这个效果破坏、送去墓地的龙族怪兽
function s.drfilter(c)
	return c:GetPreviousLocation()==LOCATION_MZONE and c:IsRace(RACE_DRAGON)
end

-- ===== ② =====
-- 场上·额外卡组（表侧）·墓地·除外状态的怪兽数量
function s.cntval(e,c)
	local ct=0
	for tp=0,1 do
		-- 场上（双方怪兽区）
		ct=ct+Duel.GetMatchingGroupCount(s.faceupmon,tp,LOCATION_MZONE,0,nil)
		-- 墓地（双方）
		ct=ct+Duel.GetMatchingGroupCount(s.gravemon,tp,LOCATION_GRAVE,0,nil)
		-- 除外（双方）
		ct=ct+Duel.GetMatchingGroupCount(s.gravemon,tp,LOCATION_REMOVED,0,nil)
		-- 额外卡组（表侧，双方）
		ct=ct+Duel.GetMatchingGroupCount(s.faceupmon,tp,LOCATION_EXTRA,0,nil)
	end
	return ct
end
-- 墓地/除外状态的怪兽
function s.gravemon(c)
	return c:IsType(TYPE_MONSTER)
end
function s.faceupmon(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
function s.atkval(e,c)
	return s.cntval(e,c)*100
end
-- 不能用对方的效果除外
function s.rmval(e,re,rp)
	return rp==1-e:GetHandlerPlayer()
end

-- ===== ③ =====
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)
	end
end
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
