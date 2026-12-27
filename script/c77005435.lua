--蔷薇龙的含香
function c77005435.initial_effect(c)
	aux.AddCodeList(c,73580471)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,77005435) 
	e1:SetTarget(c77005435.target)
	e1:SetOperation(c77005435.activate)
	c:RegisterEffect(e1)
	--destroy replace
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE) 
	e2:SetCondition(function(e) 
	local tp=e:GetHandlerPlayer() 
	return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(73580471) end,tp,LOCATION_MZONE,0,1,nil) end) 
	e2:SetTarget(c77005435.reptg)
	e2:SetValue(c77005435.repval)
	e2:SetOperation(c77005435.repop)
	c:RegisterEffect(e2)
end
function c77005435.filter(c)
	return c:IsSetCard(0x1123) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function c77005435.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c77005435.filter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c77005435.activate(e,tp,eg,ep,ev,re,r,rp)  
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,c77005435.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst() 
	if tc then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc) 
		if Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(73580471) end,tp,LOCATION_MZONE,0,1,nil) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(77005435,0)) then 
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end 
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_ACTIVATE) 
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetCondition(function(e)  
		local tp=e:GetHandlerPlayer()
		return Duel.GetFlagEffect(tp,77005435)==0 end)
		e1:SetValue(c77005435.actlimit)
		e1:SetReset(RESET_PHASE+PHASE_END) 
		Duel.RegisterEffect(e1,tp)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_SPSUMMON_SUCCESS)  
		e1:SetCondition(c77005435.ckcon)
		e1:SetOperation(c77005435.ckop)
		e1:SetReset(RESET_PHASE+PHASE_END) 
		Duel.RegisterEffect(e1,tp)
	end 
end 
function c77005435.actlimit(e,re,tp)
	return re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsSummonLocation(LOCATION_EXTRA)
end
function c77005435.ckcon(e,tp,eg,ep,ev,re,r,rp)  
	return eg:IsExists(function(c,tp) return c:IsCode(73580471) and c:IsSummonPlayer(tp) end,1,nil,tp)  
end 
function c77005435.ckop(e,tp,eg,ep,ev,re,r,rp)  
	local c=e:GetHandler() 
	if c77005435.ckcon(e,tp,eg,ep,ev,re,r,rp) then 
		Duel.RegisterFlagEffect(tp,77005435,RESET_PHASE+PHASE_END,0,1) 
	end 
end 
function c77005435.repfilter(c,tp)
	return c:IsOnField() and c:IsControler(tp) and c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
function c77005435.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(c77005435.repfilter,1,nil,tp) end
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function c77005435.repval(e,c)
	return c77005435.repfilter(c,e:GetHandlerPlayer())
end
function c77005435.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end

