-- 暗夜小魅魔
local s,id,o=GetID()
function s.initial_effect(c)

	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsRace,RACE_ZOMBIE),1)
	c:EnableReviveLimit()

	-- ① 
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.sccon)
	e1:SetCost(s.sccost)
	e1:SetTarget(s.sctg)
	e1:SetOperation(s.scop)
	c:RegisterEffect(e1)

	-- ② 
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e2:SetCode(EFFECT_CHANGE_CODE)
	e2:SetValue(6039967)
	c:RegisterEffect(e2)

	-- ③ 
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_NEGATE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e3:SetCountLimit(1,id+10000)
	e3:SetCondition(s.negcon)
	e3:SetCost(s.negcost)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
end

-- =====================================



function s.iscard_filter(c)
	return c:IsDiscardable()
end



function s.has_discard_target(tp)
	return Duel.IsExistingMatchingCard(s.iscard_filter,tp,LOCATION_HAND,0,1,nil)
end



function s.syncfilter(c,e)
	return c:IsSynchroSummonable(e)
end



function s.has_sync_target(tp,c)
	return Duel.IsExistingMatchingCard(s.syncfilter,tp,LOCATION_EXTRA,0,1,nil,c)
end



function s.rmfilter(c)
	return c:IsSetCard(0x8e)
		and c:IsType(TYPE_MONSTER)
		and c:IsAbleToRemoveAsCost()
end



function s.has_rm_target(tp)
	return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil)
end



function s.neg_filter(re)
	local rc=re:GetHandler()
	return rc and rc:IsType(TYPE_SPELL)
end

-- ==================== ① ====================


-- ① 
function s.sccon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return Duel.GetTurnPlayer()==1-tp
		and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2)
end


-- ①
function s.sccost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.has_discard_target(tp)
	end
	Duel.DiscardHand(tp,s.iscard_filter,1,1,REASON_COST+REASON_DISCARD)
end


-- ① 
function s.sctg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return s.has_sync_target(tp,c)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end


-- ① 
function s.scop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end

	if not s.has_sync_target(tp,c) then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.GetMatchingGroup(s.syncfilter,tp,LOCATION_EXTRA,0,nil,c)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 then
		Duel.SynchroSummon(tp,sg:GetFirst(),c)
	end
end

-- ==================== ③ ===================


-- ③ 
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp then return false end
	if not Duel.IsChainNegatable(ev) then return false end
	return s.neg_filter(re)
end


-- ③ 
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.has_rm_target(tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end


-- ③ 
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end


-- ③
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	Duel.NegateActivation(ev)
end