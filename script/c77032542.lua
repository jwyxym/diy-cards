--连环马大岚阵
function c77032542.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c) 
	e1:SetType(EFFECT_TYPE_ACTIVATE) 
	e1:SetCode(EVENT_FREE_CHAIN) 
	c:RegisterEffect(e1) 
	--SpecialSummon
	local e2=Effect.CreateEffect(c) 
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON) 
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O) 
	e2:SetCode(EVENT_PHASE+PHASE_BATTLE_START)   
	e2:SetRange(LOCATION_SZONE) 
	e2:SetCountLimit(1,77032542) 
	e2:SetCondition(c77032542.spcon)
	e2:SetTarget(c77032542.sptg)  
	e2:SetOperation(c77032542.spop) 
	c:RegisterEffect(e2) 
	--SpecialSummon
	local e3=Effect.CreateEffect(c) 
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON) 
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O) 
	e3:SetCode(EVENT_TO_GRAVE)
    e3:SetCountLimit(1,77032544) 
	e3:SetCondition(c77032542.xspcon)
	e3:SetTarget(c77032542.xsptg)  
	e3:SetOperation(c77032542.xspop) 
	c:RegisterEffect(e3)
end
function c77032542.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp and Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(77032541) end,tp,LOCATION_MZONE,0,1,nil)   
end 
function c77032542.spfil(c,e,tp) 
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsCode(77032541) 
end 
function c77032542.sptg(e,tp,eg,ep,ev,re,r,rp,chk) 
	local g1=Duel.GetMatchingGroup(c77032542.spfil,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)   
	local g2=Duel.GetMatchingGroup(c77032542.spfil,tp,LOCATION_EXTRA,0,nil,e,tp)  
	local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE) 
	local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_SYNCHRO)
	if chk==0 then return (g1:GetCount()>0 and ft1>0) or (g2:GetCount()>0 and ft2>0) end 
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED+LOCATION_EXTRA)
end 
function c77032542.spgck(g,tp) 
	return g:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)<=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_SYNCHRO)  
end 
function c77032542.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler() 
	local g1=Duel.GetMatchingGroup(c77032542.spfil,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)   
	local g2=Duel.GetMatchingGroup(c77032542.spfil,tp,LOCATION_EXTRA,0,nil,e,tp)  
	local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE) 
	local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_SYNCHRO) 
	if (g1:GetCount()>0 and ft1>0) or (g2:GetCount()>0 and ft2>0) then 
		local ft=ft1+ft2  
		local g=Group.CreateGroup() 
		g:Merge(g1) 
		g:Merge(g2) 
		local x=g1:GetCount()+g2:GetCount() 
		if x>ft then x=ft end 
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then x=1 end 
		local sg=g:Select(tp,x,x,nil)  
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)  
		local tc=sg:GetFirst() 
		while tc do 
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_BATTLE)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCountLimit(1)
		e1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
		Duel.SendtoDeck(e:GetHandler(),nil,2,REASON_EFFECT) end) 
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		tc:RegisterEffect(e1,true)
		tc=sg:GetNext() 
		end 
	end 
end 
function c77032542.xspcon(e,tp,eg,ep,ev,re,r,rp)   
	local c=e:GetHandler() 
	return c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP)	 
end 
function c77032542.xspfil(c,e,tp) 
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsRace(RACE_BEASTWARRIOR) and c:IsLevelBelow(5)  
end 
function c77032542.xsptg(e,tp,eg,ep,ev,re,r,rp,chk) 
	if chk==0 then return Duel.IsExistingMatchingCard(c77032542.xspfil,tp,LOCATION_HAND,0,1,nil,e,tp) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end 
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND) 
end 
function c77032542.xspop(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler() 
	local g=Duel.GetMatchingGroup(c77032542.xspfil,tp,LOCATION_HAND,0,nil,e,tp)
	if g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then 
		local sg=g:Select(tp,1,1,nil) 
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end 
end