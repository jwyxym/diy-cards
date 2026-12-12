--死荫邪魔 怠惰蝇虫
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddFusionProcFun2(c,s.filter2,s.filter1,true)
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
		e1:SetCode(EVENT_SPSUMMON_SUCCESS)
		e1:SetProperty(EFFECT_FLAG_DELAY)
		e1:SetCountLimit(1,id)
		e1:SetTarget(s.cl_sptg)
		e1:SetOperation(s.cl_spop)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,1))
		e2:SetCategory(CATEGORY_EQUIP)
		e2:SetType(EFFECT_TYPE_QUICK_O)
		e2:SetCode(EVENT_FREE_CHAIN)
		e2:SetRange(LOCATION_MZONE)
		e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
		e2:SetCountLimit(1)
		e2:SetTarget(s.cl_eqtg)
		e2:SetOperation(s.cl_eqop)
		c:RegisterEffect(e2)
end
function s.filter1(c,e,tp)
	return ((c:IsFusionSetCard(0xa03) and c:IsFusionType(TYPE_MONSTER)) or (c:IsLevelBelow(4)))
end
function s.filter2(c,e,tp)
	return c:IsFusionSetCard(0xa03) and c:IsFusionType(TYPE_MONSTER)
end
function s.cl_spfilter(fc,e,tp)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER) and fc:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.cl_sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and (Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
				or Duel.IsExistingMatchingCard(s.cl_spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp))
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.cl_spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
	g:Merge(Duel.GetMatchingGroup(s.cl_spfilter,tp,LOCATION_REMOVED,0,nil,e,tp))
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=g:Select(tp,1,1,nil)
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
function s.cl_eqfilter(tc)
	return tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup()
end
function s.cl_eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and s.cl_eqfilter(chkc) end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingTarget(s.cl_eqfilter,tp,0,LOCATION_MZONE,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.cl_eqfilter,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.cl_eqlimit(e,fc)
	return e:GetOwner()==fc
end
function s.cl_eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not (c:IsRelateToEffect(e) and c:IsLocation(LOCATION_MZONE) and tc and tc:IsRelateToEffect(e) and tc:IsFaceup()) then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if Duel.Equip(tp,c,tc) then
		c:SetCardTarget(tc)
		local e3=Effect.CreateEffect(tc)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_EQUIP_LIMIT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		e3:SetValue(s.cl_eqlimit)
		c:RegisterEffect(e3)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_TARGET)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetRange(LOCATION_SZONE)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_TARGET)
		e2:SetCode(EFFECT_CANNOT_ATTACK)
		e2:SetRange(LOCATION_SZONE)
		c:RegisterEffect(e2)
	end
end
function s.cl_spfilter(fc,e,tp)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER) and fc:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.cl_sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and (Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
				or Duel.IsExistingMatchingCard(s.cl_spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp))
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.cl_spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
	g:Merge(Duel.GetMatchingGroup(s.cl_spfilter,tp,LOCATION_REMOVED,0,nil,e,tp))
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=g:Select(tp,1,1,nil)
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
function s.cl_eqfilter(tc)
	return tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup()
end
function s.cl_eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and s.cl_eqfilter(chkc) end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingTarget(s.cl_eqfilter,tp,0,LOCATION_MZONE,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.cl_eqfilter,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.cl_eqlimit(e,fc)
	return e:GetOwner()==fc
end
function s.cl_eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not (c:IsRelateToEffect(e) and c:IsLocation(LOCATION_MZONE) and tc and tc:IsRelateToEffect(e) and tc:IsFaceup()) then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if Duel.Equip(tp,c,tc) then
		c:SetCardTarget(tc)
		local e3=Effect.CreateEffect(tc)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_EQUIP_LIMIT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		e3:SetValue(s.cl_eqlimit)
		c:RegisterEffect(e3)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_TARGET)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetRange(LOCATION_SZONE)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_TARGET)
		e2:SetCode(EFFECT_CANNOT_ATTACK)
		e2:SetRange(LOCATION_SZONE)
		c:RegisterEffect(e2)
	end
end
