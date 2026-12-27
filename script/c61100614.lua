--熔魂Ω-阿尔蒙克的恩赐
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_MOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.thcon1)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e2a=e2:Clone()
	e2a:SetCode(EVENT_TO_GRAVE)
	e2a:SetCondition(s.thcon2)
	c:RegisterEffect(e2a)
	
end
function s.tgfilter(c)
	--Debug.Message(Duel.GetFlagEffect(tp,c:GetCode()))
	return c:IsType(TYPE_QUICKPLAY) and c:IsType(TYPE_SPELL) and not (Duel.GetFlagEffect(tp,c:GetCode())>0 or c:IsCode(id))
end

function s.gcheck(g)
	return g:IsExists(Card.IsSetCard,1,nil,0x3572)
end

function s.ovfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetRank()==1
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_GRAVE,0,nil)
	if chk==0 then return g:CheckSubGroup(s.gcheck,2,2) and Duel.IsExistingMatchingCard(s.ovfilter,tp,LOCATION_MZONE,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local sg=g:SelectSubGroup(tp,s.gcheck,false,2,2)
	Duel.SetTargetCard(sg)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #tg~=2 or not Duel.IsExistingMatchingCard(s.ovfilter,tp,LOCATION_MZONE,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local matg=tg:Select(tp,1,1,nil)
	local matc=matg:GetFirst()
	local otherc=tg:GetFirst()
	if otherc==matc then otherc=tg:GetNext() end
	local xyzg=Duel.GetMatchingGroup(s.ovfilter,tp,LOCATION_MZONE,0,nil)
	if #xyzg>0 and c:IsRelateToEffect(e) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		local xyz=xyzg:Select(tp,1,1,nil):GetFirst()
		c:CancelToGrave()
		local mg=Group.FromCards(matc,c)
		Duel.Overlay(xyz,mg)
	end
	if otherc and otherc:IsRelateToEffect(e) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.SendtoHand(otherc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,otherc)
	end
	Duel.RegisterFlagEffect(tp,matc:GetCode(),RESET_PHASE+PHASE_END,0,1,2)
	Duel.RegisterFlagEffect(tp,otherc:GetCode(),RESET_PHASE+PHASE_END,0,1,2)
end

function s.thcon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_COST) and re:IsActivated() and re:IsActiveType(TYPE_XYZ)
		and c:IsPreviousLocation(LOCATION_OVERLAY) and c:IsLocation(LOCATION_GRAVE)
end
function s.thcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DISCARD) and c:IsLocation(LOCATION_GRAVE)
end
function s.tdfilter(c)
	return c:IsAbleToDeck()
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(1-tp,s.tdfilter,1-tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
	if #g>0 then
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end