--命契之丝的训练
local s,id,o=GetID()
function s.initial_effect(c)
	--① 让「命契之丝」怪兽得到效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(3,id+1000)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--② 墓地3张「命契之丝」卡回到卡组
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+2000)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end
function s.tfilter(c)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER) and c:IsFaceup()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.tfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or not tc:IsLocation(LOCATION_MZONE) then return end
	if tc:GetFlagEffect(id+1000)>0 then return end
	local e1=Effect.CreateEffect(tc)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.gcon)
	e1:SetTarget(s.gtg)
	e1:SetOperation(s.gop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	tc:RegisterFlagEffect(id+1000,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,1))
end
--是否在连接怪兽所连接区
function s.inlink(c)
	local tp=c:GetControler()
	local seq=c:GetSequence()
	if seq>4 then return false end
	local lg=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,nil,TYPE_LINK)
	local lc=lg:GetFirst()
	while lc do
		if lc:IsFaceup() and bit.band(lc:GetLinkedZone(tp),bit.lshift(1,seq))~=0 then return true end
		lc=lg:GetNext()
	end
	return false
end
function s.canmove(tp,c)
	local seq=c:GetSequence()
	for i=0,4 do
		if i~=seq and Duel.CheckLocation(tp,LOCATION_MZONE,i) then return true end
	end
	return false
end
function s.gcon(e)
	return s.inlink(e:GetHandler())
end
function s.gtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.canmove(tp,e:GetHandler()) end
end
function s.gop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_MZONE) then return end
	local cp=c:GetControler()
	if not s.canmove(cp,c) then return end
	local flag=0xff
	for i=0,4 do
		if i~=c:GetSequence() and Duel.CheckLocation(cp,LOCATION_MZONE,i) then
			flag=bit.bxor(flag,bit.lshift(1,i))
		end
	end
	Duel.Hint(HINT_SELECTMSG,cp,HINTMSG_TOZONE)
	local sel=Duel.SelectDisableField(cp,1,LOCATION_MZONE,0,flag)
	if sel==0 then return end
	local v=sel
	local nseq=0
	while v>1 do v=math.floor(v/2); nseq=nseq+1 end
	if nseq>4 then return end
	if not Duel.CheckLocation(cp,LOCATION_MZONE,nseq) then return end
	Duel.MoveSequence(c,nseq)
	if Duel.GetLocationCount(cp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.gvfilter,cp,LOCATION_GRAVE,0,1,nil,e,cp) then return end
	Duel.Hint(HINT_SELECTMSG,cp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(cp,s.gvfilter,cp,LOCATION_GRAVE,0,1,1,nil,e,cp)
	if g:GetCount()>0 then Duel.SpecialSummon(g,0,cp,cp,false,false,POS_FACEUP) end
end
function s.gvfilter(c,e,tp)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
--②
function s.rtfilter(c)
	return c:IsSetCard(0xe9c) and c:IsAbleToDeck()
end
function s.rtfilter2(c,ec)
	return c~=ec and s.rtfilter(c)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToDeck()
		and Duel.IsExistingMatchingCard(s.rtfilter2,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,c) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,3,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsAbleToDeck() then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,s.rtfilter2,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,2,c)
	if g:GetCount()<2 then return end
	g:AddCard(c)
	if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
	Duel.Draw(tp,1,REASON_EFFECT)
end
