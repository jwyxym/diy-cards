-- 千秋一曲
local s,id=GetID()

function s.initial_effect(c)
	-- 连接召唤：怪兽6只
	aux.AddLinkProcedure(c,nil,6,6)
	c:EnableReviveLimit()

	-- ①：这张卡链接召唤的场合（不入连锁），直到下个回合结束阶段，自己不能把怪兽召唤·特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.lkcon)
	e1:SetOperation(s.lkop)
	c:RegisterEffect(e1)

	-- ②-1：自己魔法与陷阱区域发动的速攻魔法·通常陷阱·反击陷阱卡在发动后不送去墓地，在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.setcon)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)

	-- ②-2：这张卡的攻击力上升双方场上魔法·陷阱卡的数量×1000点。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(s.atkval)
	c:RegisterEffect(e3)

	-- ②-3：自己场上有盖放的卡的情况，这张卡不受对方的卡的效果影响。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(EFFECT_IMMUNE_EFFECT)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(s.imcon)
	e4:SetValue(s.imval)
	c:RegisterEffect(e4)

	-- ③：1回合1次，自己·对方的主要阶段才能发动。从自己的卡组·手卡·墓地把1张反击陷阱卡在自己场上盖放。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,0))
	e5:SetCategory(CATEGORY_SSET)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetRange(LOCATION_MZONE)
	e5:SetHintTiming(0,TIMING_MAIN_END+TIMINGS_CHECK_MONSTER)
	e5:SetCountLimit(1,id)
	e5:SetCondition(s.mscon)
	e5:SetTarget(s.settg)
	e5:SetOperation(s.setop2)
	c:RegisterEffect(e5)
end

-- ==================== ① ====================

function s.lkcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

function s.lkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END,2)
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	Duel.RegisterEffect(e2,tp)
end

-- ==================== ②-1 ====================

function s.filtertype(c)
	local t=c:GetType()
	if t&TYPE_SPELL==TYPE_SPELL then
		return t&TYPE_QUICKPLAY==TYPE_QUICKPLAY
	end
	if t&TYPE_TRAP==TYPE_TRAP then
		return t&TYPE_COUNTER==TYPE_COUNTER or t&TYPE_CONTINUOUS~=TYPE_CONTINUOUS
	end
	return false
end

function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return re and rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and rc and rc:IsControler(tp) and rc:IsLocation(LOCATION_SZONE)
		and s.filtertype(rc)
		and rc:IsRelateToEffect(re) and rc:IsCanTurnSet()
		and rc:IsStatus(STATUS_LEAVE_CONFIRMED)
end

function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if not rc:IsRelateToEffect(re) or not rc:IsCanTurnSet() then return end
	rc:CancelToGrave()
	Duel.ChangePosition(rc,POS_FACEDOWN)
	Duel.RaiseEvent(rc,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
end

-- ==================== ②-2 / ②-3 ====================

function s.atkval(e,c)
	local g=Duel.GetMatchingGroup(aux.TRUE,e:GetHandlerPlayer(),
		LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,nil)
	return g:GetCount()*1000
end

-- 自己场上有盖放的卡（魔陷区的里侧卡 + 怪兽区的里侧守备表示怪兽都算）
function s.imcon(e)
	return Duel.IsExistingMatchingCard(Card.IsFacedown,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end

function s.imval(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

-- ==================== ③ ====================

function s.mscon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end

function s.setfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsType(TYPE_COUNTER) and c:IsSSetable()
end

function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE)
end

function s.setop2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,
		LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SSet(tp,g)
	end
end

return s
