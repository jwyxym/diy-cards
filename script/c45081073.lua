--科技属 星斗守护者 三角同调
-- 同调怪兽调整＋调整以外的同调怪兽2只以上
-- 这个卡名的①③的效果1回合各能使用1次
-- ①：这张卡同调召唤的场合，可以从以下效果选择1个发动。
--     ●从自己的卡组·墓地把1张「科技属」卡加入手卡。
--     ●选对方场上最多3张卡除外。
-- ②：自己场上的「科技属」怪兽不会被对方的效果破坏。
-- ③：自己·对方回合，把同调召唤的这张卡解放才能发动。
--     从自己的额外卡组·墓地把1只「科技属 星斗守护者」特殊召唤。
--     那之后，可以选自己墓地最多2只5星以下「科技属」同调怪兽当做调整以外的怪兽使用特殊召唤。
--
-- 素材手续照官方 c21123811（宇宙耀变龙）：同调怪兽调整＋调整以外的同调怪兽2只以上
-- 「同调召唤的场合」→ 用 aux.SynCardInfo 记录召唤类型（照官方常规做法）
local s,id,o=GetID()
local SET_TG=0x27            -- 「科技属」
local CODE_STARDUST=99937842 -- 「科技属 星斗守护者」

function s.initial_effect(c)
	-- 同调召唤手续：同调怪兽调整＋调整以外的同调怪兽2只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSynchroType,TYPE_SYNCHRO),aux.NonTuner(Card.IsSynchroType,TYPE_SYNCHRO),2)
	c:EnableReviveLimit()

	-- ①：同调召唤的场合，二选一发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ②：自己场上的「科技属」怪兽不会被对方的效果破坏
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,0)
	e2:SetTarget(s.indtg)
	e2:SetValue(aux.indoval)
	c:RegisterEffect(e2)

	-- ③：自己·对方回合，把同调召唤的这张卡解放，特召「科技属 星斗守护者」
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+10000)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end

-- ===== ① =====
-- 这张卡同调召唤的场合
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 「科技属」卡（卡组·墓地）
function s.thfilter(c)
	return c:IsSetCard(SET_TG) and c:IsAbleToHand()
end
-- 对方场上的卡（可除外）
function s.rmfilter(c)
	return c:IsAbleToRemove()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_ONFIELD,1,nil)
	if chk==0 then return b1 or b2 end
	-- 二选一：两个都能用才弹选择（照官方 c1006081 的 SelectOption + SetLabel 手法）
	local op=0
	if b1 and b2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b2 then
		op=1
	end
	e:SetLabel(op)
	if op==0 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	else
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
	end
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==0 then
		-- ●从自己的卡组·墓地把1张「科技属」卡加入手卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	else
		-- ●选对方场上最多3张卡除外
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,0,LOCATION_ONFIELD,1,3,nil)
		if g:GetCount()>0 then
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end

-- ===== ② =====
-- 「科技属」怪兽
function s.indtg(e,c)
	return c:IsSetCard(SET_TG) and c:IsType(TYPE_MONSTER)
end

-- ===== ③ =====
-- 这张卡是同调召唤出场的
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 代价：把这张卡解放
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
-- 特召对象1：「科技属 星斗守护者」（额外卡组·墓地）
function s.spfilter1(c,e,tp)
	return c:IsCode(CODE_STARDUST) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 特召对象2：自己墓地5星以下的「科技属」同调怪兽
function s.spfilter2(c,e,tp)
	return c:IsSetCard(SET_TG) and c:IsType(TYPE_SYNCHRO) and c:IsType(TYPE_MONSTER)
		and c:IsLevelBelow(5)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter1,tp,LOCATION_EXTRA+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA+LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 从额外卡组·墓地特召1只「科技属 星斗守护者」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g1=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter1),tp,LOCATION_EXTRA+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g1:GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	-- 那之后，可以选自己墓地最多2只5星以下「科技属」同调怪兽
	--   当作调整以外的怪兽使用特殊召唤
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_GRAVE,0,1,nil,e,tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g2=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_GRAVE,0,1,2,nil,e,tp)
	if g2:GetCount()==0 then return end
	Duel.SpecialSummon(g2,0,tp,tp,false,false,POS_FACEUP)
	-- 这些怪兽当作调整以外的怪兽使用：直接去掉其调整属性
	-- 用 EFFECT_REMOVE_TYPE(116) + TYPE_TUNER，照官方 c13391185 / c28669235 / c45467446 的写法
	for sc in aux.Next(g2) do
		if sc:IsLocation(LOCATION_MZONE) and sc:IsFaceup() then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
			e1:SetRange(LOCATION_MZONE)
			e1:SetCode(EFFECT_REMOVE_TYPE)
			e1:SetValue(TYPE_TUNER)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e1)
		end
	end
end
