--棠姊的香实
local s,id,o=GetID()
local SET_TANGZI=0xe94
function s.initial_effect(c)
	--①：检索
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--②：自己场上的「棠姊」卡被破坏的场合，把墓地的这张卡盖放作为代替
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetCountLimit(1,id+o)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(s.rptg)
	e2:SetValue(s.rpval)
	e2:SetOperation(s.rpop)
	c:RegisterEffect(e2)
end
--①
function s.thfilter(c)
	return c:IsAbleToHand() and ((c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACE_PLANT))
		or (c:IsAttribute(ATTRIBUTE_EARTH+ATTRIBUTE_FIRE) and c:IsRace(RACE_PYRO)))
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
		--这个回合，自己不是炎属性植物族怪兽，或者地·炎属性炎族怪兽不能特殊召唤
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetTargetRange(1,0)
		e1:SetTarget(s.splimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end
function s.splimit(e,c)
	if c==nil then return false end
	return not ((c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACE_PLANT))
		or (c:IsAttribute(ATTRIBUTE_EARTH+ATTRIBUTE_FIRE) and c:IsRace(RACE_PYRO)))
end
--②
function s.rpfilter(c,tp)
	return c:IsControler(tp) and c:IsSetCard(SET_TANGZI)
		and c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
function s.rpval(e,c)
	return s.rpfilter(c,e:GetHandlerPlayer())
end
function s.rptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return e:GetHandler():IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and eg:IsExists(s.rpfilter,1,nil,tp)
	end
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function s.rpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) then
		Duel.SSet(tp,c)
	end
	Duel.RaiseEvent(e:GetHandler(),EVENT_CUSTOM+41601145,e,REASON_EFFECT,tp,tp,0)
end
