--巨大战舰 宇外之敌 灾光
-- 卡密：33344422
function c33344422.initial_effect(c)
	-- 允许放置指示物
	c:EnableCounterPermit(0x1f)
	
	-- 效果①：从手卡特殊召唤并放置指示物
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33344422,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,33344422)
	e1:SetCondition(c33344422.spcon)
	e1:SetTarget(c33344422.sptg)
	e1:SetOperation(c33344422.spop)
	c:RegisterEffect(e1)
	
	-- 效果②：取除指示物破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(33344422,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,33344423)
	e2:SetCost(c33344422.descost)
	e2:SetTarget(c33344422.destg)
	e2:SetOperation(c33344422.desop)
	c:RegisterEffect(e2)
	
	-- 效果③：从墓地返回卡组特殊召唤其他巨大战舰怪兽
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(33344422,2))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,33344424)
	e3:SetCost(c33344422.retcost)
	e3:SetTarget(c33344422.rettg)
	e3:SetOperation(c33344422.retop)
	c:RegisterEffect(e3)
end

-- 巨大战舰字段码：0x15 (十进制21)

-- 效果①：特殊召唤条件 - 自己场上存在巨大战舰怪兽
function c33344422.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(c33344422.setfilter,tp,LOCATION_MZONE,0,1,nil)
end

function c33344422.setfilter(c)
	return c:IsSetCard(0x15) and c:IsFaceup()
end

-- 效果①：特殊召唤目标
function c33344422.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,3,0,0x1f)
end

-- 效果①：特殊召唤操作
function c33344422.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		c:AddCounter(0x1f,3)
	end
end

-- 效果②：取除指示物代价
function c33344422.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x1f,1,REASON_COST) end
	e:GetHandler():RemoveCounter(tp,0x1f,1,REASON_COST)
end

-- 效果②：破坏目标
function c33344422.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then 
		-- 检查自己场上除了这张卡以外是否有卡可破坏
		local g1=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,0,e:GetHandler())
		local g2=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD,nil)
		return g1:GetCount()>0 or g2:GetCount()>0
	end
	
	-- 计算破坏的卡
	local g1=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,0,e:GetHandler())
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,g1:GetCount(),0,0)
	
	-- 对方场上的卡破坏数量由效果破坏的巨大战舰怪兽数量决定，操作信息在操作阶段设置
end

-- 效果②：破坏操作
function c33344422.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	
	-- 破坏这张卡以外的自己场上所有卡
	local g1=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,0,c)
	if g1:GetCount()>0 then
		Duel.Destroy(g1,REASON_EFFECT)
	end
	
	-- 统计破坏的巨大战舰怪兽数量
	local og=Duel.GetOperatedGroup()
	local count=og:FilterCount(c33344422.setfilter,nil)
	
	-- 根据数量破坏对方场上的卡
	if count>0 then
		local g2=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD,nil)
		if g2:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local sg=g2:Select(tp,count,count,nil)
			if sg:GetCount()>0 then
				Duel.HintSelection(sg)
				Duel.Destroy(sg,REASON_EFFECT)
			end
		end
	end
end

-- 效果③：返回卡组代价
function c33344422.retcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() end
	Duel.SendtoDeck(e:GetHandler(),nil,0,REASON_COST)
end

-- 效果③：特殊召唤目标
function c33344422.spfilter(c,e,tp)
	return c:IsSetCard(0x15) and c:IsType(TYPE_MONSTER) and not c:IsCode(33344422) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function c33344422.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then 
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<=0 then return false end
		local g=Duel.GetMatchingGroup(c33344422.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
		return g:GetCount()>0
	end
	
	local g=Duel.GetMatchingGroup(c33344422.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_MZONE)
end

-- 效果③：特殊召唤操作
function c33344422.retop(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	
	local g=Duel.GetMatchingGroup(c33344422.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=g:Select(tp,1,1,nil)
		local tc=sg:GetFirst()
		if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- 那之后，选自己场上1只怪兽破坏
			local dg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
			if dg:GetCount()>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
				local desg=dg:Select(tp,1,1,nil)
				if desg:GetCount()>0 then
					Duel.HintSelection(desg)
					Duel.Destroy(desg,REASON_EFFECT)
				end
			end
		end
	end
end