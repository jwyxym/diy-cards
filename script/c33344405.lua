local s,id=GetID()
function s.initial_effect(c)
	-- 这个卡名的卡1回合只能有1次特殊召唤
	c:SetSPSummonOnce(id)
	
	-- 记录玩家本回合是否发动过非水属性怪兽效果
	Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,s.chainfilter)
	
	-- ①：不入连锁的特殊召唤手续
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.spcon1)
	e1:SetOperation(s.spop1)
	c:RegisterEffect(e1)
	
	-- ②：起动效果（除外自身，特召鱼族并附带检索）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	-- 这个卡名的②的效果1回合只能使用1次
	e2:SetCountLimit(1,id)
	e2:SetCost(s.spcost2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end

-- ==========================================================
-- 效果①：不入连锁特殊召唤与水属性自肃
-- ==========================================================

function s.chainfilter(re,tp,cid)
	-- 自己不是水属性怪兽不能发动效果
	return not (re:IsActiveType(TYPE_MONSTER) and not re:GetHandler():IsAttribute(ATTRIBUTE_WATER))
end
function s.spcon1(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 确保场上有格子，牌组有卡，而且本回合没有发动过非水属性怪兽效果
	-- 手卡除了这张卡本身至少还需要1张卡，因为加上牌库顶抽上来的1张，才满足“选这张卡以外的2张手卡除外”
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0
		and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>1
		and Duel.IsPlayerCanRemove(tp)
		and Duel.GetCustomActivityCount(id,tp,ACTIVITY_CHAIN)==0
end
function s.spop1(e,tp,eg,ep,ev,re,r,rp,c)
	-- 施加“自己不是水属性怪兽不能发动效果”的誓约自肃
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)

	-- 执行特召手续
	Duel.DisableShuffleCheck()
	local tc=Duel.GetDecktopGroup(tp,1):GetFirst()
	-- 把卡组最上面1张卡加入手卡
	if tc and Duel.SendtoHand(tc,nil,REASON_SPSUMMON)>0 and tc:IsLocation(LOCATION_HAND) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		-- 选这张卡以外的2张手卡除外
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_HAND,0,2,2,c)
		if #g>0 then
			Duel.Remove(g,POS_FACEUP,REASON_SPSUMMON)
		end
	end
end
function s.aclimit(e,re,tp)
	return re:IsActiveType(TYPE_MONSTER) and not re:GetHandler():IsAttribute(ATTRIBUTE_WATER)
end

-- ==========================================================
-- 效果②：除外自身起动，特召墓地/除外鱼族并检索
-- ==========================================================

function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 把这张卡除外才能发动
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.spfilter(c,e,tp)
	-- 自己墓地·除外状态的1只鱼族怪兽
	return c:IsRace(RACE_FISH) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	-- 因为作为COST的卡会离场，所以必须用 GetMZoneCount 判断场上是否有特召格子
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>0
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.thfilter(c)
	return c:IsRace(RACE_FISH) and c:IsLevelBelow(4) and c:IsAbleToHand()
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 如果特殊召唤的鱼族怪兽是等级4以下，可以触发卡组检索
		if tc:IsLevelBelow(4) and tc:IsRace(RACE_FISH) then
			local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
			if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				Duel.BreakEffect()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
				local sg=g:Select(tp,1,1,nil)
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,sg)
			end
		end
	end
end
