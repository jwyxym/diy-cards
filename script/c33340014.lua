--凿掘之鸦
local s,id,o=GetID()
function s.initial_effect(c)
	--① 把手卡的这张卡丢弃才能发动。恢复1800基本分
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)

	--② 这张卡在墓地存在的场合，从卡组把1只「凿掘之鸦」送去墓地才能发动。
	--   这张卡特殊召唤，那之后，用自己场上的怪兽为素材把1只不死族·阶级2超量怪兽超量召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
end

--①
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1800)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1800)
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Recover(p,d,REASON_EFFECT)
end

--② cost：从卡组把1只同名卡送去墓地
function s.costfilter(c)
	return c:IsCode(id) and c:IsAbleToGrave()
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end

--② 超量素材候选：自己场上表侧表示的怪兽
function s.matfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
--② 超量怪兽候选：不死族·阶级2，且用当前场上的怪兽能实际超量召唤
function s.xyzfilter(c,mg)
	return c:IsRace(RACE_ZOMBIE) and c:IsType(TYPE_XYZ) and c:IsRank(2)
		and c:IsXyzSummonable(mg)
end
--② 取该超量怪兽自身需要的素材数量区间：
--   「2只」→2,2；「2只以上」→2,当前可用上限
function s.matrange(xyz,mg)
	local minc,maxc
	for i=1,mg:GetCount() do
		if xyz:IsXyzSummonable(mg,i,i) then
			if not minc then minc=i end
			maxc=i
		end
	end
	return minc,maxc
end

function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		-- 发动条件只有「这张卡在墓地」+ cost；超量召唤是「那之后」的处理，
		-- 结算时才判断能否进行，不能因为当前凑不出超量素材就禁止发动。
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not aux.NecroValleyFilter()(c) then return end
	if not c:IsRelateToChain() then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	--那之后：用自己场上的怪兽为素材把1只不死族·阶级2超量怪兽超量召唤
	local mg=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil)
	local xyzg=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil,mg)
	if xyzg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local xyz=xyzg:Select(tp,1,1,nil):GetFirst()
	if not xyz then return end
	local minc,maxc=s.matrange(xyz,mg)
	if not minc then return end
	--必须同时传入 minc/maxc：只传素材组时内核会把组内怪兽全部叠作素材，
	--这里明确限定为这只超量怪兽自身需要的只数。
	Duel.XyzSummon(tp,xyz,mg,minc,maxc)
end
