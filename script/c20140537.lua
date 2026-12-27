--肃星的影灵衣
local s,id,o=GetID()
function s.initial_effect(c)
	--①：得到控制权，之后可以全部解放仪式召唤
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL+CATEGORY_RELEASE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	--②：墓地效果
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TODECK+CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCost(s.gycost)
	e2:SetTarget(s.gytg)
	e2:SetOperation(s.gyop)
	c:RegisterEffect(e2)
end
function s.tfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
function s.handfilter(c)
	return c:IsSetCard(0xb4) and (c:IsReleasable() or c:IsType(TYPE_SPELL+TYPE_TRAP))
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.tfilter(chkc) end
	if chk==0 then
		return Duel.IsExistingTarget(s.tfilter,tp,0,LOCATION_MZONE,1,nil)
			and Duel.GetMatchingGroupCount(s.handfilter,tp,LOCATION_HAND,0,nil)>0
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	end
	local max=math.min(Duel.GetMatchingGroupCount(s.tfilter,tp,0,LOCATION_MZONE,nil),
		Duel.GetMatchingGroupCount(s.handfilter,tp,LOCATION_HAND,0,nil),
		Duel.GetLocationCount(tp,LOCATION_MZONE))
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
	local g=Duel.SelectTarget(tp,s.tfilter,tp,0,LOCATION_MZONE,1,max,nil)
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,g:GetCount(),0,0)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tg=Duel.GetTargetsRelateToChain()
	if tg:GetCount()==0 then return end
	local ct=tg:GetCount()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<ct then return end
	local hg=Duel.GetMatchingGroup(s.handfilter,tp,LOCATION_HAND,0,nil)
	if hg:GetCount()<ct then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local sg=Duel.SelectMatchingCard(tp,s.handfilter,tp,LOCATION_HAND,0,ct,ct,nil)
	if sg:GetCount()<ct then return end
	local mg=sg:Filter(Card.IsType,nil,TYPE_MONSTER)
	local xg=sg-mg
	local moved=0
	if mg:GetCount()>0 then
		moved=moved+Duel.Release(mg,REASON_EFFECT)
	end
	if xg:GetCount()>0 then
		moved=moved+Duel.SendtoGrave(xg,REASON_EFFECT+REASON_RELEASE)
	end
	if moved<ct then return end
	Duel.GetControl(tg,tp,0,0)
	s.ritual_optional(e,tp,eg,ep,ev,re,r,rp)
end
function s.ritfilter(c,e,tp,mg)
	if not c:IsSetCard(0xb4) or not c:IsType(TYPE_RITUAL) then return false end
	if not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) then return false end
	if c.mat_filter and mg:FilterCount(c.mat_filter,c,tp)~=mg:GetCount() then return false end
	return true
end
function s.ritual_optional(e,tp,eg,ep,ev,re,r,rp)
	local mg=Duel.GetFieldGroup(tp,LOCATION_MZONE,0):Filter(Card.IsType,nil,TYPE_MONSTER)
	if mg:GetCount()==0 then return end
	if mg:FilterCount(Card.IsReleasable,nil,REASON_EFFECT)~=mg:GetCount() then return end
	if not Duel.IsExistingMatchingCard(s.ritfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp,mg) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tg=Duel.SelectMatchingCard(tp,s.ritfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp,mg)
	local tc=tg:GetFirst()
	if not tc then return end
	tc:SetMaterial(mg)
	Duel.ReleaseRitualMaterial(mg)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
	tc:CompleteProcedure()
end
function s.addmonsterfilter(c)
	return c:IsSetCard(0xb4) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
		and (c:IsLocation(LOCATION_DECK) or (c:IsLocation(LOCATION_GRAVE) and c:IsFaceup()))
end
function s.banfilter(c,hc)
	return c~=hc and c:IsSetCard(0xb4)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.optA(e,tp)
	return e:GetHandler():IsAbleToRemove()
		and Duel.IsExistingMatchingCard(s.addmonsterfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
end
function s.optB(e,tp)
	return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.banfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,nil,e:GetHandler())
end
function s.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local a=s.optA(e,tp)
	local b=s.optB(e,tp)
	if chk==0 then return a or b end
	if not a and not b then return false end
	local op
	if a and b then
		op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
	elseif a then op=0 else op=1 end
	e:SetLabel(op)
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.optA(e,tp) or s.optB(e,tp) end
	if e:GetLabel()==0 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	else
		Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	end
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		local c=e:GetHandler()
		if not c:IsAbleToRemove() or Duel.Remove(c,POS_FACEUP,REASON_EFFECT)==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.addmonsterfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		if g:GetCount()==0 then return end
		if g:GetFirst():IsLocation(LOCATION_GRAVE) then Duel.HintSelection(g) end
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
		Duel.ShuffleHand(tp)
	else
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,s.banfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,2,nil,e:GetHandler())
		if g:GetCount()<2 then return end
		Duel.HintSelection(g)
		if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
			Duel.SSet(tp,e:GetHandler())
		end
	end
end
