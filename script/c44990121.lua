--暗夜之星 伊瑟拉
local s,id=GetID()
function s.initial_effect(c)
	-- 有「伊瑟拉」的卡名记述
	aux.AddCodeList(c,44990100)

	-- 超量召唤手续：相同阶级的「伊瑟拉」超量怪兽×2
	aux.AddXyzProcedureLevelFree(c,s.mfilter,s.xyzcheck,2,2)
	c:EnableReviveLimit()

	-- ① 卡名在场上·墓地当作「伊瑟拉」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e1:SetValue(44990100)
	c:RegisterEffect(e1)

	-- ② 对方把卡的效果发动时，取除1个素材无效并破坏（1回合最多2次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(2,id+100)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)

	-- ③ 自己发动记述伊瑟拉的魔法卡时，苏生墓地「伊瑟拉」超量怪兽并叠放双方墓地各1张卡
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+200)
	e3:SetCondition(s.revcon)
	e3:SetTarget(s.revtg)
	e3:SetOperation(s.revop)
	c:RegisterEffect(e3)
end

-- 超量素材过滤：字段0cf1的超量怪兽
function s.mfilter(c,xyzc)
	return c:IsType(TYPE_XYZ) and c:IsSetCard(0xcf1)
end

-- 素材阶级必须相同
function s.xyzcheck(g)
	return g:GetClassCount(Card.GetRank)==1
end

-- ② 条件：对方发动卡的效果，且可无效
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and Duel.IsChainDisablable(ev)
end

-- ② cost：取除1个超量素材
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end

-- ② 目标
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	local tc=re:GetHandler()
	if tc and tc:IsDestructable() and tc:IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	end
end

-- ② 操作：无效并破坏
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateEffect(ev) then
		local tc=re:GetHandler()
		if tc and tc:IsRelateToEffect(re) then
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end

-- ③ 条件：自己发动记述伊瑟拉的魔法卡
function s.revcon(e,tp,eg,ep,ev,re,r,rp)
	if rp~=tp then return false end
	if not re:IsActiveType(TYPE_SPELL) then return false end
	local rc=re:GetHandler()
	return rc and aux.IsCodeListed(rc,44990100)
end

-- ③ 可苏生的墓地「伊瑟拉」超量怪兽
function s.revfilter(c,e,tp)
	return c:IsType(TYPE_XYZ) and c:IsSetCard(0xcf1)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- ③ 目标
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.revfilter(chkc,e,tp) end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingTarget(s.revfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.revfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end

-- ③ 操作：苏生并叠放双方墓地各1张卡作为素材
function s.revop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end

	-- 那之后，可以选自己·对方的墓地各1张卡作为那超量素材
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.BreakEffect()

	local g_self=Duel.GetMatchingGroup(Card.IsAbleToOverlay,tp,LOCATION_GRAVE,0,nil)
	local g_opp=Duel.GetMatchingGroup(Card.IsAbleToOverlay,tp,0,LOCATION_GRAVE,nil)
	if g_self:GetCount()==0 or g_opp:GetCount()==0 then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local sg_self=g_self:Select(tp,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local sg_opp=g_opp:Select(tp,1,1,nil)
	local mg=Group.CreateGroup()
	mg:Merge(sg_self)
	mg:Merge(sg_opp)
	Duel.Overlay(tc,mg)
end