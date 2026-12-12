-- 真言·飞刃流火合击
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,77097283,77097285)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	c:RegisterEffect(e1)
end
function s.efffilter(c)
	return c:IsOriginalCodeRule(77097283,77097285) and c:IsFaceup()
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local b1=Duel.IsExistingMatchingCard(s.efffilter,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_ONFIELD,1,nil) and Duel.GetFlagEffect(tp,id)<1
	local b2=Duel.IsExistingMatchingCard(s.efffilter,tp,LOCATION_MZONE,0,1,nil) and Duel.GetFlagEffect(tp,id+1)<1
	if chkc then return b1 or b2 end
	if chk==0 then return b1 or b2 end
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,0),0},
		{b2,aux.Stringid(id,1),1})
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_DESTROY)
		local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	end
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	local c=e:GetHandler()
	if op==0 then
		local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
		Duel.Destroy(g,REASON_EFFECT)
	else
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		e1:SetTarget(s.tg)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetValue(aux.indoval)
		Duel.RegisterEffect(e1,tp)
		--cannot remove
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CANNOT_REMOVE)
		e2:SetTargetRange(LOCATION_MZONE,0)
		e2:SetTarget(s.efilter)
		Duel.RegisterEffect(e2,tp)
	end
end
function s.tg(e,c)
	return c:IsOriginalCodeRule(77097283,77097285) and c:IsFaceup()
end
function s.efilter(e,c,rp,r,re)
	local tp=e:GetHandlerPlayer()
	return c:IsControler(tp) and c:IsOriginalCodeRule(77097283,77097285) and c:IsFaceup()
end
