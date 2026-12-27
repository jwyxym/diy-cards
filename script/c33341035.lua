--宛如流星 弗斯弗拉姆与SAKURA
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,33341000)
	--连接召唤：包含有「流星骑士团团长 SAKURA」的卡名记述的怪兽的效果怪兽3只以上
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),3,nil,s.lcheck)
	c:EnableReviveLimit()
	--①：自己·对方回合，把自己场上的魔法·陷阱卡全部送去墓地才能发动。从自己·对方的墓地·除外状态把2只怪兽当作永续魔法卡在自己的魔法·陷阱区域表侧放置
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--②：这张卡被送去墓地的场合才能发动。这个回合只有1次，自己把风属性·战士族怪兽特殊召唤的场合，卡组最上面的卡和墓地的1只「宛如流星 弗斯弗拉姆与SAKURA」当作永续魔法卡在自己的魔法·陷阱区域表侧放置
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+100)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end
function s.lcheck(g,lc)
	return g:IsExists(aux.IsCodeListed,1,nil,33341000)
end
--①
function s.costfilter(c,tp)
	return c:IsControler(tp) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost()
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_SZONE,0,1,nil,tp) end
	local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_SZONE,0,nil,tp)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.gyfilter(c)
	return c:IsType(TYPE_MONSTER) and not c:IsForbidden()
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local free=Duel.GetLocationCount(tp,LOCATION_SZONE)
		local costct=Duel.GetMatchingGroupCount(s.costfilter,tp,LOCATION_SZONE,0,nil,tp)
		return free+costct>=2
			and Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,2,nil)
	end
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<2 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,2,2,nil)
	if g:GetCount()<2 then return end
	local list={}
	for tc in aux.Next(g) do list[#list+1]=tc end
	for i=1,#list do
		local tc=list[i]
		if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
			tc:RegisterEffect(e1)
		end
	end
end
--②
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetOperation(s.watchop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.spfilter(c,tp)
	return c:IsControler(tp) and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WARRIOR)
end
function s.gyfilter2(c)
	return c:IsCode(id)
end
function s.watchop(e,tp,eg,ep,ev,re,r,rp)
	if not eg:IsExists(s.spfilter,1,nil,tp) then return end
	--这个回合只有1次
	e:Reset()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<2 then return end
	local c=e:GetHandler()
	--卡组最上面的卡
	local dtc=Duel.GetDecktopGroup(tp,1):GetFirst()
	--墓地的1只「宛如流星 弗斯弗拉姆与SAKURA」
	local gyc=nil
	local g=Duel.GetMatchingGroup(s.gyfilter2,tp,LOCATION_GRAVE,0,nil)
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local sg=g:Select(tp,1,1,nil)
		gyc=sg:GetFirst()
	end
	local list={}
	if dtc then list[#list+1]=dtc end
	if gyc then list[#list+1]=gyc end
	for i=1,#list do
		local tc=list[i]
		if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
			local e1=Effect.CreateEffect(c)
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
			tc:RegisterEffect(e1)
		end
	end
end
