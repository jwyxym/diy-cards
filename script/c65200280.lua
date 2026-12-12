--古旧天眼·比芭提
local s,id,o=GetID()
local ARUS_CODE=65200270
--「天眼深渊」的卡号：知道后填进来；0 表示暂时只认不死族仪式怪兽
local SKY_CODE=65200320
local ATK_RATE=1 -- 上升解放怪兽的攻击力合计

function s.initial_effect(c)
	aux.AddCodeList(c,ARUS_CODE,SKY_CODE)
	c:EnableReviveLimit()
	--①：手卡，把自己手卡·场上等级合计3以上的最多2只怪兽解放，当作仪式召唤特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_RELEASE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--②：仪式召唤成功时
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.thcon1)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	--②：攻击力与原本攻击力不同的自己·对方的主要阶段
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetCountLimit(1,id+1)
	e3:SetCondition(s.thcon2)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	--③：场上有「枯渴的魔神·阿尔珥斯」时攻守+800
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetCondition(s.arcon)
	e4:SetValue(800)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e5)
end
------------------------------------------------------------
-- ①
------------------------------------------------------------
function s.relfilter(c,ec)
	return c:IsType(TYPE_MONSTER) and c~=ec
end
--等级合计3以上（最多2只，由 CheckSubGroup/SelectSubGroup 的数量限制保证）
function s.relcheck(g)
	return g:GetSum(Card.GetLevel)>=3
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.relfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,e:GetHandler())
	if chk==0 then return g:CheckSubGroup(s.relcheck,1,2) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local sg=g:SelectSubGroup(tp,s.relcheck,true,1,2,nil)
	if not sg then return false end
	e:SetLabel(sg:GetSum(Card.GetAttack))
	Duel.Release(sg,REASON_COST)
	return true
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_HAND) then return end
	if Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)==0 then return end
	c:CompleteProcedure()
	local sum=e:GetLabel()
	if sum and sum>0 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(sum*ATK_RATE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
------------------------------------------------------------
-- ②
------------------------------------------------------------
function s.thcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
function s.thcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return Duel.IsMainPhase() and c:GetAttack()~=c:GetBaseAttack()
end
function s.arusfilter(c)
	return c:IsFaceup() and c:IsCode(ARUS_CODE)
end
function s.arusIn(tp)
	return Duel.IsExistingMatchingCard(s.arusfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
end
--通常选牌范围：「天眼深渊」或不死族仪式怪兽
function s.thfilter(c)
	if SKY_CODE~=0 and c:IsCode(SKY_CODE) then return true end
	return c:IsType(TYPE_RITUAL) and c:IsRace(RACE_ZOMBIE)
end
--没有「阿尔珥斯」时只能选阿尔珥斯
function s.thfilter2(c)
	return c:IsCode(ARUS_CODE)
end
function s.tfilter(tp)
	if s.arusIn(tp) then return s.thfilter end
	return s.thfilter2
end
function s.gyfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_ZOMBIE)
end
function s.grave4(tp)
	local g=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil)
	return g:GetClassCount(Card.GetCode)>=4
end
--「天眼深渊」卡（未填卡号时为空）
function s.skyfilter(c)
	return SKY_CODE~=0 and c:IsCode(SKY_CODE)
end
function s.ritualfilter(c)
	return c:IsType(TYPE_RITUAL) and c:IsRace(RACE_ZOMBIE)
end
function s.can2(tp)
	if not s.grave4(tp) or not s.arusIn(tp) then return false end
	if SKY_CODE==0 then return false end
	local g1=Duel.GetMatchingGroup(s.skyfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	local g2=Duel.GetMatchingGroup(s.ritualfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	return g1:GetCount()>0 and g2:GetCount()>0
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local f=s.tfilter(tp)
		return Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	if s.can2(tp) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local a=Duel.SelectMatchingCard(tp,s.skyfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil):GetFirst()
		if not a then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local b=Duel.SelectMatchingCard(tp,s.ritualfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil):GetFirst()
		if not b then return end
		local sg=Group.CreateGroup()
		sg:AddCard(a)
		sg:AddCard(b)
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,sg)
	else
		local f=s.tfilter(tp)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		if g:GetCount()==0 then return end
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
------------------------------------------------------------
-- ③
------------------------------------------------------------
function s.arcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.arusfilter,tp,LOCATION_MZONE,0,1,nil)
end
