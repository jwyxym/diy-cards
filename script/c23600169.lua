--渊灾-缥骸
local s,id,o=GetID()
function s.initial_effect(c)
	--融合召唤手续：属性不同的海龙族怪兽×3
	c:EnableReviveLimit()
	aux.AddFusionProcFunRep(c,s.ffilter,3,true)

	--①：这张卡不会被战斗·效果破坏
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e2)

	--②：只要这张卡在怪兽区域存在，双方不能把场上的表侧表示的怪兽解放
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UNRELEASABLE_SUM)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(aux.TargetBoolFunction(Card.IsFaceup))
	e3:SetValue(1)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EFFECT_UNRELEASABLE_EFFECT)
	c:RegisterEffect(e5)

	--②：控制权不能变更
	local e6=e3:Clone()
	e6:SetCode(EFFECT_CANNOT_CHANGE_CONTROL)
	c:RegisterEffect(e6)

	--③：双方回合1次，以自己·对方墓地·除外1只怪兽为对象回卡组；让海龙族回去则可把场上1张卡送去墓地
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(id,0))
	e7:SetCategory(CATEGORY_TODECK+CATEGORY_TOGRAVE+CATEGORY_GRAVE_ACTION)
	e7:SetType(EFFECT_TYPE_QUICK_O)
	e7:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e7:SetCode(EVENT_FREE_CHAIN)
	e7:SetRange(LOCATION_MZONE)
	e7:SetHintTiming(0,TIMING_SUMMON+TIMING_SPSUMMON+TIMING_MAIN_END+TIMING_END_PHASE)
	e7:SetCountLimit(1)
	e7:SetTarget(s.tdtg)
	e7:SetOperation(s.tdop)
	c:RegisterEffect(e7)
end

--融合素材属性分配校验（支持单属性与多属性怪兽）
function s.attrcheck(g,fc,used,idx)
	if idx>#g then return true end
	local attr=g[idx]:GetFusionAttribute(fc)
	for i=0,6 do
		local b=1<<i
		if attr&b~=0 and used&b==0 then
			if s.attrcheck(g,fc,used|b,idx+1) then return true end
		end
	end
	return false
end

--融合素材过滤：属性不同的海龙族怪兽×3
function s.ffilter(c,fc,sub,mg,sg)
	if not c:IsRace(RACE_SEASERPENT) then return false end
	if not sg then return true end
	local g={c}
	for tc in aux.Next(sg) do
		if tc~=c then table.insert(g,tc) end
	end
	return s.attrcheck(g,fc,0,1)
end

--③效果：墓地·表侧除外怪兽过滤（排除里侧除外卡）
function s.tdfilter(c)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end

--③效果：Target
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.tdfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	if g:GetFirst():IsRace(RACE_SEASERPENT) then
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,0,PLAYER_ALL,LOCATION_ONFIELD)
	end
end

--③效果：Operation
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		local is_sea=tc:IsRace(RACE_SEASERPENT)
		if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
			and tc:IsLocation(LOCATION_DECK+LOCATION_EXTRA) and is_sea then
			local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
			if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
				local sg=g:Select(tp,1,1,nil)
				Duel.HintSelection(sg)
				Duel.BreakEffect()
				Duel.SendtoGrave(sg,REASON_EFFECT)
			end
		end
	end
end