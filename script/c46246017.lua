--Homticom · 马桥心玖
local s,id,o=GetID()
function s.initial_effect(c)
	--记述卡名：「Homies’s Tie!」
	aux.AddCodeList(c,46246011)

	--①：自己场上存在「homticom」怪兽，手卡这张卡可以往自己·对方场上特殊召唤。（①的方法的特殊召唤1回合只能有1次）
	local e1a=Effect.CreateEffect(c)
	e1a:SetDescription(aux.Stringid(id,0))
	e1a:SetType(EFFECT_TYPE_FIELD)
	e1a:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1a:SetCode(EFFECT_SPSUMMON_PROC)
	e1a:SetRange(LOCATION_HAND)
	e1a:SetCountLimit(1,id+o*100+EFFECT_COUNT_CODE_OATH)
	e1a:SetCondition(s.spcon1)
	c:RegisterEffect(e1a)
	local e1b=e1a:Clone()
	e1b:SetDescription(aux.Stringid(id,1))
	e1b:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e1b:SetTargetRange(1,POS_FACEUP)
	e1b:SetCondition(s.spcon2)
	c:RegisterEffect(e1b)

	--②：这张卡特殊召唤成功的场合发动。这张卡的原本持有者选卡组·墓地1张「Homies’s Tie!」盖放在自身场上。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_LEAVE_GRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)

	--③：自己主要阶段才能发动。选手卡·墓地1只光属性同盟怪兽，把那只怪兽当作自身的效果给这张卡装备。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3))
	e3:SetCategory(CATEGORY_EQUIP+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(s.eqtg)
	e3:SetOperation(s.eqop)
	c:RegisterEffect(e3)
end

-- ==================== 效果 ① 往自己或对方场上规则特召 ====================

function s.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0x69e)
end

function s.spcon1(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_MZONE,0,1,nil)
end

function s.spcon2(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0
		and Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_MZONE,0,1,nil)
end

-- ==================== 效果 ② 特召必发：原本持有者从卡组·墓地盖放「Homies’s Tie!」 ====================

function s.setfilter(c)
	return c:IsCode(46246011) and c:IsSSetable()
end

function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local p=e:GetHandler():GetOwner()
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,p,LOCATION_GRAVE)
end

function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetHandler():GetOwner()
	if Duel.GetLocationCount(p,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(p,aux.NecroValleyFilter(s.setfilter),p,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SSet(p,g)
	end
end

-- ==================== 效果 ③ 选手卡·墓地光属性同盟怪兽按自身效果装备 ====================

function s.eqfilter(c,mc,tp)
	if not (c:IsType(TYPE_MONSTER) and c:IsType(TYPE_UNION)
		and c:IsAttribute(ATTRIBUTE_LIGHT)
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)) then return false end
	if c.CheckUnionTarget and EFFECT_UNION_LIMIT and c:IsHasEffect(EFFECT_UNION_LIMIT) then
		if not c:CheckUnionTarget(mc) then return false end
	end
	if c.old_union then
		return aux.CheckUnionEquip(c,mc)
	end
	return true
end

function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,c,tp) end
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
end

function s.eqlimit(e,c)
	return e:GetOwner()==c
end

function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,c,tp)
	local ec=g:GetFirst()
	if ec and Duel.Equip(tp,ec,c) then
		aux.SetUnionState(ec)
		if not ec:IsHasEffect(EFFECT_EQUIP_LIMIT) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE+EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(s.eqlimit)
			ec:RegisterEffect(e1)
		end
	end
end