--熔魂Ω-聆听元素的谐鸣
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_MOVE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.thcon1)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	local e2a=e2:Clone()
	e2a:SetCode(EVENT_TO_GRAVE)
	e2a:SetCondition(s.thcon2)
	c:RegisterEffect(e2a)
end

function s.xyzfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
end
function s.rk1filter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetRank()==1
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chk==0 then
		local b1=Duel.GetFlagEffect(tp,id+100)==0 and Duel.IsExistingTarget(s.xyzfilter,tp,LOCATION_MZONE,0,1,nil)
		local b2=Duel.GetFlagEffect(tp,id+200)==0 and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_MZONE,0,2,nil)
		return b1 or b2
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Group.CreateGroup()
	local attr={}
	local maxc=Duel.GetMatchingGroupCount(s.xyzfilter,tp,LOCATION_MZONE,0,nil)
	for i=1,maxc do
		local sg=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_MZONE,0,g,nil)
		local fg=sg:Filter(function(c) return not attr[c:GetAttribute()] end,nil)
		if #fg==0 then break end
		local tc=fg:SelectUnselect(g,tp,#g>0,false,1,1,nil)
		if not tc then break end
		g:AddCard(tc)
		attr[tc:GetAttribute()]=true
	end
	Duel.SetTargetCard(g)
	local ct=#g
	local b1=Duel.GetFlagEffect(tp,id+100)==0
	local b2=Duel.GetFlagEffect(tp,id+200)==0 and ct>=2
	local opt=0
	if b1 and b2 then
		opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
	elseif b1 then
		opt=0
	else
		opt=1
	end
	e:SetLabel(opt)
	if opt==0 then
		Duel.RegisterFlagEffect(tp,id+100,RESET_PHASE+PHASE_END,0,1)
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_DECK,nil,1,tp,LOCATION_DECK)
	else
		Duel.RegisterFlagEffect(tp,id+200,RESET_PHASE+PHASE_END,0,1)
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,math.floor(ct/2))
	end
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #g==0 then return end
	local ct=#g
	local opt=e:GetLabel()
	if opt==0 then
	Duel.ConfirmDecktop(tp,ct)
		local dg=Duel.GetDecktopGroup(tp,ct)
		for dc in aux.Next(dg) do
			if Duel.IsExistingMatchingCard(s.rk1filter,tp,LOCATION_MZONE,0,1,nil) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
				local og=Duel.SelectMatchingCard(tp,s.rk1filter,tp,LOCATION_MZONE,0,1,1,nil)
				local oc=og:GetFirst()
				if oc then
					Duel.Overlay(oc,dc)
				end
			end
		end
		Duel.RegisterFlagEffect(tp,id+100,RESET_PHASE+PHASE_END,0,1)
	else
		Duel.Draw(tp,math.floor(ct/2),REASON_EFFECT)
		Duel.RegisterFlagEffect(tp,id+200,RESET_PHASE+PHASE_END,0,1)
	end
	if c:IsRelateToEffect(e) and Duel.IsExistingMatchingCard(s.rk1filter,tp,LOCATION_MZONE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		local xg=Duel.SelectMatchingCard(tp,s.rk1filter,tp,LOCATION_MZONE,0,1,1,nil)
		local xc=xg:GetFirst()
		if xc then
			c:CancelToGrave()
			Duel.Overlay(xc,c)
		end
	end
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
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_XYZ) and c:GetRank()==1 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end