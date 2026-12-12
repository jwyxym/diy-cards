--电算楼阁 “FPAA” 阿特拉斯
local s,id,o=GetID()
function s.initial_effect(c)
	--融合召唤	
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsRace,RACE_MACHINE),s.matfilter,true)
	c:EnableReviveLimit()
	--回到卡组	
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetCountLimit(1,id)
	e1:SetCondition(s.tdcon)
	e1:SetTarget(s.tdtg)
	e1:SetOperation(s.tdop)
	c:RegisterEffect(e1)
	--特殊召唤
    local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)    
end
function s.matfilter(c,fc)
	return c:GetOriginalRace()~=RACE_MACHINE
end    
function s.mgfilter(c,tp,mc)
	return c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE) and c:GetReason()&(REASON_FUSION+REASON_MATERIAL)==(REASON_FUSION+REASON_MATERIAL) 
    	and c:GetReasonCard()==mc and c:IsAbleToDeck()
end
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local mg=c:GetMaterial()
    local tg=mg:Filter(s.mgfilter,nil,tp,c)
	if chk==0 then return tg:GetCount()==mg:GetCount() and Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
    local dc=tg:FilterCount(Card.IsLevelBelow,nil,3)
    if dc>0 then
    	e:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)
    	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,dc)
    end
end
function s.ctfilter(c)
	return c:IsLocation(LOCATION_DECK+LOCATION_EXTRA) and c:IsLevelBelow(3)
end    
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local mg=c:GetMaterial()
    local tg=mg:Filter(aux.NecroValleyFilter(s.mgfilter),nil,tp,c)
    if tg:GetCount()~=mg:GetCount() then return end
    Duel.HintSelection(tg)
    if Duel.SendtoDeck(tg,nil,2,REASON_EFFECT)~=0 then
    	local oc=Duel.GetOperatedGroup():FilterCount(s.ctfilter,nil)
    	if oc>0 then       
        	Duel.ShuffleDeck(tp)
        	Duel.Draw(tp,oc,REASON_EFFECT)
        end
    end
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) 
        and Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
    local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0
    	and Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 and Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)>0 then
    	Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local dg1=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,0):Select(tp,1,1,nil)
        if dg1:GetCount()<=0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local dg2=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD):Select(tp,1,1,nil)
        if dg2:GetCount()<=0 then return end
        dg1:Merge(dg2)
        Duel.HintSelection(dg1)
        Duel.Destroy(dg1,REASON_EFFECT)
	end
end