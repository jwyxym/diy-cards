-- 蛇龙的枷护
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,11434258)
	-- ① 
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SSET+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START
		+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START+TIMING_BATTLE_STEP_END+TIMING_END_PHASE)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+100000)
	e2:SetCondition(s.con2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

-----------------------------------------------------------

function s.lock_filter(c)
	return c:IsCode(11434258) and c:IsSSetable()
end


function s.non_effect_monster(c)
	return c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_EFFECT)
end


function s.grave_todeck_filter(c)
	return s.non_effect_monster(c) and c:IsAbleToDeck()
end


function s.effect_monster_on_field(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsType(TYPE_EFFECT)
end


function s.no_effect_monster_on_field(tp)
	return not Duel.IsExistingMatchingCard(s.effect_monster_on_field,tp,LOCATION_MZONE,0,1,nil)
end


function s.opp_effect_chain(tp)
	return Duel.GetCurrentChain()>0
		and Duel.GetChainInfo(0,CHAININFO_TRIGGERING_CONTROLER)==1-tp
		and Duel.GetChainInfo(0,CHAININFO_TRIGGERING_EFFECT)~=nil
end


function s.can_remove_self(e,tp)
	return e:GetHandler():IsAbleToRemove()
end


function s.spfilter2(c,e,tp)
	return s.non_effect_monster(c)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP)
end


function s.add_destruction_immunity(c)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetValue(1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end

-----------------------------------------------------------

function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return s.opp_effect_chain(tp)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.lock_filter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local sg=Duel.SelectMatchingCard(tp,s.lock_filter,tp,LOCATION_DECK,0,1,1,nil)
	if #sg==0 then return end
	local tc=sg:GetFirst()
	Duel.SSet(tp,tc)

	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)


	local tg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.grave_todeck_filter),tp,LOCATION_GRAVE,0,nil)
	if #tg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		s.send_to_deck_bottom_in_order(tp,tg)
	end
end

function s.send_to_deck_bottom_in_order(tp,g)
	local sorted=Group.CreateGroup()
	while g:GetCount()>0 do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local sg=g:Select(tp,1,1,nil)
		if #sg==0 then break end
		local sc=sg:GetFirst()
		sorted:AddCard(sc)
		g:RemoveCard(sc)
	end
	if sorted:GetCount()>0 then
		Duel.HintSelection(sorted)
		Duel.SendtoDeck(sorted,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
end

-----------------------------------------------------------

function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return s.no_effect_monster_on_field(tp) and s.opp_effect_chain(tp)
end

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.can_remove_self(e,tp) end
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter2),
				tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),
		tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g==0 then return end

	local tc=g:GetFirst()
 
	if Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)>0 then

		s.add_destruction_immunity(tc)
	end
end