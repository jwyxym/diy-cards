local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.con)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.gytg)
	e3:SetOperation(s.gyop)
	c:RegisterEffect(e3)
end

function s.monfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x2bee) and (c:GetOriginalType()&TYPE_MONSTER)~=0
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.monfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	if not Duel.IsExistingMatchingCard(s.monfilter,tp,LOCATION_ONFIELD,0,1,nil) then return false end
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return re:GetHandler():IsControler(1-tp) and loc&LOCATION_ONFIELD~=0
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,0,1-tp,LOCATION_HAND)
end
function s.cntfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x2bee)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local n=Duel.GetMatchingGroupCount(s.cntfilter,tp,LOCATION_ONFIELD,0,nil)
	if n<=0 then return end
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local sg=g:Select(tp,1,math.min(n,g:GetCount()),nil)
	if sg:GetCount()<=0 then return end
	Duel.HintSelection(sg)
	Duel.SendtoHand(sg,nil,REASON_EFFECT)
	local cnt=0
	local tc=sg:GetFirst()
	while tc do
		if tc:IsLocation(LOCATION_HAND) and tc:GetControler()==1-tp then
			cnt=cnt+1
		end
		tc=sg:GetNext()
	end
	if cnt<=0 then return end
	local hg=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
	if hg:GetCount()<=0 then return end
	local d=math.min(cnt,hg:GetCount())
	Duel.BreakEffect()
	local rg=hg:RandomSelect(1-tp,d)
	if rg:GetCount()>0 then
		Duel.Destroy(rg,REASON_EFFECT)
	end
end

function s.gyfilter(c,e)
	return c:IsSetCard(0x2bee) and not c:IsCode(id)
		and (c:IsAbleToHand() or c:IsAbleToDeck())
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.gyfilter(chkc,e) end
	if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE,0,1,nil,e) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE,0,1,1,nil,e)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local fg=(Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)+c):Filter(Card.IsRelateToEffect,nil,e)
	if fg:GetCount()~=2 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local sg=fg:FilterSelect(tp,Card.IsAbleToHand,1,1,nil)
	if sg:GetCount()==0 then return end
	local hc=sg:GetFirst()
	local dc=(fg-sg):GetFirst()
	if not dc then return end
	if Duel.SendtoHand(hc,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,hc)
		Duel.BreakEffect()
		Duel.SendtoDeck(dc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
end
