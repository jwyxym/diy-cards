--海水过滤器
local s,id=GetID()

function s.initial_effect(c)
	-- ①：这张卡加入手卡的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	-- ★ 核心修复：加上 DELAY，防止连锁时被卡时点
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	-- 抽卡阶段抽上手也触发
	local e1b=Effect.CreateEffect(c)
	e1b:SetDescription(aux.Stringid(id,0))
	e1b:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1b:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1b:SetCode(EVENT_DRAW)
	e1b:SetRange(LOCATION_HAND)
	e1b:SetProperty(EFFECT_FLAG_DELAY)
	e1b:SetCountLimit(1,id) 
	e1b:SetCondition(s.spcon_draw)
	e1b:SetTarget(s.sptg)
	e1b:SetOperation(s.spop)
	c:RegisterEffect(e1b)

	-- ②：双方回合，得到对方场上1只水属性/水族怪兽的控制权。（不取对象）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_CONTROL)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+100)
	e2:SetHintTiming(0,TIMING_END_PHASE+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END)
	e2:SetCondition(s.ctcon)
	e2:SetTarget(s.cttg)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)

	-- ③：这张卡特殊召唤的场合才能发动。从双方墓地·除外状态随机把1张卡加入自己的手卡。（卡名1回合1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCountLimit(1,id+200)
	e3:SetTarget(s.th2tg)
	e3:SetOperation(s.th2op)
	c:RegisterEffect(e3)
end

-- ==================== ① 效果 ====================

-- 加入手卡判定（去掉 PreviousLocation 限制）
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return eg and eg:IsContains(c)
end

-- 抽卡判定
function s.spcon_draw(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

-- ==================== ② 效果 ====================

function s.ctfilter(c)
	return c:IsFaceup()
		and (c:IsAttribute(ATTRIBUTE_WATER) or c:IsRace(RACE_AQUA))
		and c:IsControlerCanBeChanged()
end

function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.ctfilter,tp,0,LOCATION_MZONE,1,nil)
end

function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.ctfilter,tp,0,LOCATION_MZONE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,0,0)
end

function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
	local g=Duel.SelectMatchingCard(tp,s.ctfilter,tp,0,LOCATION_MZONE,1,1,nil)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		if tc and tc:IsFaceup() and tc:IsControler(1-tp) then
			Duel.GetControl(tc,tp)
		end
	end
end

-- ==================== ③ 效果 ====================

function s.th2filter(c)
	return c:IsAbleToHand()
end

function s.th2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.th2filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_GRAVE+LOCATION_REMOVED)
end

function s.th2op(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.th2filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,nil)
	if g:GetCount()>0 then
		local tc=g:RandomSelect(tp,1):GetFirst()
		if tc then
			if tc:IsExtraDeckMonster() then
				-- 额外卡组怪兽：回到持有者的额外卡组
				Duel.SendtoExtraP(tc,nil,REASON_EFFECT)
			else
				Duel.SendtoHand(tc,tp,REASON_EFFECT)
			end
			Duel.ConfirmCards(1-tp,tc)
		end
	end
end