--死荫邪魔 堕骸
local s,id,o=GetID()
function s.initial_effect(c)
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e1:SetProperty(EFFECT_FLAG_DELAY)
		e1:SetCode(EVENT_LEAVE_GRAVE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCountLimit(1,id)
		e1:SetTarget(s.cl_xyztg)
		e1:SetOperation(s.cl_xyzop)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,15))
		e2:SetCategory(CATEGORY_REMOVE+CATEGORY_LEAVE_GRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e2:SetProperty(EFFECT_FLAG_DELAY)
		e2:SetCode(EVENT_TO_GRAVE)
		e2:SetRange(LOCATION_GRAVE)
		e2:SetCountLimit(1,id+o)
		e2:SetCondition(s.cl_gravecon)
		e2:SetTarget(s.cl_gravetg)
		e2:SetOperation(s.cl_graveop)
		c:RegisterEffect(e2)
		--aux: mark when released by summon procedure
		local e2a=Effect.CreateEffect(c)
		e2a:SetType(EFFECT_TYPE_SINGLE)
		e2a:SetCode(EVENT_TO_GRAVE)
		e2a:SetCondition(s.cl_markcon)
		e2a:SetOperation(s.cl_markop)
		c:RegisterEffect(e2a)
		--aux: clear flag on summon success
		local e2b=Effect.CreateEffect(c)
		e2b:SetType(EFFECT_TYPE_FIELD)
		e2b:SetCode(EVENT_SUMMON_SUCCESS)
		e2b:SetOperation(s.cl_clearop)
		c:RegisterEffect(e2b)
		--aux: clear flag on summon negated
		local e2c=Effect.CreateEffect(c)
		e2c:SetType(EFFECT_TYPE_FIELD)
		e2c:SetCode(EVENT_SUMMON_NEGATED)
		e2c:SetOperation(s.cl_clearop)
		c:RegisterEffect(e2c)
end
function s.cl_xyzfilter(fc,e,tp,mc)
	return fc:IsSetCard(0x172) and fc:IsType(TYPE_XYZ) and mc:IsCanBeXyzMaterial(fc)
		and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,mc,fc)>0
end
function s.cl_xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
			and Duel.IsExistingMatchingCard(s.cl_xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.cl_selfdes(e)
	return Duel.GetCurrentPhase()==PHASE_END
end
function s.cl_xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	if not (c:IsFaceup() and c:IsRelateToEffect(e) and c:IsControler(tp) and not c:IsImmuneToEffect(e)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.cl_xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c)
	local sc=g:GetFirst()
	if not sc then return end
	local mg=c:GetOverlayGroup()
	if mg:GetCount()~=0 then
		Duel.Overlay(sc,mg)
	end
	sc:SetMaterial(Group.FromCards(c))
	Duel.Overlay(sc,Group.FromCards(c))
	Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
	sc:CompleteProcedure()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e1:SetValue(ATTRIBUTE_DARK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sc:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SELF_DESTROY)
	e2:SetCondition(s.cl_selfdes)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sc:RegisterEffect(e2)
end
function s.cl_markcon(e,tp,eg,ep,ev,re,r,rp)
	return re==nil and bit.band(r,REASON_SUMMON+REASON_RELEASE)~=0
end
function s.cl_markop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id,RESET_PHASE+PHASE_END,0,1)
end
function s.cl_clearop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) then
		c:ResetFlagEffect(id)
	end
end
function s.cl_gravecon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return false end
	if eg:IsContains(c) then return false end
	if c:GetFlagEffect(id)>0 and re==nil and bit.band(r,REASON_SUMMON+REASON_RELEASE)~=0 then
		return false
	end
	return eg:IsExists(function(tc) return tc~=c end,1,nil)
end
function s.cl_fusmg(e,tp)
	return Duel.GetMatchingGroup(aux.NecroValleyFilter(function(mc)
		return mc:IsType(TYPE_MONSTER) and mc:IsAbleToRemove() and not mc:IsImmuneToEffect(e)
			and (mc:IsCanBeFusionMaterial() or mc:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK))
	end),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
