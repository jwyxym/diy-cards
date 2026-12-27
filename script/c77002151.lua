--真红眼炎钢龙
local cm,m,t=GetID()  
function cm.initial_effect(c)
	--fusion material
	c:EnableReviveLimit()
	aux.AddFusionProcCodeFun(c,74677422,aux.FilterBoolFunction(Card.IsRace,RACE_DRAGON),1,true,true)
	--special summon condition
	local e31=Effect.CreateEffect(c)
	e31:SetType(EFFECT_TYPE_SINGLE)
	e31:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e31:SetCode(EFFECT_SPSUMMON_CONDITION)
	e31:SetRange(LOCATION_EXTRA)
	e31:SetValue(aux.fuslimit)
	c:RegisterEffect(e31)
	--special summon rule
	local e21=Effect.CreateEffect(c)
	e21:SetType(EFFECT_TYPE_FIELD)
	e21:SetCode(EFFECT_SPSUMMON_PROC)
	e21:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e21:SetRange(LOCATION_EXTRA)
	e21:SetCondition(cm.srcon)
	e21:SetOperation(cm.srcop)
	c:RegisterEffect(e21)
	--Effect 1
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,m)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetTarget(cm.sptg)
	e1:SetOperation(cm.spop)
	c:RegisterEffect(e1)
	--Effect 2  
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetTarget(cm.atktarget)
	c:RegisterEffect(e2)
	--Effect 3 
	local e12=Effect.CreateEffect(c)
	e12:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e12:SetCode(EVENT_DAMAGE)
	e12:SetProperty(EFFECT_FLAG_DELAY)
	e12:SetRange(LOCATION_MZONE)
	e12:SetCondition(cm.ctcon)
	e12:SetOperation(cm.ctop)
	c:RegisterEffect(e12)
end
cm.material_setcode=0x3b
function cm.red_eyes_fusion_check(tp,sg,fc)
	return sg:IsExists(Card.IsFusionCode,1,nil,74677422)
end
--special summon rule
function cm.blfilter(c,fc,tp)
	return c:IsFusionCode(74677422) 
		and c:IsAbleToGraveAsCost()
		and Duel.GetLocationCountFromEx(tp,tp,c,fc)>0 
		and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_SPECIAL)
end
function cm.blfilter1(c,fc,tp)
	return c:IsFusionCode(74677422) 
		and c:IsFaceup()
		and c:IsAbleToGraveAsCost()
		and Duel.GetLocationCountFromEx(tp,tp,c,fc)>0 
		and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_SPECIAL)
end
function cm.blfilter2(c,fc,tp)
	return c:IsFusionCode(68540058) 
		and c:IsAbleToGraveAsCost()
		and Duel.GetLocationCountFromEx(tp,tp,c,fc)>0 
		and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_SPECIAL)
end
function cm.blfilter3(c,fc,tp)
	return c:IsFusionCode(68540058) 
		and c:IsFaceup()
		and c:IsAbleToGraveAsCost()
		and Duel.GetLocationCountFromEx(tp,tp,c,fc)>0 
		and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_SPECIAL)
end
function cm.srcon(e,c)
	if c==nil then return true end
	local tp=e:GetHandler():GetControler()
	local mg=Duel.GetMatchingGroup(cm.blfilter,tp,LOCATION_MZONE,0,nil,c,tp)
	local mg1=Duel.GetMatchingGroup(cm.blfilter1,tp,0,LOCATION_MZONE,nil,c,tp)
	local mg2=Duel.GetMatchingGroup(cm.blfilter2,tp,LOCATION_ONFIELD,0,nil,c,tp)
	local mg3=Duel.GetMatchingGroup(cm.blfilter3,tp,0,LOCATION_ONFIELD,nil,c,tp)
	return (#mg>0 or #mg1>0) and (#mg2>0 or #mg3>0)
end
function cm.srcop(e,tp,eg,ep,ev,re,r,rp,c)
	local mg=Duel.GetMatchingGroup(cm.blfilter,tp,LOCATION_MZONE,0,nil,c,tp)
	local mg1=Duel.GetMatchingGroup(cm.blfilter1,tp,0,LOCATION_MZONE,nil,c,tp)
	local mg2=Duel.GetMatchingGroup(cm.blfilter2,tp,LOCATION_ONFIELD,0,nil,c,tp)
	local mg3=Duel.GetMatchingGroup(cm.blfilter3,tp,0,LOCATION_ONFIELD,nil,c,tp)
	if (#mg>0 or #mg1>0) and (#mg2>0 or #mg3>0) then
		mg:Merge(mg1) 
		mg2:Merge(mg3) 
		if #mg>0  and #mg2>0  then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local g=mg:Select(tp,1,1,nil)
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local g1=mg2:Select(tp,1,1,nil)
			local tc=g1:GetFirst()
			if tc:IsOnField() and tc:IsFacedown() then
				Duel.ConfirmCards(1-tp,tc) 
			end
			if #g>0 and #g1>0  then
				g:Merge(g1) 
				Duel.SendtoGrave(g,REASON_COST)
			end
		end
	end
end
--Effect 1
function cm.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(m)==0
		and (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
end
function cm.spfilter(c,e,tp)
	return c:IsSetCard(0x3b) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(cm.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(cm.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
--Effect 2
function cm.atktarget(e,c)
	return c:GetAttack()~=c:GetBaseAttack()
end
--Effect 3 
function cm.ctcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=0
	local player=e:GetHandler():GetControler()
	if eg then tc=eg:GetFirst() end
	if re then tc=re:GetHandler() end
	return tc~=0
		and (eg~=nil or re~=nil)
		and ep~=tp and tc:IsSetCard(0x3b)
		and (tc:GetControler(player) or tc:IsPreviousControler(player))
		and (tc:IsLocation(LOCATION_MZONE) or tc:IsPreviousLocation(LOCATION_ONFIELD))
		and not tc:IsOriginalCodeRule(m)
end
function cm.ctop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,m)
	Duel.Damage(1-tp,500,REASON_EFFECT)
end