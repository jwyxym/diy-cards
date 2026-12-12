--死荫邪魔的蠢动
local s,id,o=GetID()
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetTargetRange(LOCATION_HAND,0)
	e1:SetCode(EFFECT_QP_ACT_IN_NTPHAND)
	e1:SetRange(LOCATION_SZONE)
	e1:SetTarget(s.fieldtg2)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+o*1)
	e2:SetCondition(s.condition2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
		local e3=Effect.CreateEffect(c)
		e3:SetDescription(aux.Stringid(id,1))
		e3:SetCategory(CATEGORY_ATKCHANGE)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e3:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
		e3:SetRange(LOCATION_GRAVE)
		e3:SetCountLimit(1,id+o+o)
		e3:SetCondition(s.cl_bpcon)
		e3:SetCost(s.cl_bpcost)
		e3:SetOperation(s.cl_bpop)
		c:RegisterEffect(e3)
end
function s.filter1(c,e,tp)
	return c:IsSetCard(0xa03)
end
function s.fieldtg2(e,c)
	return s.filter1(c,e,e:GetHandlerPlayer())
end
function s.filter3(c,e,tp)
	return c:IsType(TYPE_MONSTER)
end
function s.condition2(e,tp,eg,ep,ev,re,r,rp)
	return (eg:Filter(s.filter3,nil,e,tp) and #eg:Filter(s.filter3,nil,e,tp)>0)
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.filter5(c,e,tp)
	return c:IsSetCard(0xa03) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
function s.filter8(c,e,tp)
	return c:IsSetCard(0xa03) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp)
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ops,opv={},{}
	ops[#ops+1]=aux.Stringid(id,1) opv[#opv+1]=1
	ops[#ops+1]=aux.Stringid(id,2) opv[#opv+1]=2
	if #ops>0 then
		local sel=opv[Duel.SelectOption(tp,table.unpack(ops))+1]
		if sel==1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local g4=Duel.SelectMatchingCard(tp,s.filter5,tp,(LOCATION_HAND|LOCATION_DECK),0,1,1,nil,e,tp)
			local r6=0
			if #g4>0 then
				r6=Duel.SendtoGrave(g4,REASON_EFFECT)
			end
		elseif sel==2 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local g7=Duel.SelectMatchingCard(tp,s.filter8,tp,(LOCATION_HAND|LOCATION_DECK),0,1,1,nil,e,tp)
			local r9=0
			if #g7>0 then
				r9=Duel.SpecialSummon(g7,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
function s.cl_bpcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp
end
function s.cl_bpcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsAbleToRemove() and aux.NecroValleyFilter(aux.TRUE)(c)
	end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.cl_atkfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER)
end
function s.cl_bpop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.cl_atkfilter,tp,LOCATION_MZONE,0,nil)
	local c=e:GetHandler()
	for tc in aux.Next(g) do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
