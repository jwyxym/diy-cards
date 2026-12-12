--初始之音唱响未来
function c38030192.initial_effect(c)
	--aux.AddCodeList(c,38030191)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--release
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38030192,0))
	e1:SetCategory(CATEGORY_RELEASE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,38030192)
	e1:SetCondition(c38030192.rlcon)
	e1:SetTarget(c38030192.rltg)
	e1:SetOperation(c38030192.rlop)
	c:RegisterEffect(e1)
	--to hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(38030192,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_RELEASE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,38030192+1)
	e2:SetCondition(c38030192.thcon)
	e2:SetTarget(c38030192.thtg)
	e2:SetOperation(c38030192.thop)
	c:RegisterEffect(e2)
end
function c38030192.chkfilter(c,tp)
	return c:IsRace(RACE_WINDBEAST) and c:IsType(TYPE_RITUAL) and c:IsFaceup() and c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_RITUAL)
end
function c38030192.rlcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c38030192.chkfilter,1,nil,tp)
end
function c38030192.rltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsReleasableByEffect,tp,0,LOCATION_HAND+LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
function c38030192.rlop(e,tp,eg,ep,ev,re,r,rp)
	local p=1-tp
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(p,Card.IsReleasableByEffect,p,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
	if #g>0 then
		Duel.HintSelection(g)
		Duel.Release(g,REASON_EFFECT)
	end
end
function c38030192.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:GetPreviousRaceOnField()&RACE_WINDBEAST~=0 or not c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsRace(RACE_WINDBEAST)
end
function c38030192.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c38030192.cfilter,1,nil,tp)-- and not eg:IsContains(e:GetHandler())
end
function c38030192.thfilter(c,chk)
	return c:IsSetCard(0x6616) and c:IsAbleToHand() and (chk==0 or aux.NecroValleyFilter()(c))-- and c:IsFaceupEx() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function c38030192.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030192.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,0) end
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function c38030192.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,c38030192.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,1):GetFirst()
	if not tc then return end
	--Duel.HintSelection(Group.FromCards(tc))
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tc)
	--if not tc:IsLocation(LOCATION_HAND) or not Duel.SelectYesNo(tp,aux.Stringid(38030192,2)) then return end
end
