--命契之丝·侍从
local s,id,o=GetID()
function s.initial_effect(c)
	--① 丢弃这张卡，从墓地·除外状态将2张「命契之丝」卡加入手卡
	--没有连接怪兽时：自己回合主要阶段发动的一速起动效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+1000)
	e1:SetCondition(s.actcon1)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--场上有连接怪兽的场合：变成二速，对方回合也能发动
	local e1b=Effect.CreateEffect(c)
	e1b:SetDescription(aux.Stringid(id,0))
	e1b:SetCategory(CATEGORY_TOHAND)
	e1b:SetType(EFFECT_TYPE_QUICK_O)
	e1b:SetCode(EVENT_FREE_CHAIN)
	e1b:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1b:SetRange(LOCATION_HAND)
	e1b:SetCountLimit(1,id+1000)
	e1b:SetCondition(s.actcon2)
	e1b:SetCost(s.thcost)
	e1b:SetTarget(s.thtg)
	e1b:SetOperation(s.thop)
	c:RegisterEffect(e1b)
	--② 怪兽区域的这张卡向其他的怪兽区域移动的场合
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_MOVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+2000)
	e2:SetCondition(s.mvcon)
	e2:SetOperation(s.mvop)
	c:RegisterEffect(e2)
	--③ 除外墓地的这张卡才能发动，从卡组将1只「命契之丝」怪兽特殊召唤（决斗中1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCost(s.gycost)
	e3:SetCondition(s.gycon)
	e3:SetTarget(s.gytg)
	e3:SetOperation(s.gyop)
	c:RegisterEffect(e3)
end
--「命契之丝」怪兽②效果的适用计数
function s.count(tp)
	Duel.RegisterFlagEffect(tp,41699990,RESET_PHASE+PHASE_END,0,1)
end
--这张卡是否在连接怪兽所连接的区域
function s.islinked(tc)
	local seq=tc:GetSequence()
	local cp=tc:GetControler()
	if seq>4 then return false end
	local g=Duel.GetMatchingGroup(Card.IsType,cp,LOCATION_MZONE,LOCATION_MZONE,nil,TYPE_LINK)
	local lc=g:GetFirst()
	while lc do
		if lc:IsFaceup() and bit.band(lc:GetLinkedZone(cp),bit.lshift(1,seq))~=0 then return true end
		lc=g:GetNext()
	end
	return false
end
--再进行1次连接召唤
function s.linkagain(tp)
	if not Duel.IsExistingMatchingCard(Card.IsLinkSummonable,tp,LOCATION_EXTRA,0,1,nil,nil) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.GetMatchingGroup(Card.IsLinkSummonable,tp,LOCATION_EXTRA,0,nil,nil)
	local sc=g:Select(tp,1,1,nil):GetFirst()
	if sc then Duel.LinkSummon(tp,sc,nil) end
end
--①
--没有连接怪兽：只能在自己回合的主要阶段作为一速效果发动
function s.actcon1(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetTurnPlayer()~=tp then return false end
	local ph=Duel.GetCurrentPhase()
	if ph~=PHASE_MAIN1 and ph~=PHASE_MAIN2 then return false end
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,TYPE_LINK)
end
--场上有连接怪兽：二速，对方回合也能发动
function s.actcon2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,TYPE_LINK)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end
function s.thfilter(c)
	return c:IsSetCard(0xe9c) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,2,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
--②
function s.mvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if ev==41690045 then return c:IsLocation(LOCATION_MZONE) end
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsLocation(LOCATION_MZONE)
		and (c:GetPreviousSequence()~=c:GetSequence() or c:GetPreviousControler()~=c:GetControler())
end
function s.rellimit(e,c)
	return c~=nil and c:IsSetCard(0xe9c) and c:IsControler(e:GetHandlerPlayer())
end
function s.indtg(e,c)
	return c:IsSetCard(0xe9c) and c:IsControler(e:GetHandlerPlayer())
end
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetTarget(s.rellimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetTargetRange(LOCATION_ONFIELD,0)
	e2:SetTarget(s.indtg)
	e2:SetValue(aux.indoval)
	e2:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e2,tp)
	s.count(tp)
	if s.islinked(c) then s.linkagain(tp) end
end
--③
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,id+3000)>0 then return false end
	--自己场上的怪兽数量、连接标记数量各自都在1以下
	if Duel.GetMatchingGroupCount(Card.IsType,tp,LOCATION_MZONE,0,nil,TYPE_MONSTER)>1 then return false end
	local m=0
	local g=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_MZONE,0,nil,TYPE_LINK)
	local tc=g:GetFirst()
	while tc do
		m=m+tc:GetLink()
		tc=g:GetNext()
	end
	return m<=1
end
function s.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.gy3filter(c,e,tp)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.gycon(e,tp,eg,ep,ev,re,r,rp)
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.gy3filter,tp,LOCATION_DECK,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,id+3000)>0 then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.gy3filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()<=0 then return end
	if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		Duel.RegisterFlagEffect(tp,id+3000,0,0,1)
	end
end
