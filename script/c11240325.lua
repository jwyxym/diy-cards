local s,id,o=GetID()
function s.initial_effect(c)
	-- ①：公开手卡中所有「惊喜☆翻牌」卡名记述卡，翻卡组直到出现同数量的非记述卡
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，抽1；是「惊喜☆翻牌」卡名记述卡的场合返回卡组顶
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(s.cost)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end
function s.surprise(c)
	return c:IsCode(11240280) or c:IsCode(11240285)
		or c:IsCode(11240290) or c:IsCode(11240295) or c:IsCode(11240300)
		or c:IsCode(11240305) or c:IsCode(11240310) or c:IsCode(11240315)
		or c:IsCode(11240320) or c:IsCode(11240325)
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.surprise,tp,LOCATION_HAND,0,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local hg=Duel.GetMatchingGroup(s.surprise,tp,LOCATION_HAND,0,nil)
	local n=hg:GetCount()
	if n==0 then return end
	Duel.ConfirmCards(1-tp,hg)
	local dg=Duel.GetDecktopGroup(tp,Duel.GetFieldGroupCount(tp,LOCATION_DECK,0))
	local pos=0
	local nm=Group.CreateGroup()
	local mt=Group.CreateGroup()
	for tc in aux.Next(dg) do
		pos=pos+1
		if s.surprise(tc) then
			mt:AddCard(tc)
		else
			nm:AddCard(tc)
			if nm:GetCount()>=n then break end
		end
	end
	if pos>0 then
		Duel.ConfirmDecktop(tp,pos)
	end
	if nm:GetCount()>0 then
		Duel.SendtoHand(nm,nil,REASON_EFFECT)
	end
	if hg:GetCount()>0 then
		Duel.SendtoDeck(hg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
	Duel.ShuffleDeck(tp)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Draw(tp,1,REASON_EFFECT)
	local g=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_HAND)
	if g:GetCount()>0 and s.surprise(g:GetFirst()) then
		Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT)
	end
end

