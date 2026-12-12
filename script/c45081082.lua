--馥郁合奏
-- （场地魔法；「规则上当作「幻奏」卡」由 DB 的 setcode 处理，代码里不写）
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：自己场上存在「幻奏」融合怪兽的场合，场上的表侧表示怪兽变成光属性。
-- ②：以自己场上1只「幻奏」怪兽为对象才能发动。那只怪兽回到手卡·额外卡组，从卡组把1张「幻奏」卡加入手卡。
--     那之后，自己场上没有怪兽的场合，可以再从卡组把1张「固定音型」或「独奏的第1乐章」加入手卡，选1张手卡丢弃。
-- ③：对方怪兽的攻击宣言时才能发动。选自己墓地·除外状态的1只「幻奏」怪兽守备表示特殊召唤。
local s,id,o=GetID()
local SET_MELO=0x9b
local CODE_OSTINATO=9113513     -- 「固定音型」
local CODE_FIRSTMOV=44256816    -- 「独奏的第1乐章」

function s.initial_effect(c)
	-- 作为场地魔法的发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e0)

	-- ①：自己场上有「幻奏」融合怪兽时，场上的表侧表示怪兽变成光属性
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetCondition(s.attcon)
	e1:SetValue(ATTRIBUTE_LIGHT)
	c:RegisterEffect(e1)

	-- ②：把场上1只「幻奏」怪兽回到手卡·额外卡组，检索「幻奏」卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)

	-- ③：对方怪兽的攻击宣言时，从墓地·除外把1只「幻奏」怪兽守备表示特召
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1,id+10000)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end

-- ===== ① =====
-- 自己场上存在「幻奏」融合怪兽
function s.fusfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_MELO) and c:IsType(TYPE_FUSION)
end
function s.attcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_MZONE,0,1,nil)
end

-- ===== ② =====
-- 自己场上表侧表示的「幻奏」怪兽
function s.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_MELO) and c:IsType(TYPE_MONSTER)
end
function s.thfilter(c)
	return c:IsSetCard(SET_MELO) and c:IsAbleToHand()
end
-- 「固定音型」或「独奏的第1乐章」
function s.th2filter(c)
	return c:IsCode(CODE_OSTINATO,CODE_FIRSTMOV) and c:IsAbleToHand()
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tgfilter(chkc) end
	if chk==0 then
		return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil)
			and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	-- 那只怪兽回到手卡·额外卡组
	-- 融合·同调·超量·连接怪兽回额外卡组，其余的回到手卡
	if tc:IsType(TYPE_XYZ+TYPE_FUSION+TYPE_SYNCHRO+TYPE_LINK) then
		Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	else
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	end
	-- 从卡组把1张「幻奏」卡加入手卡
	if not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g1=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g1:GetCount()==0 then return end
	Duel.SendtoHand(g1,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,g1)
	-- 那之后，自己场上没有怪兽的场合，可以再从卡组把1张「固定音型」或「独奏的第1乐章」加入手卡，选1张手卡丢弃
	if Duel.GetMatchingGroupCount(nil,tp,LOCATION_MZONE,0,nil)>0 then return end
	if not Duel.IsExistingMatchingCard(s.th2filter,tp,LOCATION_DECK,0,1,nil) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g2=Duel.SelectMatchingCard(tp,s.th2filter,tp,LOCATION_DECK,0,1,1,nil)
	if g2:GetCount()==0 then return end
	Duel.SendtoHand(g2,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,g2)
	-- 选1张手卡丢弃
	Duel.ShuffleHand(tp)
	if Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
		local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil)
		if dg:GetCount()>0 then
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
		end
	end
end

-- ===== ③ =====
-- 对方怪兽的攻击宣言时
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	return a~=nil and a:IsControler(1-tp)
end
-- 自己墓地·除外状态的「幻奏」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(SET_MELO) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
