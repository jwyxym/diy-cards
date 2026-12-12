--魊影的始发点
function c54654679.initial_effect(c)
	c:EnableReviveLimit()
	--Synchro summon
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	
	--Special summon fish monsters
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(54654679,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,54654679)
	e1:SetCondition(c54654679.spcon)
	e1:SetTarget(c54654679.sptg)
	e1:SetOperation(c54654679.spop)
	c:RegisterEffect(e1)
	
	--Banish self and other cards
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(54654679,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,54654680)
	e2:SetCost(c54654679.bancost)
	e2:SetTarget(c54654679.bantg)
	e2:SetOperation(c54654679.banop)
	c:RegisterEffect(e2)
end

--Effect 1: Synchro summon success condition
function c54654679.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end

function c54654679.spfilter(c,e,tp)
	return c:IsRace(RACE_FISH) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function c54654679.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chk==0 then return ft>1
		and Duel.IsExistingMatchingCard(c54654679.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function c54654679.gcheck(g)
	if #g==1 then return true end
	return g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)<=1
		and g:FilterCount(Card.IsLocation,nil,LOCATION_REMOVED)<=1
end
function c54654679.spop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c54654679.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft>1 and #g>0 then
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then return false end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=g:SelectSubGroup(tp,c54654679.gcheck,false,2,2)
		if sg then
			Duel.BreakEffect()
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
--Effect 2: Banish self and other cards
function c54654679.bancost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	--Temporarily banish until end of turn
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetLabelObject(c)
	e1:SetOperation(c54654679.retop)
	Duel.RegisterEffect(e1,tp)
	
	Duel.Remove(c,POS_FACEUP,REASON_COST+REASON_TEMPORARY)
end

function c54654679.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject()
	if c and c:IsLocation(LOCATION_REMOVED) then
		Duel.ReturnToField(c)
	end
	e:Reset()
end

function c54654679.bantg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,0,LOCATION_ONFIELD)
end

function c54654679.banop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g1=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	if g1:GetCount()>0 and Duel.Remove(g1,POS_FACEUP,REASON_EFFECT)~=0 then
		local tc=g1:GetFirst()
		--Check if banished own Fish monster (excluding self)
		local fish_removed=false
		if tc:IsLocation(LOCATION_REMOVED) and tc:IsControler(tp) and tc~=e:GetHandler() 
			and tc:IsRace(RACE_FISH) then
			fish_removed=true
		end
		
		--If banished own Fish monster (excluding self), can banish up to 3 cards from opponent's grave
		if fish_removed then
			local g2=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,nil)
			if g2:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(54654679,2)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
				local sg=g2:Select(tp,1,3,nil)
				if sg:GetCount()>0 then
					Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
				end
			end
		end
	end
end