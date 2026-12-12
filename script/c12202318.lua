--地下偶像组合 帕菈基尼西斯
local s,id,o=GetID()
function s.ritfilter(c)
	return c:IsSetCard(0xa05) and c:GetOriginalType()&TYPE_RITUAL~=0
end
function s.initial_effect(c)
	--融合素材：「地下偶像」仪式怪兽1只＋岩石族怪兽1只以上
	c:EnableReviveLimit()
	aux.AddFusionProcMixRep(c,false,true,aux.FilterBoolFunction(Card.IsRace,RACE_ROCK),1,99,s.ritfilter)
	--①：融合召唤的这张卡可以作出最多有素材数量次的攻击
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	--②：1回合1次，怪兽的效果发动时，把自己场上1张岩石族怪兽卡送去墓地，那个效果无效并破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.cost)
	e2:SetTarget(s.tg)
	e2:SetOperation(s.op)
	c:RegisterEffect(e2)
	--③：融合召唤的这张卡从场上离开的场合，把最多有素材数量的「地下偶像」怪兽当作永续陷阱卡放置
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOFIELD)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	--只在墓地・除外状态适用（融合怪兽不覆盖手卡与额外卡组的落点）
	e3:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.lvcon)
	e3:SetTarget(s.lvtg)
	e3:SetOperation(s.lvop)
	c:RegisterEffect(e3)
end
--①
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsSummonType(SUMMON_TYPE_FUSION) then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EXTRA_ATTACK)
	e1:SetValue(c:GetMaterialCount()-1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
end
--②
--代价：自己场上任意区域表侧表示的岩石族怪兽卡
--被当作怪兽使用的魔法·陷阱卡不算怪兽卡：原本种类必须含怪兽
--怪兽区看当前种族；其他区域看原本种族
--灵摆区域的灵摆卡不能送墓，排除；次元环境等无法送墓时由 IsAbleToGraveAsCost 排除
function s.costfilter(c)
	if not c:IsFaceup() then return false end
	if c:GetOriginalType()&TYPE_MONSTER==0 then return false end
	if c:IsLocation(LOCATION_PZONE) and c:GetOriginalType()&TYPE_PENDULUM~=0 then return false end
	local rock
	if c:IsLocation(LOCATION_MZONE) then
		rock=c:IsRace(RACE_ROCK)
	else
		rock=c:GetOriginalRace()==RACE_ROCK
	end
	if not rock then return false end
	return c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_MZONE+LOCATION_SZONE+LOCATION_PZONE+LOCATION_FZONE,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_MZONE+LOCATION_SZONE+LOCATION_PZONE+LOCATION_FZONE,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return re:IsActiveType(TYPE_MONSTER) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateEffect(ev)~=0 then
		local tc=re:GetHandler()
		if tc:IsRelateToEffect(re) and tc:IsDestructable() then
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
--③
function s.lvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsPreviousLocation(LOCATION_MZONE) then return false end
	if not c:IsSummonType(SUMMON_TYPE_FUSION) then return false end
	--里侧除外不生效
	if c:IsLocation(LOCATION_REMOVED) and c:IsFacedown() then return false end
	return c:GetMaterialCount()>0
end
function s.lvfilter(c)
	return c:IsSetCard(0xa05) and c:GetOriginalType()&TYPE_MONSTER~=0 and not c:IsForbidden()
end
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return false end
		return Duel.IsExistingMatchingCard(s.lvfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOFIELD,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local n=c:GetMaterialCount()
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.lvfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if n<=0 or mg:GetCount()==0 then return end
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if n>ft then n=ft end
	if n>mg:GetCount() then n=mg:GetCount() end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g=mg:Select(tp,1,n,nil)
	for tc in aux.Next(g) do
		if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
			local e1=Effect.CreateEffect(c)
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
			tc:RegisterEffect(e1)
		end
	end
end