--风雪月神 天星之刹那
function c38030175.initial_effect(c)
	--
	c:EnableReviveLimit()
	aux.AddCodeList(c,38030191)
	--to hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38030175,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,38030175)
	e1:SetCondition(c38030175.thcon)
	e1:SetTarget(c38030175.thtg)
	e1:SetOperation(c38030175.thop)
	c:RegisterEffect(e1)
	--to hand and ...
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON+CATEGORY_REMOVE+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,38030175+1)
	e2:SetCost(c38030175.rmcost)
	e2:SetTarget(c38030175.rmtg)
	e2:SetOperation(c38030175.rmop)
	c:RegisterEffect(e2)
end
function c38030175.thcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rc:IsCode(38030191) or rc:IsRace(RACE_WINDBEAST) and rc:IsType(TYPE_RITUAL)
end
function c38030175.thfilter(c,chk)
	return c:IsRace(RACE_WINDBEAST) and c:IsAbleToHand() and (chk==0 or aux.NecroValleyFilter()(c))-- and c:IsFaceupEx() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function c38030175.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030175.thfilter,tp,LOCATION_DECK,0,1,nil,0) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c38030175.gthfilter(c,chk)
	return c:IsCode(38030191) and c:IsAbleToHand() and aux.NecroValleyFilter()(c)
end
function c38030175.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,c38030175.thfilter,tp,LOCATION_DECK,0,1,1,nil,1):GetFirst()
	if not tc then return end
	--Duel.HintSelection(Group.FromCards(tc))
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tc)
	--
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c38030175.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	--
	if not Duel.IsExistingMatchingCard(c38030175.gthfilter,tp,LOCATION_GRAVE,0,1,nil,0) or not Duel.SelectYesNo(tp,aux.Stringid(38030175,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tg=Duel.SelectMatchingCard(tp,c38030175.gthfilter,tp,LOCATION_GRAVE,0,1,1,nil,1)
	Duel.BreakEffect()
	Duel.HintSelection(tg)
	Duel.SendtoHand(tg,nil,REASON_EFFECT)
end
function c38030175.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_WINDBEAST)
end
function c38030175.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckLPCost(tp,1500) end
	Duel.PayLPCost(tp,1500)
end
function c38030175.rmfilter(c)
	return c:IsLevelAbove(4) and c:IsRace(RACE_WINDBEAST) and c:IsAbleToRemove()
end
function c38030175.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(c38030175.rmfilter,tp,LOCATION_GRAVE,0,e:GetHandler())
	if chk==0 then return #g>0 and e:GetHandler():IsAbleToHand() or (Duel.GetMZoneCount(tp)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function c38030175.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() or aux.NecroValleyNegateCheck(c) or not aux.NecroValleyFilter()(c) then return end
	local b1=c:IsAbleToHand()
	local b2=Duel.GetMZoneCount(tp)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
	if not (b1 or b2) then return end
	if b1 and (not b2 or Duel.SelectOption(tp,1190,1152)==0) then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	else
		c:SetMaterial(nil)
		Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		c:CompleteProcedure()
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local rg=Duel.SelectMatchingCard(tp,c38030175.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if #rg==0 then return end
	--Duel.BreakEffect()
	Duel.HintSelection(rg)
	Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
end
