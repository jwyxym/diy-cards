--魂歌复式·应答
local s,id,o=GetID()
function s.initial_effect(c)
	--① 以场上1只连接怪兽为对象（对方不能对应这个效果的发动把连接怪兽的效果发动）。那张卡向持有者相同纵列的主要怪兽区域移动，不能移动则破坏。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	--② 这张卡召唤·特殊召唤的场合，从卡组把1张「命契之丝」卡送去墓地，以包含自己场上的卡的场上最多2张卡为对象发动。那些卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.dscost)
	e2:SetTarget(s.dstg)
	e2:SetOperation(s.dsop)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id)
	e3:SetCost(s.dscost)
	e3:SetTarget(s.dstg)
	e3:SetOperation(s.dsop)
	c:RegisterEffect(e3)
end
--控制者视角的纵列：主要怪兽区0~4，EX区5→1、6→3
function s.localcol(tc)
	local seq=tc:GetSequence()
	if seq>=0 and seq<=4 then return seq end
	if seq==5 then return 1 end
	if seq==6 then return 3 end
	return -1
end
--向同一纵列的主要怪兽区域移动，不能移动则破坏
function s.mvsame(tc)
	local cp=tc:GetControler()
	if tc:GetSequence()<5 then
		Duel.Destroy(tc,REASON_EFFECT)
		return
	end
	local col=s.localcol(tc)
	if col>=0 and col<=4 and Duel.CheckLocation(cp,LOCATION_MZONE,col) then
		Duel.MoveSequence(tc,col)
	else
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
--取对象时的标记（离场后再登场的同名卡不是同一个对象）
function s.mark(g)
	local tg=g:GetFirst()
	while tg do
		tg:RegisterFlagEffect(id+5000,RESET_EVENT+RESETS_STANDARD,0,1)
		tg=g:GetNext()
	end
end
function s.mkfilter(c,idv)
	return c:GetFlagEffect(idv)>0
end
--①
function s.tgfilter(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsType(TYPE_LINK) and c:IsFaceup()
end
--对方不能对应这个效果的发动把连接怪兽的效果发动
function s.chlimit1(re,rp,tp)
	if rp==tp then return true end
	if not re:IsActiveType(TYPE_MONSTER) then return true end
	local h=re:GetHandler()
	return h==nil or not h:IsType(TYPE_LINK)
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return s.tgfilter(chkc) end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
			and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	s.mark(g)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	Duel.SetChainLimit(s.chlimit1)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:GetFlagEffect(id+5000)>0 and tc:IsLocation(LOCATION_MZONE) then
		s.mvsame(tc)
	end
	if not c:IsRelateToEffect(e) then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
--②
function s.gyfilter(c)
	return c:IsSetCard(0xe9c) and c:IsAbleToGrave()
end
--作为对象的连接怪兽不能对应这个效果的发动把效果发动
function s.chlimit2(re,rp,tp)
	if rp==tp then return true end
	if not re:IsActiveType(TYPE_MONSTER) then return true end
	local h=re:GetHandler()
	if h==nil or not h:IsType(TYPE_LINK) then return true end
	local g=s.lockg
	if not g then return true end
	local tc=g:GetFirst()
	while tc do
		if tc==h then return false end
		tc=g:GetNext()
	end
	return true
end
--cost：从卡组把1张「命契之丝」卡送去墓地（不能支付则不能发动）
function s.dscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.dstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) end
	if chk==0 then
		return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,0,1,nil)
	end
	--必须先选自己场上的1张
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g1=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,1,nil)
	--再选最多1张（双方场上）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g2=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,0,1,nil)
	local lock=Group.CreateGroup()
	lock:Merge(g1)
	lock:Merge(g2)
	s.lockg=lock
	s.mark(lock)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,lock,lock:GetCount(),0,0)
	Duel.SetChainLimit(s.chlimit2)
end
function s.dsop(e,tp,eg,ep,ev,re,r,rp)
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not tg then return end
	local sg=tg:Filter(Card.IsRelateToEffect,nil,e):Filter(s.mkfilter,nil,id+5000)
	if sg:GetCount()>0 then Duel.Destroy(sg,REASON_EFFECT) end
end
