--命契之丝·舞羽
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
	--① 这张卡特殊召唤的场合，以场上1只怪兽为对象，那张卡回到卡组·额外卡组
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	--② 有怪兽在这张卡所连接区的怪兽区域特殊召唤的场合
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON+CATEGORY_CONTROL)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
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
--①
function s.tgfilter(c,tc)
	return c~=tc and c:IsLocation(LOCATION_MZONE) and (c:IsAbleToDeck() or c:IsAbleToExtra())
end
function s.emzfilter(c,e,tp,code)
	return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc,c) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,c)
	--标记取对象时的这只怪兽：离场后再登场的同名卡不是同一个对象
	local tg=g:GetFirst()
	while tg do
		tg:RegisterFlagEffect(id+5000,RESET_EVENT+RESETS_STANDARD,0,1)
		tg=g:GetNext()
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_EXTRA)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:GetFlagEffect(id+5000)>0 then
		local op=tc:GetOwner()
		local code=tc:GetCode()
		if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_EXTRA) then
			local zone=0
			if Duel.CheckLocation(op,LOCATION_MZONE,5) then zone=zone+0x20 end
			if Duel.CheckLocation(op,LOCATION_MZONE,6) then zone=zone+0x40 end
			if zone~=0 and Duel.IsExistingMatchingCard(s.emzfilter,op,LOCATION_EXTRA,0,1,nil,e,op,code)
				and Duel.SelectYesNo(op,aux.Stringid(id,1)) then
				Duel.Hint(HINT_SELECTMSG,op,HINTMSG_SPSUMMON)
				local g=Duel.SelectMatchingCard(op,s.emzfilter,op,LOCATION_EXTRA,0,1,1,nil,e,op,code)
				if g:GetCount()>0 then Duel.SpecialSummon(g,0,op,op,false,false,POS_FACEUP,zone) end
			end
		end
	end
end
--②
--特殊召唤到这张卡所连接区的怪兽
function s.spfilter(tc,ec)
	if not tc:IsLocation(LOCATION_MZONE) or tc==ec then return false end
	return bit.band(ec:GetLinkedZone(tc:GetControler()),bit.lshift(1,tc:GetSequence()))~=0
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return eg:IsExists(s.spfilter,1,nil,c)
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
	if not Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
	local sg=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
	local tc=sg:GetFirst()
	if tc then Duel.GetControl(tc,tp) end
end
