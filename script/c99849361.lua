-- 蛇葬的觉醒
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,99849351,9053187)

	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START
		+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.activate1)
	c:RegisterEffect(e1)

	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+100000)
	e2:SetCondition(s.con2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.activate2)
	c:RegisterEffect(e2)
end

-- ======================================

function s.spfilter(c,e,tp)
	return c:IsCode(9053187) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end

function s.has_sp_target(tp,e)
	return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
end

function s.matfilter(c)
	return c:IsType(TYPE_TRAP) and (c:IsCode(99849351) or aux.IsCodeListed(c, 99849351))
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,0,1,nil,TYPE_EFFECT)
end

function s.setfilter(c)
	return c:IsCode(99849351) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end

function s.has_ov(e)
	return e:GetHandler():GetOverlayCount()>0
end

function s.atkval(e,c)
	local tp=c:GetControler()
	return Duel.GetMatchingGroupCount(Card.IsType,tp,LOCATION_GRAVE,0,nil,TYPE_TRAP) * 1000
end


function s.repfilter(c,tp)
	return c:IsControler(tp) and c:IsOnField() and c:IsLocation(LOCATION_SZONE)
		and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end

function s.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return eg:IsExists(s.repfilter,1,nil,tp) and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
	end
	return Duel.SelectEffectYesNo(tp,c,96)
end

function s.desrepval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end

function s.desrepop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_EFFECT)
	Duel.Hint(HINT_CARD,0,id)
end

-- ==================== ① ===================

function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.has_sp_target(tp,e) and Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_DECK,0,3,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.activate1(e,tp,eg,ep,ev,re,r,rp)
	if not s.has_sp_target(tp,e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local sc=g:GetFirst()
	if not sc then return end

	sc:SetMaterial(nil)
	if Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)==0 then return end
	sc:CompleteProcedure()


	if Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_DECK,0,3,nil) then
		if Duel.SelectYesNo(tp, aux.Stringid(id, 2)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
			local mg=Duel.SelectMatchingCard(tp,s.matfilter,tp,LOCATION_DECK,0,3,3,nil)
			if mg:GetCount()==3 then
				Duel.Overlay(sc,mg)
			end
		end
	end

	local e_atk=Effect.CreateEffect(e:GetHandler())
	e_atk:SetType(EFFECT_TYPE_SINGLE)
	e_atk:SetCode(EFFECT_UPDATE_ATTACK)
	e_atk:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e_atk:SetRange(LOCATION_MZONE)
	e_atk:SetCondition(s.has_ov)
	e_atk:SetValue(s.atkval)
	e_atk:SetReset(RESET_EVENT+RESETS_STANDARD)
	sc:RegisterEffect(e_atk)

  
	local e_des=Effect.CreateEffect(e:GetHandler())
	e_des:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e_des:SetCode(EFFECT_DESTROY_REPLACE)
	e_des:SetRange(LOCATION_MZONE)
	e_des:SetCondition(s.has_ov)
	e_des:SetTarget(s.desreptg)
	e_des:SetValue(s.desrepval)
	e_des:SetOperation(s.desrepop)
	e_des:SetReset(RESET_EVENT+RESETS_STANDARD)
	sc:RegisterEffect(e_des)
end

-- ==================== ② ====================

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end

function s.activate2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		Duel.SSet(tp,tc)
		
		if not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,0,1,nil,TYPE_EFFECT) then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
			e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			
			local e2=e1:Clone()
			e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
			tc:RegisterEffect(e2)
		end
	end
end