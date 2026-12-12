--吸血鬼·月蚀王女
local s,id,o=GetID()
function s.initial_effect(c)
 
	aux.AddSynchroProcedure(c,s.tunfilter,aux.NonTuner(Card.IsSynchroType,TYPE_SYNCHRO),1)
	c:EnableReviveLimit()
	

	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.synlimit)
	c:RegisterEffect(e0)
	

	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.immutg)
	e1:SetValue(s.immufilter)
	c:RegisterEffect(e1)
	
 
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_ATKCHANGE) 
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.chgtg)
	e2:SetOperation(s.chgop)
	c:RegisterEffect(e2)
end


function s.tunfilter(c)
	return c:IsRace(RACE_ZOMBIE) and c:IsType(TYPE_TUNER)
end


function s.immutg(e,c)
	return c:IsFaceup() and c:IsSetCard(0x8e) and c:IsLevelAbove(6)
end


function s.immufilter(e,te)
	local handler=te:GetHandler()
	return handler and handler:IsCode(70645913) and handler:IsLocation(LOCATION_ONFIELD)
end


function s.chgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
	end
end


function s.chgop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	local fc=e:GetHandler()
	for tc in aux.Next(g) do

		local e1=Effect.CreateEffect(fc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(70645913)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	  
	end
end