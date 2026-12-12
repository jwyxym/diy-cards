local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o*100)
	e2:SetCondition(s.atkcon)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	if not (a and d and a:IsFaceup() and d:IsFaceup()) then return false end
	local mymon,oppmon
	if a:IsControler(tp) and a:IsRace(RACE_DRAGON) and (a:IsType(TYPE_SYNCHRO) or a:IsType(TYPE_XYZ)) then
		mymon,oppmon=a,d
	elseif d:IsControler(tp) and d:IsRace(RACE_DRAGON) and (d:IsType(TYPE_SYNCHRO) or d:IsType(TYPE_XYZ)) then
		mymon,oppmon=d,a
	else
		return false
	end
	if not oppmon:IsControler(1-tp) then return false end
	if not oppmon:IsSummonType(SUMMON_TYPE_SPECIAL) then return false end
	return true
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	if chk==0 then return true end
	local mymon,oppmon
	if a:IsControler(tp) then mymon,oppmon=a,d else mymon,oppmon=d,a end
	e:SetLabelObject(mymon)
	Duel.SetTargetCard(oppmon)
	local op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_ATKCHANGE)
	else
		e:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,oppmon,1,0,0)
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,oppmon:GetTextAttack())
	end
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local mymon=e:GetLabelObject()
	local oppmon=Duel.GetFirstTarget()
	if not mymon or not oppmon or not mymon:IsRelateToBattle() or not oppmon:IsRelateToBattle() then return end
	if e:GetLabel()==0 then
		if mymon:IsFaceup() and oppmon:IsFaceup() then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(oppmon:GetAttack())
			e1:SetReset(RESET_PHASE+PHASE_DAMAGE_CAL)
			mymon:RegisterEffect(e1)
		end
	else
		local atk=oppmon:GetTextAttack()
		if atk<0 then atk=0 end
		if Duel.Destroy(oppmon,REASON_EFFECT)>0 and atk>0 then
			Duel.Damage(1-tp,atk,REASON_EFFECT)
		end
	end
end

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local at=Duel.GetAttacker()
	return at and at:IsControler(1-tp) and (at:IsType(TYPE_SYNCHRO) or at:IsType(TYPE_XYZ))
end

function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateAttack()
end