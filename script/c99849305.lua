
-- 厌食的食尸鬼
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,95265975)
 
	aux.AddLinkProcedure(c,
		aux.FilterBoolFunction(Card.IsRace,RACE_ZOMBIE),2,2)
	c:EnableReviveLimit()


	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e0:SetValue(1)
	c:RegisterEffect(e0)


	local e0b=Effect.CreateEffect(c)
	e0b:SetType(EFFECT_TYPE_SINGLE)
	e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0b:SetCode(EFFECT_UNRELEASABLE_SUM)
	e0b:SetValue(1)
	c:RegisterEffect(e0b)


	local e0c=Effect.CreateEffect(c)
	e0c:SetType(EFFECT_TYPE_SINGLE)
	e0c:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0c:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	e0c:SetValue(1)
	c:RegisterEffect(e0c)

	-- ① 
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_SELF_DESTROY)
	e2:SetCondition(s.descon2)
	c:RegisterEffect(e2)

	-- ③ 
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,id+100000)
	e3:SetCondition(s.con3)
	e3:SetTarget(s.tg3)
	e3:SetOperation(s.op3)
	c:RegisterEffect(e3)
end

-- ======================================


function s.greedy_filter(c)
	return c:IsCode(95265975)
end

function s.has_greedy(tp)
	return Duel.IsExistingMatchingCard(
		s.greedy_filter,tp,
		LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
end

-- ======================================


function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return s.has_greedy(tp)
end

function s.rmfilter(c)
	return c:IsAbleToRemove()
end

function s.has_rm_target(tp)
	return Duel.IsExistingTarget(
		s.rmfilter,tp,
		LOCATION_GRAVE,LOCATION_GRAVE,1,nil)
end

function s.can_reduce_atk(c)
	return c:IsFaceup() and c:GetAttack()>=1000
end

function s.can_activate_effect1(e,tp)
	local c=e:GetHandler()
	return s.can_reduce_atk(c)
		and s.has_rm_target(tp)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_GRAVE)
			and s.rmfilter(chkc)
	end
	if chk==0 then
		return s.can_activate_effect1(e,tp)
	end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectTarget(
		tp,s.rmfilter,tp,
		LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)

	Duel.SetOperationInfo(
		0,CATEGORY_REMOVE,g,1,0,0)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()

	if not tc or not tc:IsRelateToEffect(e) then
		return
	end

	if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)==0 then
		return
	end

	if c:IsRelateToEffect(e) and c:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end

-- ======================================


function s.descon2(e)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetAttack()==0
end

-- ======================================


function s.con3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY)
		and c:IsLocation(LOCATION_GRAVE)
end

function s.spfilter3(c,e,tp)
	return c:IsCode(95265975)
		and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(
			e,0,tp,false,false)
end

function s.has_sp_target3(tp,e)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(
			s.spfilter3,tp,
			LOCATION_GRAVE,0,1,nil,e,tp)
end

function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.has_sp_target3(tp,e)
	end

	Duel.SetOperationInfo(
		0,CATEGORY_SPECIAL_SUMMON,
		nil,1,tp,LOCATION_GRAVE)
end

function s.op3(e,tp,eg,ep,ev,re,r,rp)
	if not s.has_sp_target3(tp,e) then
		return
	end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(
		tp,s.spfilter3,tp,
		LOCATION_GRAVE,0,1,1,nil,e,tp)

	if #g>0 then
		Duel.SpecialSummon(
			g,0,tp,tp,false,false,POS_FACEUP)
	end
end
