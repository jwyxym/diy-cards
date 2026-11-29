-- c12265011.lua
-- 赋辞·超量怪兽
local s,id,o=GetID()
function s.initial_effect(c)
	-- 规则上当作「赋辞」卡使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x52a4)
	c:RegisterEffect(e0)

	-- 超量召唤：素材2只，等级自由
	aux.AddXyzProcedureLevelFree(c,s.mfilter,nil,2,2)
	c:EnableReviveLimit()

	-- ① 拦截送墓：大宇宙式重定向
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(LOCATION_DECK)
	e2:SetTargetRange(0,0xff)
	e2:SetTarget(s.rmtg)
	c:RegisterEffect(e2)

	-- 【核心保险】：送入墓地的瞬间，直接洗回卡组
	local e2b=Effect.CreateEffect(c)
	e2b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2b:SetCode(EVENT_TO_GRAVE)
	e2b:SetRange(LOCATION_MZONE)
	e2b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2b:SetCondition(s.gravecon)
	e2b:SetOperation(s.graveop)
	c:RegisterEffect(e2b)

	-- ② 对方把卡的效果发动时才能发动。那张卡回到卡组。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCountLimit(1,122650112)
	e3:SetCondition(s.negcon)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)

	-- ③ 墓地存在，包含回卡组效果发动时
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCountLimit(1,122650113)
	e4:SetCondition(s.gycon)
	e4:SetTarget(s.gytg)
	e4:SetOperation(s.gyop)
	c:RegisterEffect(e4)
end

-- 素材过滤器
function s.mfilter(c,xyzc)
	local code=c:GetCode()
	local ok_code = code == 12265004 or code == 12265005 or code == 12265006 or code == 12265007 or
	                code == 12265008 or code == 12265009 or code == 12265010 or code == 12265011
	return ok_code and c:IsFaceup() and not c:IsType(TYPE_TOKEN)
end

-- ==================== ① ====================
-- 拦截判定（作为双保险）
function s.rmtg(e,c)
	return c:GetControler() ~= e:GetHandlerPlayer() and aux.DimensionalFissureTarget(e,c)
end

-- 墓地触发：只要有对方的卡进墓就捞出来
function s.gravecon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(function(c)
		return c:GetControler()~=tp and c:IsLocation(LOCATION_GRAVE)
	end, 1, nil)
end

function s.graveop(e,tp,eg,ep,ev,re,r,rp)
	-- 提取所有掉进墓地的对方卡
	local g=eg:Filter(function(c)
		return c:GetControler()~=tp and c:IsLocation(LOCATION_GRAVE)
	end, nil)
	
	if g:GetCount()>0 then
		-- 强制洗回对方卡组
		Duel.SendtoDeck(g, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
	end
end

-- ==================== ② ====================
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:GetHandler():IsRelateToEffect(re)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local tc=re:GetHandler()
	if tc:IsRelateToEffect(re) and not tc:IsStatus(STATUS_LEAVE_CONFIRMED) then
		Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end

-- ==================== ③ ====================
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return false end
	if not re or not re:GetHandler() then return false end
	return re:IsHasCategory(CATEGORY_TODECK) or re:IsHasCategory(CATEGORY_TOEXTRA)
end
function s.gyfilter(c)
	local code=c:GetCode()
	local ok_code = code == 12265004 or code == 12265005 or code == 12265006 or code == 12265007 or
	                code == 12265008 or code == 12265009 or code == 12265010 or code == 12265011
	return ok_code and c:IsAbleToDeck()
end
function s.spfilter(c,e,tp)
	return not c:IsAttribute(ATTRIBUTE_LIGHT) and not c:IsAttribute(ATTRIBUTE_DARK)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local b1=Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil)
		local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		return b1 and b2
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp, s.gyfilter, tp, LOCATION_GRAVE, 0, 1, 1, nil)
	if g:GetCount()==0 then return end
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	Duel.BreakEffect()

	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=Duel.SelectMatchingCard(tp, s.spfilter, tp, LOCATION_GRAVE, 0, 1, 1, nil, e, tp)
	if sg:GetCount()>0 then
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
