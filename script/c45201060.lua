-- 格斗天王 八雲
local s,id=GetID()

local BOTTOM        = LINK_MARKER_BOTTOM          -- ↓
local BOTTOM_RIGHT  = LINK_MARKER_BOTTOM_RIGHT    -- ↘
local RIGHT         = LINK_MARKER_RIGHT           -- →
local BOTTOM_LEFT   = LINK_MARKER_BOTTOM_LEFT     -- ↙
local LEFT          = LINK_MARKER_LEFT            -- ←

-- 箭头顺序：↓·↙·←·↙·↓·↘·→
local MOVE_SEQ = {BOTTOM, BOTTOM_LEFT, LEFT, BOTTOM_LEFT, BOTTOM, BOTTOM_RIGHT, RIGHT}

local CODE_KYO = 45201030 -- 「格斗天王 草薙京」

function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end

-- ==================== 条件判定 ====================

function s.cfilter(c)
	return c:IsFaceup() and c:IsCode(CODE_KYO)
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end

-- ==================== 过滤 ====================

function s.linkfilter(c)
	return c:IsType(TYPE_LINK) and c:GetLink()==1
end

function s.attfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) or c:IsAttribute(ATTRIBUTE_LIGHT) or c:IsAttribute(ATTRIBUTE_DARK)
end

function s.destfilter(c)
	return true
end

-- ==================== 选卡 ====================

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 1. 对方场上至少1张卡
		if not Duel.IsExistingMatchingCard(s.destfilter,tp,0,LOCATION_ONFIELD,1,nil) then return false end
		-- 2. 额外卡组至少1只连接1
		if not Duel.IsExistingMatchingCard(s.linkfilter,tp,LOCATION_EXTRA,0,1,nil) then return false end
		-- 3. 手卡/卡组至少2种不同属性（炎/光/暗）
		local g=Duel.GetMatchingGroup(s.attfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
		if g:GetCount()<2 then return false end
		local atts={}
		for tc in aux.Next(g) do
			if tc:IsAttribute(ATTRIBUTE_FIRE) then atts[ATTRIBUTE_FIRE]=true end
			if tc:IsAttribute(ATTRIBUTE_LIGHT) then atts[ATTRIBUTE_LIGHT]=true end
			if tc:IsAttribute(ATTRIBUTE_DARK) then atts[ATTRIBUTE_DARK]=true end
		end
		local cnt=0
		for _ in pairs(atts) do cnt=cnt+1 end
		return cnt>=2
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end

-- ==================== 效果处理 ====================

function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 1. 逐张展示连接1怪兽，记录箭头是否匹配
	local match=true
	for i=1,#MOVE_SEQ do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local sg=Duel.SelectMatchingCard(tp,s.linkfilter,tp,LOCATION_EXTRA,0,1,1,nil)
		if sg:GetCount()==0 then match=false; break end
		local tc=sg:GetFirst()
		Duel.ConfirmCards(1-tp,tc)
		if tc:GetLinkMarker()~=MOVE_SEQ[i] then match=false end
	end

	-- 2. 展示手卡·卡组2只怪兽（只给对手展示一次）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local ag=Duel.SelectMatchingCard(tp,s.attfilter,tp,LOCATION_HAND+LOCATION_DECK,0,2,2,nil)
	Duel.ConfirmCards(1-tp,ag)

	-- 3. 卡组单独处理：再给自己看一次 + 洗切
	local from_deck=false
	for tc in aux.Next(ag) do
		if tc:IsLocation(LOCATION_DECK) then
			Duel.ConfirmCards(tp,tc)
			from_deck=true
		end
	end
	if from_deck then Duel.ShuffleDeck(tp) end

	-- 4. 判定 2 种不同属性（炎/光/暗）
	local atts={}
	for tc in aux.Next(ag) do
		if tc:IsAttribute(ATTRIBUTE_FIRE) then atts[ATTRIBUTE_FIRE]=true end
		if tc:IsAttribute(ATTRIBUTE_LIGHT) then atts[ATTRIBUTE_LIGHT]=true end
		if tc:IsAttribute(ATTRIBUTE_DARK) then atts[ATTRIBUTE_DARK]=true end
	end
	local cnt=0
	for _ in pairs(atts) do cnt=cnt+1 end

	-- 5. 箭头匹配 + 2种属性 → 破坏最多3张；否则100伤害
	if match and ag:GetCount()==2 and cnt>=2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=Duel.SelectMatchingCard(tp,s.destfilter,tp,0,LOCATION_ONFIELD,1,3,nil)
		if dg:GetCount()>0 then
			Duel.Destroy(dg,REASON_EFFECT)
		end
	else
		Duel.Damage(tp,100,REASON_EFFECT)
	end
end
