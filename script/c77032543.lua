--天巧星-燕小乙
function c77032543.initial_effect(c)
	--synchro summon
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_FIRE),aux.NonTuner(Card.IsSetCard,0x79),1) 
	c:EnableReviveLimit()   
	--negate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(77032543,1))
	e1:SetCategory(CATEGORY_NEGATE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,77032543)
	e1:SetCondition(c77032543.discon)
	e1:SetCost(c77032543.discost)
	e1:SetTarget(c77032543.distg)
	e1:SetOperation(c77032543.disop)
	c:RegisterEffect(e1)  
	--coin 
	local e2=Effect.CreateEffect(c) 
	e2:SetCategory(CATEGORY_DAMAGE+CATEGORY_SPECIAL_SUMMON+CATEGORY_COIN) 
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O) 
	e2:SetCode(EVENT_TO_GRAVE) 
	e2:SetProperty(EFFECT_FLAG_DELAY) 
	e2:SetCondition(function(e) 
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) end)
	e2:SetTarget(c77032543.cntg) 
	e2:SetOperation(c77032543.cnop) 
	c:RegisterEffect(e2)
end
c77032543.toss_coin=true
function c77032543.discon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev) and re:IsActiveType(TYPE_MONSTER) 
end
function c77032543.ctfil(c) 
	return c:IsSetCard(0x7c) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost() and (c:IsFaceup() or c:IsLocation(LOCATION_HAND)) 
end 
function c77032543.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c77032543.ctfil,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil) or Duel.IsPlayerAffectedByEffect(tp,46241344) end  
	if Duel.IsExistingMatchingCard(c77032543.ctfil,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil) and (not Duel.IsPlayerAffectedByEffect(tp,46241344) or not Duel.SelectYesNo(tp,aux.Stringid(46241344,0))) then 
		local g=Duel.SelectMatchingCard(tp,c77032543.ctfil,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil) 
		Duel.SendtoGrave(g,REASON_COST) 
	end  
end
function c77032543.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
function c77032543.disop(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler() 
	if Duel.NegateActivation(ev) and c:IsRelateToEffect(e) then 
		Duel.BreakEffect()
		local e1=Effect.CreateEffect(c) 
		e1:SetType(EFFECT_TYPE_SINGLE) 
		e1:SetCode(EFFECT_UPDATE_ATTACK) 
		e1:SetRange(LOCATION_MZONE)  
		e1:SetValue(1000) 
		e1:SetReset(RESET_EVENT+RESETS_STANDARD) 
		c:RegisterEffect(e1) 
	end 
end
function c77032543.cntg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end 
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,1) 
end
function c77032543.cnop(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler() 
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COIN)
	local coin=Duel.AnnounceCoin(tp)
	local res=Duel.TossCoin(tp,1)
	if coin~=res then 
		if c:IsRelateToEffect(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then 
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		end  
	else 
		Duel.Damage(tp,1080,REASON_EFFECT)
	end 
end