end
function s.cl_samename(fc,tp)
	return Duel.IsExistingMatchingCard(function(sc)
		return sc:IsCode(fc:GetCode())
	end,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
end
function s.cl_fusfilter(fc,e,tp,mg,c,chkf)
	return fc:IsType(TYPE_FUSION) and fc:IsSetCard(0xa03)
		and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and not s.cl_samename(fc,tp)
		and fc:CheckFusionMaterial(mg,c,chkf)
end
function s.cl_gravetg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if not c:IsLocation(LOCATION_GRAVE) then return false end
		if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return false end
		local mg=s.cl_fusmg(e,tp)
		if not mg:IsContains(c) then return false end
		local chkf=tp
		return Duel.IsExistingMatchingCard(function(fc) return s.cl_fusfilter(fc,e,tp,mg,c,chkf) end,tp,LOCATION_EXTRA,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.cl_graveop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return end
	if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return end
	local chkf=tp
	local mg=s.cl_fusmg(e,tp)
	if not mg:IsContains(c) then return end
	local sg=Duel.GetMatchingGroup(function(fc) return s.cl_fusfilter(fc,e,tp,mg,c,chkf) end,tp,LOCATION_EXTRA,0,nil)
	if sg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,c,chkf)
	if not mat or mat:GetCount()==0 then return end
	tc:SetMaterial(mat)
	Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
function s.cl_xyzfilter(fc,e,tp,mc)
	return fc:IsSetCard(0x172) and fc:IsType(TYPE_XYZ) and mc:IsCanBeXyzMaterial(fc)
		and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,mc,fc)>0
end
function s.cl_xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
			and Duel.IsExistingMatchingCard(s.cl_xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.cl_selfdes(e)
	return Duel.GetCurrentPhase()==PHASE_END
end
function s.cl_xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	if not (c:IsFaceup() and c:IsRelateToEffect(e) and c:IsControler(tp) and not c:IsImmuneToEffect(e)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.cl_xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c)
	local sc=g:GetFirst()
	if not sc then return end
	local mg=c:GetOverlayGroup()
	if mg:GetCount()~=0 then
		Duel.Overlay(sc,mg)
	end
	sc:SetMaterial(Group.FromCards(c))
	Duel.Overlay(sc,Group.FromCards(c))
	Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
	sc:CompleteProcedure()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e1:SetValue(ATTRIBUTE_DARK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sc:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SELF_DESTROY)
	e2:SetCondition(s.cl_selfdes)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sc:RegisterEffect(e2)
end
function s.cl_markcon(e,tp,eg,ep,ev,re,r,rp)
	return re==nil and bit.band(r,REASON_SUMMON+REASON_RELEASE)~=0
end
function s.cl_markop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id,RESET_PHASE+PHASE_END,0,1)
end
function s.cl_clearop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) then
		c:ResetFlagEffect(id)
	end
end
function s.cl_gravecon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return false end
	if eg:IsContains(c) then return false end
	if c:GetFlagEffect(id)>0 and re==nil and bit.band(r,REASON_SUMMON+REASON_RELEASE)~=0 then
		return false
	end
	return eg:IsExists(function(tc) return tc~=c end,1,nil)
end
function s.cl_fusmg(e,tp)
	return Duel.GetMatchingGroup(aux.NecroValleyFilter(function(mc)
		return mc:IsType(TYPE_MONSTER) and mc:IsAbleToRemove() and not mc:IsImmuneToEffect(e)
			and (mc:IsCanBeFusionMaterial() or mc:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK))
	end),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
end
function s.cl_samename(fc,tp)
	return Duel.IsExistingMatchingCard(function(sc)
		return sc:IsCode(fc:GetCode())
	end,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
end
function s.cl_fusfilter(fc,e,tp,mg,c,chkf)
	return fc:IsType(TYPE_FUSION) and fc:IsSetCard(0xa03)
		and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and not s.cl_samename(fc,tp)
		and fc:CheckFusionMaterial(mg,c,chkf)
end
function s.cl_gravetg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if not c:IsLocation(LOCATION_GRAVE) then return false end
		if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return false end
		local mg=s.cl_fusmg(e,tp)
		if not mg:IsContains(c) then return false end
		local chkf=tp
		return Duel.IsExistingMatchingCard(function(fc) return s.cl_fusfilter(fc,e,tp,mg,c,chkf) end,tp,LOCATION_EXTRA,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.cl_graveop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return end
	if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return end
	local chkf=tp
	local mg=s.cl_fusmg(e,tp)
	if not mg:IsContains(c) then return end
	local sg=Duel.GetMatchingGroup(function(fc) return s.cl_fusfilter(fc,e,tp,mg,c,chkf) end,tp,LOCATION_EXTRA,0,nil)
	if sg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,c,chkf)
	if not mat or mat:GetCount()==0 then return end
	tc:SetMaterial(mat)
	Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
