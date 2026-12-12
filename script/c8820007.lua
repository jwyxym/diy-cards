-- 旧世坏·香格里拉 (Passcode: 88600015)
local s,id,o=GetID()
local SET_KASHTIRA = 0x189 -- 「俱舍怒威族」官方字段

function s.initial_effect(c)
	-- 规则效果：这张卡在规则上当作「俱舍怒威族」卡使用（全区域生效）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(SET_KASHTIRA)
	c:RegisterEffect(e0)

	-- 卡的发动：这个卡名的卡在1回合只能发动1张
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.actop)
	c:RegisterEffect(e1)

	-- ①：这张卡发动的回合的主要阶段，除外卡组·墓地·超量素材1张「俱舍怒威族」卡，检索1只「俱舍怒威族」怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,id) -- ①效果独立 HOPT
	e2:SetCondition(s.thcon)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)

	-- ②：自己主要阶段，从手卡把1只自己场上没有相同属性的7星怪兽特殊召唤
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1,id+o*100) -- ②效果独立 HOPT (遵循规则1.6)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end

-- ==================== 卡的发动标记 ====================

function s.actop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 精确记录“这张卡发动的回合”
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)>0
end

function s.thfilter(c)
	return c:IsSetCard(SET_KASHTIRA) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end

function s.xyzfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
end

-- 校验：满足可作为代价除外，且除外该卡后卡组依然存在可检索的「俱舍怒威族」怪兽
function s.rmfilter(c,tp)
	return c:IsSetCard(SET_KASHTIRA) and c:IsAbleToRemoveAsCost()
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,c)
end

function s.get_cost_group(tp)
	local g1=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,tp)
	local xg=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_MZONE,0,nil)
	local g2=Group.CreateGroup()
	for xc in aux.Next(xg) do
		g2:Merge(xc:GetOverlayGroup())
	end
	g1:Merge(g2:Filter(s.rmfilter,nil,tp))
	return g1
end

function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return #s.get_cost_group(tp)>0 end
	local g=s.get_cost_group(tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local sg=g:Select(tp,1,1,nil)
	local from_deck=sg:GetFirst():IsLocation(LOCATION_DECK)
	Duel.Remove(sg,POS_FACEUP,REASON_COST)
	if from_deck then
		Duel.ShuffleDeck(tp)
	end
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

function s.attrfilter(c,attr)
	return c:IsFaceup() and c:IsAttribute(attr)
end

function s.spfilter(c,e,tp)
	return c:IsLevel(7) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and not Duel.IsExistingMatchingCard(s.attrfilter,tp,LOCATION_MZONE,0,1,nil,c:GetAttribute())
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end