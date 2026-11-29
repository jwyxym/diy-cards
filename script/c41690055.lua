--命契之丝的主仆
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,s.matfilter,2,2)
	--① 这张卡特殊召唤的场合，以场上2只怪兽为对象，交换位置或控制权
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(s.swtg)
	e1:SetOperation(s.swop)
	c:RegisterEffect(e1)
	--② 有怪兽向这张卡所连接区的怪兽区域移动的场合
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_MOVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.mvcon)
	e2:SetTarget(s.l2tg)
	e2:SetOperation(s.l2op)
	c:RegisterEffect(e2)
end
function s.matfilter(c)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER)
end
function s.count(tp)
	Duel.RegisterFlagEffect(tp,41699990,RESET_PHASE+PHASE_END,0,1)
end
--①
function s.swtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) end
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,2,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,2,2,nil)
	--标记取对象时的怪兽：离场后再登场的同名卡不是同一个对象
	local tg=g:GetFirst()
	while tg do
		tg:RegisterFlagEffect(id+5000,RESET_EVENT+RESETS_STANDARD,0,1)
		tg=g:GetNext()
	end
end
--仍是同一个取对象怪兽（未离场再登场）
function s.swf(c,idv)
	return c:GetFlagEffect(idv)>0 and c:IsLocation(LOCATION_MZONE)
end
--持有者相同则交换位置，不同则交换控制权
function s.swop(e,tp,eg,ep,ev,re,r,rp)
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not tg then return end
	local sg=tg:Filter(Card.IsRelateToEffect,nil,e):Filter(s.swf,nil,id+5000)
	if sg:GetCount()<2 then return end
	local tc1=sg:GetFirst()
	local tc2=sg:GetNext()
	Duel.HintSelection(sg)
	if tc1:GetOwner()==tc2:GetOwner() then
		--只能交换同一控制者主要怪兽区域的位置
		if tc1:GetSequence()<5 and tc2:GetSequence()<5 and tc1:GetControler()==tc2:GetControler() then
			Duel.SwapSequence(tc1,tc2)
		end
	else
		local p1,p2=tc1:GetControler(),tc2:GetControler()
		if p1~=p2 and Duel.GetLocationCount(p1,LOCATION_MZONE)>0 and Duel.GetLocationCount(p2,LOCATION_MZONE)>0 then
			Duel.GetControl(tc1,p2)
			if tc2:IsLocation(LOCATION_MZONE) then Duel.GetControl(tc2,p1) end
		end
	end
end
--②
function s.mvfilter(tc,ec,sw)
	if not tc:IsLocation(LOCATION_MZONE) then return false end
	--必须是场上怪兽区域的移动（特召等从其它区域进场不算）
	if not sw and (not tc:IsPreviousLocation(LOCATION_MZONE)
		or (tc:GetPreviousSequence()==tc:GetSequence() and tc:GetPreviousControler()==tc:GetControler())) then
		return false
	end
	return bit.band(ec:GetLinkedZone(tc:GetControler()),bit.lshift(1,tc:GetSequence()))~=0
end
function s.mvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return eg:IsExists(s.mvfilter,1,c,c,ev==41690045)
end
function s.l2filter(c,e,tp)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_LINK)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_LINK,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
--这张卡回到额外卡组后会腾出额外怪兽区域，判定时要把自身算进去
function s.exopen(e)
	local tp=e:GetHandlerPlayer()
	local c=e:GetHandler()
	return Duel.CheckLocation(tp,LOCATION_MZONE,5) or Duel.CheckLocation(tp,LOCATION_MZONE,6)
		or (c:IsLocation(LOCATION_MZONE) and c:GetSequence()>4)
end
function s.dspfilter(c,e,tp)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.l2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.exopen(e) and Duel.IsExistingMatchingCard(s.l2filter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.l2op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.GetMatchingGroup(s.l2filter,tp,LOCATION_EXTRA,0,nil,e,tp)
	local sc=g:Select(tp,1,1,nil):GetFirst()
	if not sc then return end
	sc:SetMaterial(nil)
	if Duel.SpecialSummon(sc,SUMMON_TYPE_LINK,tp,tp,false,false,POS_FACEUP)~=0 then
		sc:CompleteProcedure()
	end
	s.count(tp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.dspfilter,tp,LOCATION_DECK,0,1,nil,e,tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=Duel.SelectMatchingCard(tp,s.dspfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=sg:GetFirst()
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
