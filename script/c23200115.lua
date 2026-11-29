local s,id,o=GetID()
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetOperation(s.activate)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetCondition(s.setcon)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_RELEASE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,1)
	e2:SetTarget(s.rellimit)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetType(EFFECT_TYPE_ACTIVATE)
	c:RegisterEffect(e4)
	if not s.global_check then
		s.global_check=true
		s.returned={}
		local ge=Effect.CreateEffect(c)
		ge:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge:SetCode(EVENT_TO_DECK)
		ge:SetOperation(s.regop)
		Duel.RegisterEffect(ge,0)
	end
end
function s.godfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1232)
end
function s.setcon(e)
	return Duel.IsExistingMatchingCard(s.godfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function s.rellimit(e,c,tp)
	return c:IsControler(e:GetHandlerPlayer()) and c:IsLocation(LOCATION_MZONE) and c:IsSetCard(0x232)
end
function s.aclimit(e,re,tp)
	return re:IsActiveType(TYPE_MONSTER) and not re:GetHandler():IsSetCard(0x232)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
function s.costfilter(c)
	return c:IsFaceup() and c:IsAbleToDeckOrExtraAsCost()
end

-- ⚠️ 此处为修改后的判定条件
function s.sumcheck(g)
	return (g:GetSum(Card.GetLevel) + g:GetSum(Card.GetRank) >= 13) 
		or (g:GetSum(Card.GetLink) > 6)
end

function s.namefilter(c,code)
	return c:IsOriginalCodeRule(code)
end
function s.spfilter(c,e,tp,g)
	local code=c:GetOriginalCodeRule()
	return c:IsSetCard(0x1232) and c:IsType(TYPE_MONSTER)
		and s.returned[code]~=Duel.GetTurnCount()
		and (not g or not g:IsExists(s.namefilter,1,nil,code))
		and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
		and (c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,g,c)>0
			or not c:IsLocation(LOCATION_EXTRA) and Duel.GetMZoneCount(tp,g)>0)
end
function s.costcheck(g,e,tp)
	return s.sumcheck(g) and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp,g)
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_MZONE,0,nil)
	if chk==0 then return g:CheckSubGroup(s.costcheck,1,#g,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:SelectSubGroup(tp,s.costcheck,false,1,#g,e,tp)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
	s.remember(Duel.GetOperatedGroup())
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then s.activate(e,tp,eg,ep,ev,re,r,rp) end
	if not e:GetHandler():IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
	if #g>0 then Duel.SpecialSummon(g,0,tp,tp,true,true,POS_FACEUP) end
end
function s.remember(g)
	for tc in aux.Next(g) do
		if tc:IsType(TYPE_MONSTER) and tc:IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
			s.returned[tc:GetOriginalCodeRule()]=Duel.GetTurnCount()
		end
	end
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	s.remember(eg)
end