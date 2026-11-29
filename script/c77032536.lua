--银河眼光波投射
function c77032536.initial_effect(c)
	--act in hand
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND) 
	e0:SetCondition(c77032536.hdcon)
	c:RegisterEffect(e0)
	--Activate  
	local e1=Effect.CreateEffect(c) 
	e1:SetCategory(CATEGORY_CONTROL) 
	e1:SetType(EFFECT_TYPE_ACTIVATE) 
	e1:SetCode(EVENT_FREE_CHAIN) 
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER) 
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET) 
	e1:SetCountLimit(1,77032536) 
	e1:SetTarget(c77032536.actg) 
	e1:SetOperation(c77032536.acop) 
	c:RegisterEffect(e1) 
	--ov 
	local e2=Effect.CreateEffect(c) 
	e2:SetCategory(CATEGORY_DISABLE) 
	e2:SetType(EFFECT_TYPE_QUICK_O) 
	e2:SetCode(EVENT_FREE_CHAIN)   
	e2:SetRange(LOCATION_GRAVE) 
	e2:SetCountLimit(1,17032536+EFFECT_COUNT_CODE_DUEL) 
	e2:SetTarget(c77032536.ovtg) 
	e2:SetOperation(c77032536.ovop) 
	c:RegisterEffect(e2) 
end
function c77032536.hdcon(e)  
	local tp=e:GetHandlerPlayer()
	return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsSetCard(0x10e5) end,tp,LOCATION_MZONE,0,1,nil) 
end
function c77032536.xyzfil(c) 
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsSetCard(0x107b) and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)   
end  
function c77032536.actg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingTarget(c77032536.xyzfil,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsControlerCanBeChanged() end,tp,0,LOCATION_MZONE,1,nil) end 
	local g=Duel.SelectTarget(tp,c77032536.xyzfil,tp,LOCATION_MZONE,0,1,1,nil) 
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,1-tp,LOCATION_MZONE) 
end 
function c77032536.acop(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler() 
	local tc=Duel.GetFirstTarget() 
	local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsControlerCanBeChanged() end,tp,0,LOCATION_MZONE,nil)
	if tc:IsRelateToEffect(e) and tc:RemoveOverlayCard(tp,1,1,REASON_EFFECT)~=0 and g:GetCount()>0 then  
		local sc=g:Select(tp,1,1,nil):GetFirst()  
			Duel.NegateRelatedChain(sc,RESET_TURN_SET)
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e2)
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_EFFECT)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e3)
			local e4=Effect.CreateEffect(c)
			e4:SetType(EFFECT_TYPE_SINGLE)
			e4:SetCode(EFFECT_SET_ATTACK_FINAL)
			e4:SetValue(3000)
			e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e4)
			local e5=Effect.CreateEffect(c)
			e5:SetType(EFFECT_TYPE_SINGLE)
			e5:SetCode(EFFECT_CHANGE_CODE)
			e5:SetValue(18963306)
			e5:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e5) 
		Duel.GetControl(sc,tp,PHASE_END,1)	
	end 
end 
function c77032536.ovtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanOverlay() and Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsSetCard(0x107b) end,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) end,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end 
end 
function c77032536.ovop(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler() 
	local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) end,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if c:IsRelateToEffect(e) and g:GetCount()>0 then 
		local tc=g:Select(tp,1,1,nil):GetFirst() 
		Duel.Overlay(tc,c) 
		if tc:IsControler(1-tp) and aux.NegateEffectMonsterFilter(tc) then 
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
		end  
	end 
end 














