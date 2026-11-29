--命契之丝·应召
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,s.matfilter,1,1)
	--连接召唤的回合不能作为连接素材
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e0:SetValue(s.lmlimit)
	c:RegisterEffect(e0)
	--① 这张卡特殊召唤的场合，以场上1只怪兽为对象，那张卡向同一纵列的主要怪兽区域移动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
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
function s.lmlimit(e)
	local tc=e:GetHandler()
	return tc:IsSummonType(SUMMON_TYPE_LINK) and tc:IsStatus(STATUS_SPSUMMON_TURN)
end
function s.count(tp)
	Duel.RegisterFlagEffect(tp,41699990,RESET_PHASE+PHASE_END,0,1)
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
--主要怪兽区的怪兽：同列只有它自己，必定无法移动 -> 破坏
--EX区的怪兽：退到同列主要怪兽区；该位置被占则破坏
function s.mvsame(tc)
	local cp=tc:GetControler()
	local function tohand()
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-cp,tc) end
	end
	if tc:GetSequence()<5 then
		tohand()
		return
	end
	local col=s.localcol(tc)
	if col>=0 and col<=4 and Duel.CheckLocation(cp,LOCATION_MZONE,col) then
		Duel.MoveSequence(tc,col)
	else
		tohand()
	end
end
--①
function s.tgfilter(c)
	return c:IsLocation(LOCATION_MZONE)
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	--标记取对象时的这只怪兽：离场后再登场的同名卡不是同一个对象
	local tg=g:GetFirst()
	while tg do
		tg:RegisterFlagEffect(id+5000,RESET_EVENT+RESETS_STANDARD,0,1)
		tg=g:GetNext()
	end
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:GetFlagEffect(id+5000)>0 and tc:IsLocation(LOCATION_MZONE) then
		s.mvsame(tc)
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
