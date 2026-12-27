--彗星形态 SAKURA
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,33341000)
	--连接召唤：包含「流星骑士团团长 SAKURA」的怪兽2只
	aux.AddLinkProcedure(c,nil,2,2,s.lcheck)
	c:EnableReviveLimit()
	--①：连接召唤的场合，以下效果依次适用
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_HANDES)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
end

function s.lcheck(g,lc)
	return g:IsExists(Card.IsCode,1,nil,33341000)
end
function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

--①
function s.gfilter(c)
	return aux.IsCodeOrListed(c,33341000) and c:IsAbleToGrave()
end
function s.hfilter(c)
	return aux.IsCodeOrListed(c,33341000) and c:IsAbleToHand()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.gfilter,tp,LOCATION_DECK,0,1,nil)
		or Duel.IsExistingMatchingCard(s.hfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
		or Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_ONFIELD+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	-- ●1：从卡组把1张有「流星骑士团团长 SAKURA」卡名记述的卡送去墓地
	local g1=Duel.GetMatchingGroup(s.gfilter,tp,LOCATION_DECK,0,nil)
	if #g1>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local sg1=g1:Select(tp,1,1,nil)
		if #sg1>0 then Duel.SendtoGrave(sg1,REASON_EFFECT) end
	end
	-- ●2：从自己的场上·墓地让1张有「流星骑士团团长 SAKURA」卡名记述的卡回到手卡
	local g2=Duel.GetMatchingGroup(s.hfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
	if #g2>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg2=g2:Select(tp,1,1,nil)
		if #sg2>0 then
			Duel.SendtoHand(sg2,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg2)
		end
	end
	-- ●3：从手卡把1张卡丢弃
	local g3=Duel.GetMatchingGroup(Card.IsDiscardable,tp,LOCATION_HAND,0,nil)
	if #g3>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
		local sg3=g3:Select(tp,1,1,nil)
		if #sg3>0 then Duel.SendtoGrave(sg3,REASON_DISCARD+REASON_EFFECT) end
	end
end
