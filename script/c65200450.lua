--饕餮魔咒
local s,id=GetID()
local COUNTER_EARTH=0xa34
function s.initial_effect(c)
	aux.AddCodeList(c,65200400)
	--① 含自己场上1只恶魔族暗属性怪兽的2只怪兽回到卡组，从额外特召记述怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id*10+1)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetTarget(s.tdtg)
	e1:SetOperation(s.tdop)
	c:RegisterEffect(e1)
	--② 除外墓地的这张卡+1只记述怪兽，从卡组表侧放置召唤仆从并放置指示物
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id*10+2)
	e2:SetCost(s.bncost)
	e2:SetTarget(s.pltg)
	e2:SetOperation(s.plop)
	c:RegisterEffect(e2)
end
function s.darkfiend(c)
	return c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.darkfiend,tp,LOCATION_MZONE,0,1,nil)
			and Duel.GetMatchingGroupCount(nil,tp,LOCATION_MZONE,LOCATION_MZONE,nil)>=2
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g1=Duel.SelectMatchingCard(tp,s.darkfiend,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g1:GetFirst()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g2=Duel.SelectMatchingCard(tp,function(c) return c~=tc end,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	g1:Merge(g2)
	g1:KeepAlive()
	e:SetLabelObject(g1)
	Duel.SetTargetCard(g1)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g1,#g1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local tg=e:GetLabelObject()
	if not tg then return end
	local sum=0
	local ok=true
	for tc in aux.Next(tg) do
		if tc:IsRelateToEffect(e) then
			sum=sum+tc:GetLevel()
		else
			ok=false
		end
	end
	if not ok or #tg<2 then
		tg:DeleteGroup()
		return
	end
	local send=Group.CreateGroup()
	for tc in aux.Next(tg) do send:AddCard(tc) end
	Duel.SendtoDeck(send,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	tg:DeleteGroup()
	Duel.BreakEffect()
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_EXTRA,0,nil,e,tp,sum)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,1,nil)
	if #sg>0 then
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
local LISTED_CODES={65200405,65200410,65200430,65200435,65200425,65200420}
function s.tdfilter(c,e,tp,lv)
	if c:GetLevel()<=0 or c:GetLevel()>lv then return false end
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return false end
	if aux.IsCodeListed(c,65200400) then return true end
	for _,code in ipairs(LISTED_CODES) do
		if c:IsCode(code) or c:GetOriginalCode()==code then return true end
	end
	return false
end
function s.bnfilter(c)
	return (c:IsCode(65200400) or aux.IsCodeListed(c,65200400))
		and c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
function s.bncost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsLocation(LOCATION_GRAVE)
			and Duel.IsExistingMatchingCard(s.bnfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,c)
	end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
	local g=Duel.SelectMatchingCard(tp,s.bnfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,c)
	if #g>0 then
		local tc=g:GetFirst()
		e:SetLabel(tc:GetLevel())
		Duel.Remove(tc,POS_FACEUP,REASON_COST)
	else
		e:SetLabel(0)
	end
end
function s.plfilter(c)
	return c:IsCode(65200455)
end
function s.pltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.plfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.plop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.SelectMatchingCard(tp,s.plfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g==0 then return end
	local tc=g:GetFirst()
	local lv=e:GetLabel() or 0
	if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) and lv>0 then
		tc:AddCounter(COUNTER_EARTH,lv)
	end
	Duel.ShuffleDeck(tp)
end
