--大德鲁伊 纳拉雷克斯
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,44990100)

	-- ① 丢弃自身，从卡组·墓地选记述魔陷盖放
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 墓地起效，特召自身并回收记述卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+100)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)

	-- 全回合自肃计数器
	Duel.AddCustomActivityCounter(id+100,ACTIVITY_SPSUMMON,s.counterfilter)

	-- 新增：用于「伊瑟拉」超量召唤时，等级可当作8星使用
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_XYZ_LEVEL)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(s.xyzlv)
	e3:SetLabel(8)
	c:RegisterEffect(e3)
end

-- 计数器过滤：只允许风属性
function s.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_WIND)
end

-- 全回合自肃注册
function s.RegisterSelfBond(tp,c)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(e,c) return not c:IsAttribute(ATTRIBUTE_WIND) end)
	Duel.RegisterEffect(e1,tp)
end

-- 是否为有「伊瑟拉」记述的卡
function s.IsYseraCard(c)
	return aux.IsCodeListed(c,44990100)
end
function s.IsYseraMonster(c)
	return s.IsYseraCard(c) and c:IsType(TYPE_MONSTER)
end
function s.IsYseraOnField(c)
	return c:IsFaceup() and c:IsCode(44990100) and c:IsType(TYPE_MONSTER)
end

-- ① cost
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end

-- ① 目标
function s.filter1(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and s.IsYseraCard(c) and c:IsSSetable()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return false end
		return Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	s.RegisterSelfBond(tp,e:GetHandler())
end

-- ① 操作
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.filter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SSet(tp,g:GetFirst())
	end
end

-- ② 条件
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.IsYseraMonster,tp,LOCATION_MZONE,0,1,nil)
end

-- ② 目标
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
		if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return false end
		local hasYsera = Duel.IsExistingMatchingCard(s.IsYseraOnField,tp,LOCATION_MZONE,0,1,nil)
		if hasYsera then
			return Duel.IsExistingMatchingCard(s.IsYseraCard,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
		else
			return Duel.IsExistingMatchingCard(s.IsYseraCard,tp,LOCATION_GRAVE,0,1,nil)
		end
	end
	s.RegisterSelfBond(tp,e:GetHandler())
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

-- ② 操作
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end

	local hasYsera = Duel.IsExistingMatchingCard(s.IsYseraOnField,tp,LOCATION_MZONE,0,1,nil)
	local recLoc = LOCATION_GRAVE
	if hasYsera then recLoc = LOCATION_DECK+LOCATION_GRAVE end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local recg = Duel.SelectMatchingCard(tp,s.IsYseraCard,tp,recLoc,0,1,1,nil)
	if #recg>0 then
		Duel.SendtoHand(recg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,recg)
	end
end

-- 等级替代：用于「伊瑟拉」超量召唤时可当作8星
function s.xyzlv(e,c,rc)
	if rc:IsSetCard(0xcf1) then
		return c:GetLevel()+0x10000*e:GetLabel()
	else
		return c:GetLevel()
	end
end