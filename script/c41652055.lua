-- 哲人容器
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	-- ①：这张卡召唤·特殊召唤的场合才能发动
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 同调召唤「赫尔墨斯之鸟」时，可以把此卡当作调整使用
	local eT=Effect.CreateEffect(c)
	eT:SetType(EFFECT_TYPE_SINGLE)
	eT:SetCode(EFFECT_TUNER)
	eT:SetValue(s.tunerval)
	c:RegisterEffect(eT)
end
function s.tunerval(e,sc)
	return sc and sc:IsCode(41652032) and e:GetHandler():IsControler(sc:GetControler())
end
function s.retfilter(c)
	if not c:IsCode(41652000) or not c:IsAbleToDeck() then return false end
	if c:IsLocation(LOCATION_GRAVE) then return true end
	return c:IsFaceup()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	e:SetLabel(0)
	local g=Duel.GetMatchingGroup(s.retfilter,tp,LOCATION_ONFIELD+LOCATION_PZONE+LOCATION_GRAVE+LOCATION_REMOVED+LOCATION_EXTRA,0,nil)
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local sg=g:Select(tp,1,1,nil)
		if sg:GetCount()>0 then
			local tc=sg:GetFirst()
			local bonus=0
			if not tc:IsLocation(LOCATION_GRAVE) then bonus=1 end
			if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)>0 then
				e:SetLabel(bonus)
			end
		end
	end
end
function s.thfilter(c)
	return aux.IsCodeOrListed(c,41652000) and c:IsAbleToHand()
end
function s.wzfilter(c)
	return c:IsCode(41652000) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.GetFlagEffect(tp,id)==0 and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.GetFlagEffect(tp,id+1)==0 and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=2
	if chk==0 then return b1 or b2 end
	local op
	if b1 and not b2 then op=1
	elseif b2 and not b1 then op=2
	else op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))+1 end
	local bonus=e:GetLabel()
	e:SetLabel(bonus+op*10)
	if op==1 then
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	else
		Duel.RegisterFlagEffect(tp,id+1,RESET_PHASE+PHASE_END,0,1)
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
	end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local lbl=e:GetLabel()
	local bonus=lbl%10
	local op=math.floor(lbl/10)
	local c=e:GetHandler()
	if op==1 then
		local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
		if g:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local sg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
			if sg:GetCount()>0 then
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,sg)
			end
		end
	elseif op==2 then
		Duel.Draw(tp,2,REASON_EFFECT)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
	if bonus==1 then
		local g=Duel.GetMatchingGroup(s.wzfilter,tp,LOCATION_DECK,0,nil)
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local sg=Duel.SelectMatchingCard(tp,s.wzfilter,tp,LOCATION_DECK,0,1,1,nil)
			if sg:GetCount()>0 then
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,sg)
			end
		end
	end
end
