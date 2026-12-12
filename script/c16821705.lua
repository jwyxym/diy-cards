--砂女郎
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,32751480)
	--卡组检索
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE+LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--无效
    local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.discon)
	e2:SetCost(s.discost)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
    if c:IsPreviousLocation(LOCATION_MZONE) then
    	e:SetLabel(100)
    end
end
function s.spfilter(c,e,tp,ec,res1,res2)
	local b1=c:IsLocation(LOCATION_HAND+LOCATION_GRAVE) and aux.IsCodeOrListed(c,32751480) 
    	and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and res1
    local b2=c:IsCode(32751480) and c:IsType(TYPE_FUSION) and c:CheckFusionMaterial() and res2
    	and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
        and Duel.GetLocationCountFromEx(tp,tp,ec,c)>0 
	return (b1 or b2)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
    local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    	or (Duel.GetMZoneCount(tp,c)>0 and e:IsCostChecked())
    local b2=c:IsLocation(LOCATION_MZONE) and e:IsCostChecked()
    	and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL)   
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_EXTRA,0,1,c,e,tp,c,b1,b2) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    local b2=e:GetLabel()==100 and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL) 
    local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_EXTRA,0,nil,e,tp,nil,b1,b2)
    if sg:GetCount()>0 then
    	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    	local sc=sg:Select(tp,1,1,nil):GetFirst()
        if not sc then return end
        if sc:IsLocation(LOCATION_EXTRA) then
        	sc:SetMaterial(nil)
			if Duel.SpecialSummon(sc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)~=0 then
				sc:CompleteProcedure()
			end
    	else
			Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
    	end
	end
end
function s.confilter(c)
	return c:IsFaceup() and c:IsCode(32751480)
end
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return rp==1-tp and Duel.IsChainDisablable(ev) and re:IsActiveType(TYPE_MONSTER)
    	and loc&(LOCATION_HAND|LOCATION_GRAVE|LOCATION_REMOVED)>0
		and Duel.IsExistingMatchingCard(s.confilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.costfilter(c)
	return c:IsRace(RACE_ROCK) and c:IsType(TYPE_FUSION) and c:IsAbleToDeckOrExtraAsCost()
end
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,c)
    	and c:IsAbleToDeckOrExtraAsCost() end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,c)
	g:AddCard(c)
    Duel.HintSelection(g)
	Duel.SendtoDeck(g,nil,2,REASON_COST)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end