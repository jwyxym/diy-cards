local s,id,o=GetID()
function s.mat1(fc)
	return fc:IsSetCard(0x172) and fc:IsType(TYPE_MONSTER)
end
function s.mat2(fc)
	return fc:IsAttribute(ATTRIBUTE_DARK)
end
function s.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return false end
	local g1=Duel.GetMatchingGroup(s.mat1,tp,LOCATION_MZONE,0,nil)
	return g1:IsExists(function(fc)
		return Duel.IsExistingMatchingCard(function(fc2) return s.mat2(fc2) and fc2~=fc end,tp,LOCATION_MZONE,0,1,nil)
	end,1,nil)
end
function s.sprop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g1=Duel.SelectMatchingCard(tp,s.mat1,tp,LOCATION_MZONE,0,1,1,nil)
	local fc=g1:GetFirst()
	if not fc then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g2=Duel.SelectMatchingCard(tp,function(fc2) return s.mat2(fc2) and fc2~=fc end,tp,LOCATION_MZONE,0,1,1,nil)
	local fc2=g2:GetFirst()
	if not fc2 then return end
	Duel.SendtoGrave(Group.FromCards(fc,fc2),REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
end
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and re:GetActivateLocation()==LOCATION_GRAVE
end
function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,re:GetHandler(),1,0,0)
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local c=re:GetHandler()
	Duel.ChangeChainOperation(ev,function(e,tp,eg,ep,ev,re,r,rp)
		if not (c and aux.NecroValleyFilter(aux.TRUE)(c)) then return end
		Duel.Remove(c,POS_FACEUP,REASON_EFFECT)
		local g=Duel.GetMatchingGroup(s.desfilter,1-tp,LOCATION_MZONE,0,nil)
		if g:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local sg=g:Select(tp,1,1,nil)
			Duel.Destroy(sg,REASON_EFFECT)
		end
	end)
end
function s.desfilter(fc)
	return fc:IsSetCard(0x172) and fc:IsType(TYPE_MONSTER) and fc:IsAttribute(ATTRIBUTE_DARK)
end
function s.lecon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_REMOVED) and not c:IsFaceup() then return false end
	return c:IsPreviousControler(tp) and c:GetReasonPlayer()==1-tp
end
function s.letg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
			and aux.NecroValleyFilter(aux.TRUE)(c)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.xyzfilter(fc,e,tp,mc)
	return fc:IsSetCard(0x172) and fc:IsType(TYPE_XYZ)
		and mc:IsCanBeXyzMaterial(fc)
		and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,mc,fc)>0
end
function s.leop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)<=0 then return end
	if not c:IsLocation(LOCATION_MZONE) then return end
	local g=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil,e,tp,c)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=g:Select(tp,1,1,nil):GetFirst()
	if not sc then return end
	sc:SetMaterial(Group.FromCards(c))
	Duel.Overlay(sc,Group.FromCards(c))
	Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
	sc:CompleteProcedure()
end
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddFusionProcFun2(c,s.mat1,s.mat2,true)
	--summon procedure
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.sprcon)
	e0:SetOperation(s.sprop)
	c:RegisterEffect(e0)
	--effect 1
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.chcon)
	e1:SetTarget(s.chtg)
	e1:SetOperation(s.chop)
	c:RegisterEffect(e1)
	--effect 2
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.lecon)
	e2:SetTarget(s.letg)
	e2:SetOperation(s.leop)
	c:RegisterEffect(e2)
end