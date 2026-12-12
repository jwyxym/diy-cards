--命契之丝·编织命运的丝线
local s,id,o=GetID()
function s.initial_effect(c)
	--① 丢弃1张手卡，从卡组·墓地将1只「命契之丝」怪兽特殊召唤并装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+1000)
	e1:SetCost(s.discost)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	--② 这张卡在墓地存在，把自己场上1张卡解放
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+2000)
	e2:SetCost(s.rlcost)
	e2:SetTarget(s.rltg)
	e2:SetOperation(s.rlop)
	c:RegisterEffect(e2)
end
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
--向自己的主要怪兽区域移动
function s.canmove(tp,c)
	local seq=c:GetSequence()
	for i=0,4 do
		if i~=seq and Duel.CheckLocation(tp,LOCATION_MZONE,i) then return true end
	end
	return false
end
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.canmove(tp,e:GetHandler()) end
end
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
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
end
--授予：双方回合1次，这张卡向自己的主要怪兽区域移动
function s.grantmove(tc)
	if tc:GetFlagEffect(id+3000)>0 then return end
	local e=Effect.CreateEffect(tc)
	e:SetDescription(aux.Stringid(id,1))
	e:SetType(EFFECT_TYPE_QUICK_O)
	e:SetCode(EVENT_FREE_CHAIN)
	e:SetRange(LOCATION_MZONE)
	e:SetCountLimit(1)
	e:SetTarget(s.mvtg)
	e:SetOperation(s.mvop)
	e:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e)
	tc:RegisterFlagEffect(id+3000,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,1))
end
--①
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,c) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,c)
end
function s.eqfilter(c,e,tp)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	local fromgrave=tc:IsLocation(LOCATION_GRAVE)
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	if not c:IsRelateToEffect(e) then return end
	Duel.Equip(tp,c,tc,true)
	local el=Effect.CreateEffect(c)
	el:SetType(EFFECT_TYPE_SINGLE)
	el:SetCode(EFFECT_EQUIP_LIMIT)
	el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	el:SetValue(s.eqlimit)
	el:SetLabelObject(tc)
	el:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(el)
	if fromgrave then s.grantmove(tc) end
end
--②
function s.rlfilter(c)
	return c:IsReleasable()
end
function s.rlcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsAbleToHand() and Duel.IsExistingMatchingCard(s.rlfilter,tp,LOCATION_MZONE,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,s.rlfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.Release(g,REASON_COST)
end
function s.rltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
function s.rlop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsAbleToHand() then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	end
end
