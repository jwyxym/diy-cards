--龙洄之陷没·特瑞丝
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41670000)
	c:EnableReviveLimit()
	--这张卡不用「龙洄」卡的效果不能特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)
	--①：手卡的这张卡发动，除外合计2只地属性·龙族怪兽或者仪式怪兽，那些同名卡这个回合不能把效果发动，那之后可以抽那个数量-1张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	--②：自己的准备阶段，这张卡在除外状态存在的场合才能发动。这张卡加入手卡。下一个准备阶段，从手卡把1只「龙洄」仪式怪兽当作仪式召唤特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_REMOVED)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--③：怪兽区域的这张卡从场上离开的场合，从卡组·手卡·墓地·除外状态各最多1只这张卡以外的「龙洄」怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCountLimit(1,id+2)
	e3:SetCondition(s.lvcon)
	e3:SetOperation(s.lvop)
	c:RegisterEffect(e3)
end
function s.splimit(e,se,sp,st)
	return se~=nil and se:GetHandler()~=nil and se:GetHandler():IsSetCard(0xe9b)
end
--========== ① 除外 ==========
function s.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
		and ((c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_DRAGON)) or c:IsType(TYPE_RITUAL))
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_HAND+LOCATION_DECK,0,2,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_HAND+LOCATION_DECK)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local sg=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_HAND+LOCATION_DECK,0,2,2,nil)
	if sg:GetCount()<2 then return end
	local hct=sg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)
	Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	local og=Duel.GetOperatedGroup()
	if og:GetCount()==0 then return end
	--那些被除外的卡的同名卡这个回合不能把效果发动
	local codes={}
	for tc in aux.Next(og) do
		codes[tc:GetCode()]=true
	end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,1)
	e1:SetValue(function(ef,re,rp) return s.lockval(re,codes) end)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	--那之后：可以抽（从手卡除外的数量）张卡
	local ct=hct
	if ct<=0 then return end
	Duel.Draw(tp,ct,REASON_EFFECT)
end
function s.lockval(re,codes)
	local h=re:GetHandler()
	return h~=nil and codes[h:GetCode()]==true and not h:IsSetCard(0xe9b)
end
--========== ② 除外状态·回手＋下一轮同阶段仪召 ==========
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp
		and e:GetHandler():IsLocation(LOCATION_REMOVED) and e:GetHandler():IsFaceup()
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_REMOVED)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_REMOVED) then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	end
	--下一个准备阶段：把手卡的1只「龙洄」仪式怪兽当作仪式召唤特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetCountLimit(1)
	e1:SetLabel(Duel.GetTurnCount())
	e1:SetCondition(s.nextcon)
	e1:SetOperation(s.nextop)
	e1:SetReset(RESET_PHASE+PHASE_STANDBY,2)
	Duel.RegisterEffect(e1,tp)
end
function s.nextcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnCount()>=e:GetLabel()+1
end
function s.nextfilter(c)
	return c:IsSetCard(0xe9b) and c:IsType(TYPE_RITUAL) and c:IsType(TYPE_MONSTER)
end
function s.nextop(e,tp,eg,ep,ev,re,r,rp)
	e:Reset()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(s.nextfilter,tp,LOCATION_HAND,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,true,true,POS_FACEUP)>0 then
		tc:CompleteProcedure()
	end
end
--========== ③ 离场：四处各1只「龙洄」怪兽特殊召唤 ==========
function s.lvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP)
end
function s.ssfilter(c,e,tp)
	return c:IsSetCard(0xe9b) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_REMOVED)==false or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.zonecheck(g)
	local t={}
	for c in aux.Next(g) do
		local loc=c:GetLocation()
		if t[loc] then return false end
		t[loc]=true
	end
	return true
end
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	--四个区域的可特招怪兽放在同一个选择框里，选中的卡可再点掉重选
	local loc=LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED
	local g=Duel.GetMatchingGroup(s.ssfilter,tp,loc,0,nil,e,tp)
	if g:GetCount()==0 then return end
	local sg=nil
	for i=1,20 do
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,3))
		local cg=Duel.SelectMatchingCard(tp,s.ssfilter,tp,loc,0,1,4,nil,e,tp)
		if cg:GetCount()==0 then return end
		if s.zonecheck(cg) then
			sg=cg
			break
		end
	end
	if not sg then return end
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
