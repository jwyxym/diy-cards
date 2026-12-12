--风雪月神 双色之煌歌
function c38030179.initial_effect(c)
	--
	c:EnableReviveLimit()
	aux.AddCodeList(c,38030191)
	--set
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38030179,0))
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,38030179)
	e1:SetTarget(c38030179.settg)
	e1:SetOperation(c38030179.setop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c38030179.setcon)
	c:RegisterEffect(e2)
	--to hand
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(38030179,1))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,38030179+1)
	e3:SetCondition(c38030179.thcon)
	e3:SetTarget(c38030179.thtg)
	e3:SetOperation(c38030179.thop)
	c:RegisterEffect(e3)
end
function c38030179.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) and not e:GetHandler():IsReason(REASON_RELEASE)
end
function c38030179.setfilter(c)
	return c:IsSetCard(0x6616) and c:IsSSetable()
end
function c38030179.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030179.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function c38030179.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local sc=Duel.SelectMatchingCard(tp,c38030179.setfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if sc then Duel.SSet(tp,sc) end
end
function c38030179.chkfilter(c,tp)
	return c:IsRace(RACE_WINDBEAST) and c:IsType(TYPE_RITUAL) and c:IsFaceup() and c:IsSummonPlayer(tp)
end
function c38030179.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c38030179.chkfilter,1,nil,tp)
end
function c38030179.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
function c38030179.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	end
end
