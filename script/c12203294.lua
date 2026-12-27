--无底沼的涌潮
local s,id,o=GetID()
function s.initial_effect(c)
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
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.condition2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
end
function s.filter1(c,e,tp)
	return c:IsSetCard(0xa06) and c:IsType((TYPE_SPELL|TYPE_TRAP)) and c:IsType((TYPE_CONTINUOUS|TYPE_FIELD)) and not c:IsForbidden()
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_DECK,0,1,nil,e,tp) end
end
function s.filter2(c,e,tp)
	return c:IsType(TYPE_FIELD)
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local vA=Duel.SelectMatchingCard(tp,s.filter1,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	s.v_A=vA vA:KeepAlive()
	local ops,opv={},{}
	ops[#ops+1]=aux.Stringid(id,2) opv[#opv+1]=1
	ops[#ops+1]=aux.Stringid(id,3) opv[#opv+1]=2
	if #ops>0 then
		local sel=opv[Duel.SelectOption(tp,table.unpack(ops))+1]
		if sel==1 then
			if s.v_A:IsExists(s.filter2,1,nil,e,tp) then
				local r3=0
				for pc in aux.Next(vA) do
					if Duel.MoveToField(pc,tp,tp,LOCATION_FZONE,POS_FACEUP,true) then r3=r3+1 end
				end
			else
				local r4=0
				for pc in aux.Next(vA) do
					if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.MoveToField(pc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then r4=r4+1 end
				end
			end
		elseif sel==2 then
			local r5=0
			if #vA>0 then
				r5=Duel.SSet(tp,vA)
			end
		end
	end
end
function s.condition2(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and aux.dscon(e,tp,eg,ep,ev,re,r,rp)
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.filter7(c,e,tp)
	return c:IsFaceup()
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g6=Duel.GetMatchingGroup(s.filter7,tp,0,LOCATION_MZONE,nil,e,tp)
	for rc in aux.Next(g6) do
		if rc:IsFaceup() then
			local re8=Effect.CreateEffect(c)
			re8:SetType(EFFECT_TYPE_SINGLE)
			re8:SetCode(EFFECT_UPDATE_ATTACK)
			re8:SetValue(-2000)
			re8:SetReset(RESET_EVENT+RESETS_STANDARD)
			rc:RegisterEffect(re8)
		end
	end
end
