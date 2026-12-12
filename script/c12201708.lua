--地下偶像 珂尔兹
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,12202806)
	c:EnableReviveLimit()
	--①：这张卡在手卡存在的场合，从卡组把1张「地下偶像」卡送去墓地才能发动，把这张卡当作永续陷阱卡放置
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	--②：这张卡是当作永续陷阱卡使用的场合可以发动，把这张卡仪式召唤（2速，不限阶段）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_RELEASE+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.roncon)
	e2:SetTarget(s.rontg)
	e2:SetOperation(s.ronop)
	c:RegisterEffect(e2)
end
--①
function s.costfilter(c)
	return c:IsSetCard(0xa05) and not c:IsCode(id) and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
		c:RegisterEffect(e1)
	end
end
--②
function s.roncon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetType()==TYPE_TRAP+TYPE_CONTINUOUS
end
function s.gravefilter(c)
	return c:IsRace(RACE_ROCK) and c:IsAbleToRemove()
end
--主要怪兽区的怪兽（额外怪兽区序列 5/6 不算：解放它腾不出主要怪兽区的格子）
function s.mainmon(c)
	return c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5
end
--主要怪兽区是否还有空格
function s.mainfree(tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
--能否仪式召唤：主要怪兽区满时，素材池里必须有主要怪兽区的怪兽（解放后腾出格子）
function s.canritual(tp,c,mg)
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,id,0xa05,TYPE_MONSTER+TYPE_RITUAL,
		c:GetTextAttack(),c:GetTextDefense(),c:GetLevel(),c:GetRace(),c:GetAttribute(),
		POS_FACEUP,tp,SUMMON_TYPE_RITUAL) then return false end
	if s.mainfree(tp) then return true end
	if not mg then return false end
	return mg:IsExists(s.mainmon,1,nil)
end
--素材池：手卡·场上的怪兽经引擎的 IsCanBeRitualMaterial 过滤（不可解放等由引擎排除），
--再加上墓地岩石族（作为解放的代替除外）
function s.getmat(tp,c)
	local mg=Duel.GetRitualMaterial(tp):Filter(Card.IsCanBeRitualMaterial,c,c)
	mg:RemoveCard(c)
	mg:Merge(Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gravefilter),tp,LOCATION_GRAVE,0,nil))
	return mg
end
--素材子集的合法性：等级合计在 4 星以上；主要怪兽区满时还必须含主要怪兽区的怪兽
--放进 SelectSubGroup 的 filter 后，玩家选到不合法的组合会被打回重选
function s.ritcheck(g,tp,c,lv,needfield)
	if needfield and not g:IsExists(s.mainmon,1,nil) then return false end
	return aux.RitualCheck(g,tp,c,lv,"Greater")
end
--发动可行性：素材合计等级≥4；主要怪兽区满时要求素材池含主要怪兽区的怪兽
function s.haslegalmat(mg,tp,c)
	local needfield=not s.mainfree(tp)
	if needfield and not mg:IsExists(s.mainmon,1,nil) then return false end
	local sum=0
	for tc in aux.Next(mg) do
		sum=sum+tc:GetLevel()
		if sum>=4 then return true end
	end
	return false
end
function s.rontg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local mg=s.getmat(tp,c)
		if not s.canritual(tp,c,mg) then return false end
		return s.haslegalmat(mg,tp,c)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.trapfilter(c)
	return c:IsSetCard(0xa05) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end
function s.ronop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_SZONE) then return end
	--若此时已不能把这张卡仪式召唤（如被「次元障壁」宣言仪式），则整个处理不进行，素材也不解放
	local mg=s.getmat(tp,c)
	if not s.canritual(tp,c,mg) then return end
	if mg:GetCount()==0 then return end
	local needfield=not s.mainfree(tp)
	--条件都满足时必须把这张卡仪式召唤：素材选择可取消，但取消后重新要求选，不会无事发生
	local mat=nil
	aux.GCheckAdditional=aux.RitualCheckAdditional(c,4,"Greater")
	while not mat do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		mat=mg:SelectSubGroup(tp,s.ritcheck,true,1,4,tp,c,4,needfield)
	end
	aux.GCheckAdditional=nil
	c:SetMaterial(mat)
	local mat2=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	mat:Sub(mat2)
	Duel.ReleaseRitualMaterial(mat)
	if mat2:GetCount()>0 then
		Duel.Remove(mat2,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
	end
	Duel.BreakEffect()
	if Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)~=0 then
		c:CompleteProcedure()
		local g=Duel.GetMatchingGroup(s.trapfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		if g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.BreakEffect()
			local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
			if ft>2 then ft=2 end
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
			local sg=g:Select(tp,1,ft,nil)
			for tc in aux.Next(sg) do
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
	end
end