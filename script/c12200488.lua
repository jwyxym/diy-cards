--死荫邪魔 暴食豺狼
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddFusionProcFun2(c,s.filter2,s.filter1,true)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_SUMMON)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.condition2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
	local e2x=Effect.CreateEffect(c)
	e2x:SetDescription(aux.Stringid(id,1))
	e2x:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)
	e2x:SetType(EFFECT_TYPE_QUICK_O)
	e2x:SetCode(EVENT_SPSUMMON)
	e2x:SetRange(LOCATION_MZONE)
	e2x:SetCondition(s.condition2x)
	e2x:SetCost(s.cost2)
	e2x:SetTarget(s.target2)
	e2x:SetOperation(s.operation2)
	c:RegisterEffect(e2x)
end
function s.filter1(c,e,tp)
	return ((c:IsFusionSetCard(0xa03) and c:IsFusionType(TYPE_MONSTER)) or (c:IsFusionType((TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK))))
end
function s.filter2(c,e,tp)
	return c:IsFusionSetCard(0xa03) and c:IsFusionType(TYPE_MONSTER)
end
function s.filter3(c,e,tp)
	return c:IsSetCard(0xa03) and c:IsAbleToHand()
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter3,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g4=Duel.SelectMatchingCard(tp,s.filter3,tp,LOCATION_REMOVED,0,1,2,nil,e,tp)
	local r5=0
	if #g4>0 then
		r5=Duel.SendtoHand(g4,nil,REASON_EFFECT)
	end
end
function s.condition2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCurrentChain()==0 and eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	Duel.Release(e:GetHandler(),REASON_COST)
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,#eg,0,0)
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.NegateSummon(eg)
	local r6=0
	if #eg>0 then
		r6=Duel.Destroy(eg,REASON_EFFECT)
	end
end
function s.condition2x(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCurrentChain()==0 and eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end
s.material_type=TYPE_SYNCHRO
