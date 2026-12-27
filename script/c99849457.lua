
-- 蛇葬的报应
local s,id,o=GetID()
function s.initial_effect(c)

	aux.AddCodeList(c,99849351,17000165)

	-- ① 
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START
		+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.activate1)
	c:RegisterEffect(e1)

	-- ② 
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START
		+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+100000)
	e2:SetCondition(s.con2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.activate2)
	c:RegisterEffect(e2)
end

-- =========================================================
-- ① 
-- =========================================================

function s.spfilter(c,e,tp)
	return c:IsType(TYPE_SYNCHRO)
		and c:IsRace(RACE_REPTILE)
		and not c:IsType(TYPE_EFFECT)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
end

-- ①
function s.snake_filter(c)
	return c:IsCode(99849351)
end

-- ① 
function s.reptile_filter(c,tp)
	return c:IsCode(17000165)
		and c:IsType(TYPE_SPELL)
		and c:IsType(TYPE_FIELD)
		and c:GetActivateEffect()
		and c:GetActivateEffect():IsActivatable(tp,true,true)
end

-- ② 
function s.setfilter(c)
	return c:IsCode(99849351)
		and c:IsType(TYPE_TRAP)
		and c:IsSSetable()
end

-- =========================================================
-- ① 
-- =========================================================

function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_SYNCHRO)>0
			and Duel.IsExistingMatchingCard(
				s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	end

	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

-- =========================================================
-- ①
-- =========================================================

function s.activate1(e,tp,eg,ep,ev,re,r,rp)

	if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_SYNCHRO)<=0 then
		return
	end


	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)

	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,
		LOCATION_EXTRA,0,1,1,nil,e,tp)

	local sc=g:GetFirst()
	if not sc then return end


	if Duel.SpecialSummon(sc,SUMMON_TYPE_SYNCHRO,tp,tp,
		false,false,POS_FACEUP)>0 then

		sc:CompleteProcedure()

  
		local has_snake=Duel.IsExistingMatchingCard(
			s.snake_filter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)

		-- =================================================
 
		-- =================================================

		if has_snake then

			local b=Duel.IsExistingMatchingCard(
				s.reptile_filter,tp,
				LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp)

			if b and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then

				Duel.BreakEffect()

				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)

				local rg=Duel.SelectMatchingCard(tp,
					s.reptile_filter,tp,
					LOCATION_DECK+LOCATION_GRAVE,
					0,1,1,nil,tp)

				local tc=rg:GetFirst()

				if tc then

		   
					local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)

					if fc then
						Duel.SendtoGrave(fc,REASON_RULE)
						Duel.BreakEffect()
					end

			   
					if Duel.MoveToField(tc,tp,tp,
						LOCATION_FZONE,POS_FACEUP,true) then

						local te=tc:GetActivateEffect()

						if te then

						
							te:UseCountLimit(tp,1,true)

					   
							local tep=tc:GetControler()
							local cost=te:GetCost()

							if cost then
								cost(te,tep,eg,ep,ev,re,r,rp,1)
							end

					
							Duel.RaiseEvent(tc,4179255,te,
								0,tp,tp,Duel.GetCurrentChain())
						end
					end
				end
			end

		-- =================================================
 -- =================================================

		else

			if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then

				Duel.BreakEffect()

				local token=Duel.CreateToken(tp,17000166)

				Duel.SpecialSummon(token,0,tp,tp,
					false,false,POS_FACEUP)
			end
		end
	end
end

-- =========================================================


function s.con2(e,tp,eg,ep,ev,re,r,rp)


	return not Duel.IsExistingMatchingCard(
		Card.IsType,tp,LOCATION_MZONE,0,1,nil,TYPE_EFFECT)
end

-- =========================================================

-- =========================================================

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)

	local c=e:GetHandler()

	if chk==0 then
		return c:IsAbleToRemoveAsCost()
	end

	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

-- =========================================================

-- =========================================================

function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)

	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(
				s.setfilter,tp,LOCATION_DECK,0,1,nil)
	end

	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end

-- =========================================================

-- =========================================================

function s.activate2(e,tp,eg,ep,ev,re,r,rp)

	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then
		return
	end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)

	local g=Duel.SelectMatchingCard(tp,s.setfilter,
		tp,LOCATION_DECK,0,1,1,nil)

	local tc=g:GetFirst()

	if tc and Duel.SSet(tp,tc)>0 then


		if not Duel.IsExistingMatchingCard(
			Card.IsType,tp,LOCATION_MZONE,0,1,nil,TYPE_EFFECT) then

		   
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
			e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
