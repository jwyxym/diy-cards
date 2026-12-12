--死荫邪魔的侵袭
local s,id,o=GetID()
function s.initial_effect(c)
		local e0=Effect.CreateEffect(c)
		e0:SetDescription(aux.Stringid(id,0))
		e0:SetType(EFFECT_TYPE_SINGLE)
		e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
		e0:SetCondition(s.cl_handcon)
		c:RegisterEffect(e0)
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,1))
		e1:SetCategory(CATEGORY_DESTROY)
		e1:SetType(EFFECT_TYPE_ACTIVATE)
		e1:SetCode(EVENT_FREE_CHAIN)
		e1:SetCountLimit(1,id)
		e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
		e1:SetTarget(s.cl_destg)
		e1:SetOperation(s.cl_desop)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,2))
		e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
		e2:SetType(EFFECT_TYPE_QUICK_O)
		e2:SetCode(EVENT_FREE_CHAIN)
		e2:SetRange(LOCATION_GRAVE)
		e2:SetCountLimit(1,id)
		e2:SetCost(s.cl_gycost)
		e2:SetTarget(s.cl_fustg)
		e2:SetOperation(s.cl_fusop)
		c:RegisterEffect(e2)
end
function s.cl_handfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER) and fc:IsLevelAbove(8)
end
function s.cl_handcon(e)
	return Duel.IsExistingMatchingCard(s.cl_handfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function s.cl_monstfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER)
end
function s.cl_destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	local n=Duel.GetMatchingGroupCount(s.cl_monstfilter,tp,LOCATION_MZONE,0,nil)
	if chk==0 then
		return n>0 and Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,n,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
function s.cl_desop(e,tp,eg,ep,ev,re,r,rp)
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not tg then return end
	local g=tg:Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end
function s.cl_handfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER) and fc:IsLevelAbove(8)
end
function s.cl_handcon(e)
	return Duel.IsExistingMatchingCard(s.cl_handfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function s.cl_monstfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER)
end
function s.cl_destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	local n=Duel.GetMatchingGroupCount(s.cl_monstfilter,tp,LOCATION_MZONE,0,nil)
	if chk==0 then
		return n>0 and Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,n,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
function s.cl_desop(e,tp,eg,ep,ev,re,r,rp)
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not tg then return end
	local g=tg:Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end
function s.cl_gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsAbleToRemove() and aux.NecroValleyFilter(aux.TRUE)(c)
	end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.cl_matfilter(mc,e)
	return mc:IsType(TYPE_MONSTER) and mc:IsAbleToRemove() and not mc:IsImmuneToEffect(e)
		and (mc:IsCanBeFusionMaterial() or mc:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK))
end
function s.cl_fieldfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_MONSTER)
end
function s.cl_fusfilter(fc,e,tp)
	return fc:IsType(TYPE_FUSION) and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function s.cl_canfuse(fc,e,tp,mg,chkf)
	if not s.cl_fusfilter(fc,e,tp) then return false end
	if not fc:CheckFusionMaterial(mg,nil,chkf) then return false end
	return mg:IsExists(function(gc)
		return s.cl_fieldfilter(gc) and fc:CheckFusionMaterial(mg,gc,chkf)
	end,1,nil)
end
function s.cl_fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if not c:IsLocation(LOCATION_GRAVE) then return false end
		if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return false end
		local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_matfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e)
		if not mg:IsExists(s.cl_fieldfilter,1,nil) then return false end
		local chkf=tp
		return Duel.IsExistingMatchingCard(function(fc)
			return s.cl_canfuse(fc,e,tp,mg,chkf)
		end,tp,LOCATION_EXTRA,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.cl_fusop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return end
	local chkf=tp
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_matfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e)
	if not mg:IsExists(s.cl_fieldfilter,1,nil) then return end
	local sg=Duel.GetMatchingGroup(function(fc)
		return s.cl_canfuse(fc,e,tp,mg,chkf)
	end,tp,LOCATION_EXTRA,0,nil)
	if sg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	local mat
	while true do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
		if not mat or mat:GetCount()==0 then return end
		if mat:IsExists(s.cl_fieldfilter,1,nil) then break end
		Duel.Hint(HINT_CARD,0,id)
	end
	tc:SetMaterial(mat)
	Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
