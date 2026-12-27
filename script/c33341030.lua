--神秘主义宇宙 SAKURA
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,33341000)
	--①：让自己场上1张表侧表示的魔法·陷阱卡回到手卡才能发动。手卡·墓地的这张卡特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--②：当作永续魔法卡使用的场合才能发动。翻卡直到怪兽出现，那只怪兽当作永续魔法卡放置…
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+100)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end
function s.costfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
		and (c:GetOriginalType() & (TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)) == 0
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_SZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_SZONE,0,1,1,nil)
	Duel.SendtoHand(g,nil,REASON_COST)
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local fromgrave=c:IsLocation(LOCATION_GRAVE)
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	--从墓地特殊召唤的场合，这张卡从场上离开的场合作为回到卡组
	if fromgrave then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(LOCATION_DECK)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		c:RegisterEffect(e1)
	end
end
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_SZONE) and c:IsType(TYPE_SPELL+TYPE_CONTINUOUS)
end
function s.deckmonster(c)
	return c:IsType(TYPE_MONSTER)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.deckmonster,tp,LOCATION_DECK,0,1,nil) end
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local mg=Duel.GetMatchingGroup(s.deckmonster,tp,LOCATION_DECK,0,nil)
	if mg:GetCount()==0 then return end
	local dcount=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
	local seq=-1
	local qc=nil
	for tc in aux.Next(mg) do
		if tc:GetSequence()>seq then
			seq=tc:GetSequence()
			qc=tc
		end
	end
	if not qc then return end
	Duel.ConfirmDecktop(tp,dcount-seq)
	local placed=false
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.MoveToField(qc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
		placed=true
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		qc:RegisterEffect(e1)
	end
	--剩下的翻开的卡回到卡组洗切
	Duel.ShuffleDeck(tp)
	--这个效果把有「流星骑士团团长 SAKURA」的卡名记述的卡放置的场合，可以再从卡组最上面把2张卡送去墓地
	if placed and aux.IsCodeListed(qc,33341000)
		and Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_DECK,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.DiscardDeck(tp,2,REASON_EFFECT)
	end
end
