--颂月小夜曲
function c38030191.initial_effect(c)
	aux.AddCodeList(c,38030191)
	--Activate
	aux.AddRitualProcGreater2(c,c38030191.ritual_filter,LOCATION_HAND+LOCATION_GRAVE)
	--to deck
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,38030191)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c38030191.tdtg)
	e2:SetOperation(c38030191.tdop)
	c:RegisterEffect(e2)
end
function c38030191.ritual_filter(c)
	return c:IsType(TYPE_RITUAL) and c:IsRace(RACE_WINDBEAST)
end
function c38030191.tdfilter(c)
	return c:IsAbleToDeck() and c:IsSetCard(0x6616) and c:IsFaceupEx() and not c:IsCode(38030191)-- and aux.NecroValleyFilter()(c)
end
function c38030191.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c38030191.tdfilter,tp,0x30,0,1,e:GetHandler()) and Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function c38030191.tdop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local tg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c38030191.tdfilter),tp,0x30,0,1,5,nil)
	if #tg>0 then
		Duel.HintSelection(tg)
		Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		if Duel.IsPlayerCanDraw(tp,1) then Duel.BreakEffect() end
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
