--命契之丝的交织
local s,id,o=GetID()
function s.initial_effect(c)
	--手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(s.handcon)
	c:RegisterEffect(e0)
	--① 从卡组·墓地特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--② 墓地除外自身，交换2只怪兽的位置
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(s.swcost)
	e2:SetTarget(s.swtg)
	e2:SetOperation(s.swop)
	c:RegisterEffect(e2)
end
function s.handcon(e)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),41699990)>=2
end
--与该卡成为连接状态的连接怪兽数量（不在连接怪兽所连接区则为0）
function s.linkcount(c)
	local tp=c:GetControler()
	local seq=c:GetSequence()
	if seq>4 then return 0 end
	local ct=0
	local lg=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,nil,TYPE_LINK)
	local lc=lg:GetFirst()
	while lc do
		if lc~=c and lc:IsFaceup() and bit.band(lc:GetLinkedZone(tp),bit.lshift(1,seq))~=0 then
			ct=ct+1
		end
		lc=lg:GetNext()
	end
	return ct
end
--①
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	if not tc:IsLocation(LOCATION_MZONE) then return end
	local ct=s.linkcount(tc)
	if ct<=0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
	Duel.Draw(tp,ct,REASON_EFFECT)
end
--②
function s.swcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.swfilter(c)
	return c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5
end
function s.swtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetMatchingGroupCount(s.swfilter,tp,LOCATION_MZONE,0,nil)>=2
			or Duel.GetMatchingGroupCount(s.swfilter,1-tp,LOCATION_MZONE,0,nil)>=2
	end
	Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,2,0,0)
end
function s.swop(e,tp,eg,ep,ev,re,r,rp)
	local ch=Duel.GetCurrentChain()
	local g0=Duel.GetMatchingGroup(s.swfilter,tp,LOCATION_MZONE,0,nil)
	local g1=Duel.GetMatchingGroup(s.swfilter,1-tp,LOCATION_MZONE,0,nil)
	local b0=g0:GetCount()>=2
	local b1=g1:GetCount()>=2
	if not b0 and not b1 then return end
	local op
	if b0 and b1 then
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))+1
	else
		op=b0 and 1 or 2
	end
	local g
	if op==1 then g=g0 else g=g1 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local sg=g:Select(tp,2,2,nil)
	if sg:GetCount()<2 then return end
	Duel.HintSelection(sg)
	Duel.SwapSequence(sg:GetFirst(),sg:GetNext())
	--自己场上的怪兽攻击力上升800
	local ag=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	local ac=ag:GetFirst()
	while ac do
		local e3=Effect.CreateEffect(ac)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_UPDATE_ATTACK)
		e3:SetValue(800)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		ac:RegisterEffect(e3)
		ac=ag:GetNext()
	end
	--交换本身也是移动。补发一次带标记的移动事件，供本系列识别交换造成的移动
	Duel.RaiseEvent(sg,EVENT_MOVE,nil,REASON_EFFECT,tp,0,41690045)
	if ch>1 then
		local p=Duel.GetChainInfo(ch-1,CHAININFO_TRIGGERING_PLAYER)
		local tg=Duel.GetChainInfo(ch-1,CHAININFO_TARGET_CARDS)
		if p==1-tp and tg and tg:IsExists(Card.IsSetCard,1,nil,0xe9c) then
			Duel.NegateEffect(ch-1)
		end
	end
end
