--龙洄之歌
local s,id,o=GetID()
function s.initial_effect(c)
	--①：先仪式召唤1只「龙洄」仪式怪兽，再让自己手卡·墓地·除外状态属性互不相同的5只怪兽回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rtg)
	e1:SetOperation(s.rop)
	c:RegisterEffect(e1)
	--②：这张卡在墓地存在，双方准备阶段，这张卡和墓地·除外状态的1只「龙洄」怪兽回到手卡，自己回复那只怪兽攻击力数值的基本分。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.bcon)
	e2:SetTarget(s.btg)
	e2:SetOperation(s.bop)
	c:RegisterEffect(e2)
end
--========== ① 仪式召唤 ==========
--可以作为「回到卡组」对象的自己的怪兽（手卡·墓地·表侧除外）
function s.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
		and (c:IsLocation(LOCATION_HAND+LOCATION_GRAVE) or c:IsFaceup())
end
--自己手卡·墓地·除外状态、属性不在 attrs 里的怪兽数量（属性互不相同的可用数量）
function s.attrcount(tp,attrs)
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	local t={}
	local ct=0
	for tc in aux.Next(g) do
		local a=tc:GetAttribute()
		if not attrs[a] and not t[a] then
			t[a]=true
			ct=ct+1
		end
	end
	return ct
end
--可仪式召唤的「龙洄」仪式怪兽（手卡·墓地·表侧除外）
function s.ritfilter(c)
	return c:IsSetCard(0xe9b) and c:IsType(TYPE_RITUAL) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_HAND+LOCATION_GRAVE) or c:IsFaceup())
end
--属性不在 attrs 里的可回卡组怪兽（逐张点选时用）
function s.retfilter(c,attrs)
	return s.rmfilter(c) and not attrs[c:GetAttribute()]
end
--可以作为仪式召唤对象：除它自身属性外，5种属性的可回卡组怪兽都要存在
function s.canrit(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
		and s.attrcount(tp,{[c:GetAttribute()]=true})>=5
end
--“不受除以自身为对象的效果以外的发动的效果影响”
function s.imval(e,te)
	return te:IsActivated() and not te:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
end
--属性与仪式召唤的怪兽相同的自己场上「龙洄」怪兽（含被仪式召唤的那只）
function s.imtarget(e,co)
	return co:IsType(TYPE_MONSTER) and co:IsSetCard(0xe9b) and co:IsAttribute(e:GetLabel())
end
--“对方不能对应那些怪兽的效果把效果发动”
--必须看“正在被连锁的那一环”，而不是对方要发动的这一张卡
function s.acval(e,re,rp)
	if Duel.GetCurrentChain()==0 then return false end
	local te=Duel.GetChainInfo(0,CHAININFO_TRIGGERING_EFFECT)
	if not te then return false end
	local hc=te:GetHandler()
	if not hc then return false end
	return hc:IsType(TYPE_MONSTER) and hc:IsSetCard(0xe9b) and hc:IsAttribute(e:GetLabel())
end
--保护：与仪式召唤的怪兽属性相同的自己场上「龙洄」怪兽
function s.protect(e,tp,attr)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.imtarget)
	e1:SetValue(s.imval)
	e1:SetLabel(attr)
	Duel.RegisterEffect(e1,tp)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetTargetRange(0,1)
	e2:SetLabel(attr)
	e2:SetValue(s.acval)
	Duel.RegisterEffect(e2,tp)
end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		return mg:IsExists(s.canrit,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,5,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.rop(e,tp,eg,ep,ev,re,r,rp)
	--先仪式召唤
	local mg=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	mg=mg:Filter(s.canrit,nil,e,tp)
	if mg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=mg:Select(tp,1,1,nil):GetFirst()
	if not sc then return end
	if Duel.SpecialSummon(sc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)==0 then return end
	sc:CompleteProcedure()
	local attr=sc:GetAttribute()
	s.protect(e,tp,attr)
	--再逐张点选：点1张回1张，属性互不相同且与那只怪兽不同
	local attrs={[attr]=true}
	for i=1,5 do
		local g=Duel.GetMatchingGroup(s.retfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,nil,attrs)
		if g:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,3))
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if not tc then return end
		attrs[tc:GetAttribute()]=true
		if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
	end
end
--========== ② 回收·回复 ==========
function s.bcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE)
		and Duel.IsExistingMatchingCard(s.bffilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,c)
end
function s.bffilter(c,hc)
	return c~=hc and c:IsSetCard(0xe9b) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToHand()
end
function s.btg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.bffilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e:GetHandler()) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,0)
end
function s.bop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local g=Duel.GetMatchingGroup(s.bffilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,c)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local atk=tc:GetAttack()
	Duel.SendtoHand(Group.FromCards(c,tc),nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,Group.FromCards(c,tc))
	if atk>0 then
		Duel.Recover(tp,atk,REASON_EFFECT)
	end
end
