--佰世桐
local s,id,o=GetID()
s.cost_info={}

function s.initial_effect(c)
	--超量召唤手续：水属性5星怪兽×2只以上
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER),5,2,nil,nil,99)

	--①：取除1个超量素材并解放自己手卡·场上1只水属性怪兽，从卡组·墓地检索不同名且同等级的水属性怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	--②（战斗对象分支）：成为对方怪兽的攻击对象时，取除1个超量素材，那只怪兽变成里侧守备表示
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetCountLimit(1,id+o*100)
	e2:SetCondition(s.poscon1)
	e2:SetCost(s.poscost)
	e2:SetTarget(s.postg1)
	e2:SetOperation(s.posop1)
	c:RegisterEffect(e2)

	--②（效果对象分支）：成为对方怪兽的效果的对象时，取除1个超量素材，那只怪兽变成里侧守备表示
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_POSITION)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*100)
	e3:SetCondition(s.poscon2)
	e3:SetCost(s.poscost)
	e3:SetTarget(s.postg2)
	e3:SetOperation(s.posop2)
	c:RegisterEffect(e3)
end

--①效果：筛选可解放的水属性怪兽，并预先校验卡组·墓地存在同等级且不同名的检索目标
function s.costfilter(c,tp)
	if not (c:IsAttribute(ATTRIBUTE_WATER) and c:IsReleasable()) then return false end
	local lv=c:GetLevel()
	if lv<=0 then return false end
	local codes={c:GetCode()}
	return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,lv,codes)
end

--①效果：卡组·墓地检索目标过滤（水属性、同等级、卡名不同、可加入手卡）
function s.thfilter(c,lv,codes)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsLevel(lv)
		and not c:IsCode(table.unpack(codes)) and c:IsAbleToHand()
end

--①效果：Cost（先取除1个超量素材，再记录目标当前等级/卡名并解放）
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST)
		and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil,tp) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local tc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil,tp):GetFirst()
	--在解放离开手卡/场上前记录其当时的等级与全部卡名
	s.cost_info[e]={lv=tc:GetLevel(),codes={tc:GetCode()}}
	Duel.Release(tc,REASON_COST)
end

--①效果：Target
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

--①效果：Operation
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local info=s.cost_info[e]
	s.cost_info[e]=nil
	if not info then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,info.lv,info.codes)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--②效果共用 Cost：取除1个超量素材
function s.poscost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end

--②效果（战斗对象分支）：条件、目标与结算
function s.poscon1(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	return a and a:IsControler(1-tp)
end

function s.postg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local a=Duel.GetAttacker()
	if chk==0 then return a and a:IsFaceup() and a:IsCanTurnSet() end
	Duel.SetOperationInfo(0,CATEGORY_POSITION,a,1,0,0)
end

function s.posop1(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	if a and a:IsRelateToBattle() and a:IsFaceup() then
		Duel.ChangePosition(a,POS_FACEDOWN_DEFENSE)
	end
end

--②效果（效果对象分支）：条件、目标与结算
function s.poscon2(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsActiveType(TYPE_MONSTER) or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return g and g:IsContains(e:GetHandler())
end

function s.postg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=re:GetHandler()
	if chk==0 then return rc and rc:IsRelateToEffect(re) and rc:IsLocation(LOCATION_MZONE)
		and rc:IsFaceup() and rc:IsCanTurnSet() end
	Duel.SetOperationInfo(0,CATEGORY_POSITION,rc,1,0,0)
end

function s.posop2(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if rc and rc:IsRelateToEffect(re) and rc:IsLocation(LOCATION_MZONE) and rc:IsFaceup() then
		Duel.ChangePosition(rc,POS_FACEDOWN_DEFENSE)
	end
end