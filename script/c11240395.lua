-- 冰雪型 绝对冲击波
local s,id=GetID()
local SET_ICE_SNOW = 0xb96 -- 「冰雪型」

function s.initial_effect(c)
	-- ①：对方场上非额外特招怪兽全部返回卡组；没有的场合对方墓地·除外的怪兽全部返回卡组（卡名1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tdtg1)
	e1:SetOperation(s.tdop1)
	c:RegisterEffect(e1)

	-- ②：把墓地·除外的这张卡返回卡组，自己墓地·除外的卡全部返回卡组·额外卡组，回额外每3张抽1张
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCost(s.tdcost)
	e2:SetTarget(s.tdtg2)
	e2:SetOperation(s.tdop2)
	c:RegisterEffect(e2)
end

-- 效果①：过滤与处理
function s.chkfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA)
end
function s.tdfilter1(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) and c:IsAbleToDeck()
end
function s.tdfilter2(c)
	return c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.tdtg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.tdfilter1,tp,0,LOCATION_MZONE,1,nil)
	local b2=not Duel.IsExistingMatchingCard(s.chkfilter,tp,0,LOCATION_MZONE,1,nil)
		and Duel.IsExistingMatchingCard(s.tdfilter2,tp,0,LOCATION_GRAVE+LOCATION_REMOVED,1,nil)
	if chk==0 then return b1 or b2 end
	if b1 then
		local g=Duel.GetMatchingGroup(s.tdfilter1,tp,0,LOCATION_MZONE,nil)
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,0,0)
	else
		local g=Duel.GetMatchingGroup(s.tdfilter2,tp,0,LOCATION_GRAVE+LOCATION_REMOVED,nil)
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,1-tp,LOCATION_GRAVE+LOCATION_REMOVED)
	end
end
function s.tdop1(e,tp,eg,ep,ev,re,r,rp)
	local g1=Duel.GetMatchingGroup(s.tdfilter1,tp,0,LOCATION_MZONE,nil)
	if #g1>0 then
		Duel.SendtoDeck(g1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	elseif not Duel.IsExistingMatchingCard(s.chkfilter,tp,0,LOCATION_MZONE,1,nil) then
		local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter2),tp,0,LOCATION_GRAVE+LOCATION_REMOVED,nil)
		if #g2>0 then
			Duel.SendtoDeck(g2,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end

-- 效果②：Cost、Target、Operation
function s.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToDeckAsCost() end
	Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tdtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,c) end
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,c)
	local exct=g:FilterCount(Card.IsType,nil,TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,math.floor(exct/3))
end
function s.tdop2(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(Card.IsAbleToDeck),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
		local og=Duel.GetOperatedGroup()
		local ct=math.floor(og:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)/3)
		if ct>0 then
			Duel.Draw(tp,ct,REASON_EFFECT)
		end
	end
end