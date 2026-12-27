local s,id,o=GetID()
s.has_text_type=TYPE_SPIRIT
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetCategory(CATEGORY_SSET+CATEGORY_TOHAND+CATEGORY_DESTROY+CATEGORY_SUMMON)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetTarget(s.acttg)
	e0:SetOperation(s.actop)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCost(aux.bfgcost)
	e1:SetCondition(s.gycon)
	e1:SetTarget(s.gytg)
	e1:SetOperation(s.gyop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)
end
function s.setfilter(c)
	return c:IsSetCard(0x2b0f) and c:IsType(TYPE_SPELL+TYPE_TRAP) and not c:IsCode(id) and c:IsSSetable()
end
function s.spfilter(c)
	return c:IsType(TYPE_SPIRIT)
end
function s.has_card_opp(tp)
	return Duel.GetFieldGroupCount(1-tp,LOCATION_MZONE,0)>0 or Duel.GetFieldGroupCount(1-tp,LOCATION_SZONE,0)>0
end
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local zones=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if c:IsLocation(LOCATION_HAND) then zones=zones-1 end
	local b1=Duel.GetFlagEffect(tp,id)==0 and zones>0
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	local b2=Duel.GetFlagEffect(tp,id+o)==0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil)
		and s.has_card_opp(tp)
	if chk==0 then return b1 or b2 end
	if not b1 and not b2 then
		e:SetLabel(-1)
		return
	end
	local op
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))
	elseif b1 then op=0
	else op=1 end
	e:SetLabel(op)
	if op==0 then
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
		Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_ONFIELD)
	else
		Duel.RegisterFlagEffect(tp,id+o,RESET_PHASE+PHASE_END,0,1)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,0)
	end
end
function s.actop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==-1 then return end
	if e:GetLabel()==0 then
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		if g:GetCount()==0 then return end
		if g:GetFirst():IsLocation(LOCATION_GRAVE) then Duel.HintSelection(g) end
		Duel.SSet(tp,g)
		if Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,nil) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
			local rg=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,1,nil)
			if rg:GetCount()>0 then
				Duel.HintSelection(rg)
				Duel.SendtoHand(rg,nil,REASON_EFFECT)
			end
		end
	else
		if not Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil) then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil)
		if sg:GetCount()==0 then return end
		Duel.ConfirmCards(1-tp,sg)
		Duel.ShuffleHand(tp)
		local op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
		local loc=LOCATION_MZONE
		if op~=0 then loc=LOCATION_SZONE end
		local dg=Duel.GetMatchingGroup(aux.TRUE,tp,0,loc,nil)
		if dg:GetCount()>0 then
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end
end
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsControler(tp) and chkc:IsAbleToHand() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.illfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_ILLUSION) and c:IsSummonable(true,nil)
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0
		and Duel.GetMatchingGroupCount(s.illfilter,tp,LOCATION_HAND,0,nil)>0
		and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
		local tg=Duel.SelectMatchingCard(tp,s.illfilter,tp,LOCATION_HAND,0,1,1,nil):GetFirst()
		if tg then Duel.Summon(tp,tg,true,nil) end
	end
end
