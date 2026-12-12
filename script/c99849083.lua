-- 吸血鬼真祖的裁决
local s,id,o=GetID()
function s.initial_effect(c)
	-- ① 
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_TOGRAVE+CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	-- ②
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+100000)
	e2:SetCondition(s.retcon)
	e2:SetCost(s.retcost)
	e2:SetTarget(s.rettg)
	e2:SetOperation(s.retop)
	c:RegisterEffect(e2)
end

-- ====================================



function s.vampire_filter(c)
	return c:IsSetCard(0x8e) and c:IsType(TYPE_MONSTER)
end



function s.emz_filter(c,tp)
	return c:IsFaceup()
		and c:IsControler(tp)
		and c:IsLocation(LOCATION_MZONE)
		and c:GetSequence()>=5
		and s.vampire_filter(c)
end



function s.has_emz_vampire(tp)
	return Duel.IsExistingMatchingCard(s.emz_filter,tp,LOCATION_MZONE,0,1,nil,tp)
end



function s.neg_filter(tp,rp,re,ev)
	return rp==1-tp
		and re:IsActiveType(TYPE_SPELL)
		and Duel.IsChainNegatable(ev)
end



function s.can_destroy_source(re)
	local rc=re:GetHandler()
	return rc and rc:IsRelateToEffect(re) and rc:IsDestructable()
end



function s.tg_filter(c)
	return s.vampire_filter(c) and c:IsAbleToGrave()
end



function s.has_tg_target(tp)
	return Duel.IsExistingMatchingCard(s.tg_filter,tp,LOCATION_DECK,0,1,nil)
end

-- ==================== ① ====================


-- ① 
function s.condition(e,tp,eg,ep,ev,re,r,rp)

	if not s.neg_filter(tp,rp,re,ev) then return false end

	return s.has_emz_vampire(tp)
end


-- ①
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if s.can_destroy_source(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
	if s.has_tg_target(tp) then
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
		Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,0)
	end
end


-- ①
function s.activate(e,tp,eg,ep,ev,re,r,rp)

	if Duel.NegateActivation(ev) then
		local rc=re:GetHandler()
		if rc and rc:IsRelateToEffect(re) then
			Duel.Destroy(rc,REASON_EFFECT)
		end
	end


	if not s.has_tg_target(tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end

	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.tg_filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()==0 then return end

	local tc=g:GetFirst()
	local lv=tc:GetLevel()
	if Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end


	if lv>0 then
		Duel.Recover(tp,lv*200,REASON_EFFECT)
	end
end

-- ==================== ② ====================


-- ② 
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()
end


-- ② 
function s.retcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.CheckLPCost(tp,1000)
	end
	Duel.PayLPCost(tp,1000)
end


-- ② 
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end


-- ② 
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_REMOVED) then
		Duel.SendtoDeck(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
end