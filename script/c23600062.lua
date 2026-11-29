--⊰瀚宇≈勒忒天响⊱
local s,id,o=GetID()
local SET_HANYU=0xd91 --「瀚宇」字段

function s.initial_effect(c)
	--超量召唤手续：水属性5星怪兽×3只以上
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER),5,3,nil,nil,99)

	--①：自己场上怪兽攻守上升自己场上水属性怪兽数量×200
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetValue(s.atkval1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2)

	--①：对方场上怪兽攻守下降自己场上水属性怪兽数量×300
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetValue(s.atkval2)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)

	--②：把这张卡的超量素材任意数量取除，选最多有那个数量的场上的卡破坏；有「瀚宇」超量怪兽作素材再给与破坏数量×500伤害
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,0))
	e5:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,id)
	e5:SetCost(s.descost)
	e5:SetTarget(s.destg)
	e5:SetOperation(s.desop)
	c:RegisterEffect(e5)

	--③：对方在战斗阶段把魔法·陷阱·怪兽的效果发动时才能发动，那个发动无效并除外
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetCode(EVENT_CHAINING)
	e6:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCountLimit(1,id+o*100)
	e6:SetCondition(s.negcon)
	e6:SetTarget(s.negtg)
	e6:SetOperation(s.negop)
	c:RegisterEffect(e6)
end

--①效果：统计自己场上表侧水属性怪兽数量
function s.atkfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER)
end
function s.atkval1(e,c)
	return Duel.GetMatchingGroupCount(s.atkfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,nil)*200
end
function s.atkval2(e,c)
	return Duel.GetMatchingGroupCount(s.atkfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,nil)*(-300)
end

--②效果：素材检查过滤（「瀚宇」超量怪兽）
function s.matfilter(c)
	return c:IsSetCard(SET_HANYU) and c:IsType(TYPE_XYZ)
end

--②效果：Cost（任意数量取除超量素材，兼容各版本ocgcore返回值与替代去除）
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	local ct1=c:GetOverlayCount()
	local res=c:RemoveOverlayCard(tp,1,math.max(1,ct1),REASON_COST)
	local ct=type(res)=="number" and res or (ct1-c:GetOverlayCount())
	if ct<=0 and res then ct=1 end
	e:SetLabel(ct)
end

--②效果：目标检查
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	if chk==0 then return #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	if c:GetOverlayGroup():IsExists(s.matfilter,1,nil) then
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
	end
end

--②效果：结算（不取对象选最多取除数量的场上卡破坏 + 条件烧血）
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabel()
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	if ct<=0 or #g==0 then return end
	--在执行破坏前先判定本卡是否表侧关联且持有「瀚宇」超量怪兽作为素材（防止选到自身破坏时丢失素材判定）
	local has_mat=c:IsRelateToEffect(e) and c:IsFaceup() and c:GetOverlayGroup():IsExists(s.matfilter,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local sg=g:Select(tp,1,ct,nil)
	Duel.HintSelection(sg)
	local d=Duel.Destroy(sg,REASON_EFFECT)
	if d>0 and has_mat then
		Duel.BreakEffect()
		Duel.Damage(1-tp,d*500,REASON_EFFECT)
	end
end

--③效果：条件（战斗阶段全阶段且未战破确定，对方发动且可被无效并除外）
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		and rp==1-tp
		and ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE
		and Duel.IsChainNegatable(ev)
		and aux.nbcon(tp,re)
end

--③效果：Target
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsAbleToRemove() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end

--③效果：Operation（无效发动并除外）
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)
	end
end