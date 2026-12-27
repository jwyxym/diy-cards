--无底沼
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,12203172)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCode(EFFECT_DISABLE)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTarget(s.fieldtg5)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCondition(s.condition3)
	e3:SetOperation(s.operation3)
	c:RegisterEffect(e3)
	local e3b=e3:Clone()
	e3b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3b)
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.filter2(c,e,tp)
	return c:IsSetCard(0xa06) and c:IsType((TYPE_SPELL|TYPE_TRAP)) and not (c:IsCode(12203172)) and c:IsSSetable()
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local g1=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter2),tp,(LOCATION_DECK|LOCATION_GRAVE),0,1,1,nil,e,tp)
		local r3=0
		if #g1>0 then
			r3=Duel.SSet(tp,g1)
		end
	end
end
function s.filter4(c,e,tp)
	return c:IsAttack(0)
end
function s.fieldtg5(e,c)
	return s.filter4(c,e,e:GetHandlerPlayer())
end
function s.filter6(c,e,tp)
	return c:IsAttackAbove(1000)
end
function s.condition3(e,tp,eg,ep,ev,re,r,rp)
	return (eg:Filter(s.filter6,nil,e,tp) and #eg:Filter(s.filter6,nil,e,tp)>0)
end
function s.filter8(c,e,tp)
	return c:IsAttackAbove(1000) and c:IsFaceup()
end
function s.operation3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		local eg7=eg:Filter(s.filter8,nil,e,tp)
		for rc in aux.Next(eg7) do
			if rc:IsFaceup() then
				local re9=Effect.CreateEffect(c)
				re9:SetType(EFFECT_TYPE_SINGLE)
				re9:SetCode(EFFECT_UPDATE_ATTACK)
				re9:SetValue(-1000)
				re9:SetReset(RESET_EVENT+RESETS_STANDARD)
				rc:RegisterEffect(re9)
			end
		end
	end
end
