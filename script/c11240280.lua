local s,id,o=GetID()
function s.initial_effect(c)
	-- ①：从卡组选1张卡放到卡组顶
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.toptg)
	e1:SetOperation(s.topop)
	c:RegisterEffect(e1)
	-- ②：墓地·除外的这张卡返回卡组，决斗中适用攻击前翻卡效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e2:SetCost(s.cost)
	e2:SetOperation(s.op)
	c:RegisterEffect(e2)
end
function s.surprise(c)
	return c:IsCode(11240280) or c:IsCode(11240285)
		or c:IsCode(11240290) or c:IsCode(11240295) or c:IsCode(11240300)
		or c:IsCode(11240305) or c:IsCode(11240310) or c:IsCode(11240315)
		or c:IsCode(11240320) or c:IsCode(11240325)
end
function s.toptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
end
function s.topop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
	local g=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		Duel.MoveSequence(tc,SEQ_DECKTOP)
		Duel.ConfirmDecktop(tp,1)
	end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToDeck() end
	Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(0,id)>0 then return end
	Duel.RegisterFlagEffect(0,id,0,0,1)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLE_CONFIRM)
	e1:SetCondition(s.revcon)
	e1:SetOperation(s.revop)
	Duel.RegisterEffect(e1,tp)
end
function s.revcon(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	return a and a:IsControler(1-tp)
end
function s.revop(e,tp,eg,ep,ev,re,r,rp)
	Duel.DisableShuffleCheck()
	Duel.ConfirmDecktop(tp,1)
	local tc=Duel.GetDecktopGroup(tp,1):GetFirst()
	if not tc then return end
	if s.surprise(tc) and tc:IsType(TYPE_MONSTER)
		and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	elseif s.surprise(tc) and tc:IsType(TYPE_SPELL+TYPE_TRAP) then
		s.apply(tc,tp,eg,ep,ev,re,r,rp)
	else
		Duel.MoveSequence(tc,SEQ_DECKBOTTOM)
	end
end
function s.apply(tc,tp,eg,ep,ev,re,r,rp)
	local ae=tc:GetActivateEffect()
	if not ae then return end
	if tc:IsType(TYPE_TRAP) then
		local con=ae:GetCondition()
		if con and not con(ae,tp,eg,ep,ev,re,r,rp) then return end
	end
	ae:SetCostCheck(false)
	local tg=ae:GetTarget()
	if tg and not tg(ae,tp,eg,ep,ev,re,r,rp,0) then return end
	if tg then
		tg(ae,tp,eg,ep,ev,re,r,rp,1)
	end
	local op=ae:GetOperation()
	if op then
		op(ae,tp,eg,ep,ev,re,r,rp)
	end
	if tc:IsAbleToGrave() then
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end

