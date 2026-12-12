-- 明星鼠 吱助
local s,id=GetID()

local CODE_SQUEAK = 8508055  -- 「格斗鼠 吱助」
local CODE_LEGEND = 45206214 -- 「孤高格斗者的传奇」

function s.initial_effect(c)
	aux.EnablePendulumAttribute(c)
	-- 卡名记述：「格斗鼠 吱助」
	aux.AddCodeList(c,CODE_SQUEAK)

	-- ==================== 灵摆效果 ====================
	-- ①：自己的主要阶段才能发动。从自己的卡组·墓地把1张有「格斗鼠 吱助」卡名记述的魔法·陷阱卡加入手卡。
	local p1=Effect.CreateEffect(c)
	p1:SetDescription(aux.Stringid(id,0))
	p1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	p1:SetType(EFFECT_TYPE_IGNITION)
	p1:SetRange(LOCATION_SZONE+LOCATION_PZONE)
	p1:SetCountLimit(1,id)
	p1:SetCondition(s.pthcon)
	p1:SetTarget(s.pthtg)
	p1:SetOperation(s.pthop)
	c:RegisterEffect(p1)

	-- ②：不入连锁。自己灵摆区有这张卡、自己场上有「格斗鼠 吱助」的场合，
	--     对方的怪兽卡被破坏的场合，给与对方那些怪兽原本攻击力数值的伤害。
	--     用全局监听（每方一份），不依赖灵摆区卡片自身的效果处理。
	if not s.global_check then
		s.global_check=true
		for _,p in ipairs({0,1}) do
			local ge=Effect.CreateEffect(c)
			ge:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			ge:SetCode(EVENT_DESTROYED)
			ge:SetCondition(s.damcon)
			ge:SetOperation(s.damop)
			Duel.RegisterEffect(ge,p)
		end
	end

	-- ==================== 怪兽效果 ====================
	-- ①：这张卡召唤·特殊召唤的场合把这张卡返回手卡才能发动。从自己的卡组把1张「孤高格斗者的传奇」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id+100)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)

	-- ②：这张卡在场上也当作「格斗鼠 吱助」使用。（双卡名）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_ADD_CODE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(CODE_SQUEAK)
	c:RegisterEffect(e2)
end

-- ==================== 灵摆① ====================

function s.pthcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return Duel.GetTurnPlayer()==tp and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2)
end

function s.pthfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and aux.IsCodeListed(c,CODE_SQUEAK) and c:IsAbleToHand()
end

function s.pthtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.pthfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

function s.pthop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.pthfilter),tp,
		LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ==================== 灵摆② ====================

-- 自己灵摆区是否有这张卡
function s.haspendulum(tp)
	local c=Duel.GetFieldCard(tp,LOCATION_PZONE,0)
	if c and c:IsFaceup() and c:IsCode(id) then return true end
	c=Duel.GetFieldCard(tp,LOCATION_PZONE,1)
	return c and c:IsFaceup() and c:IsCode(id)
end

-- 是不是怪兽卡（看印刷类型，后场当魔陷的怪兽卡也算）
function s.ismonstercard(c)
	if c:IsType(TYPE_MONSTER) then return true end
	return (c:GetOriginalType() & TYPE_MONSTER) ~= 0
end

function s.squeakfilter(c)
	return c:IsFaceup() and c:IsCode(CODE_SQUEAK)
end

function s.destfilter(c,tp)
	-- 不论在哪里被破坏（场上·手卡·卡组·后场当装备/永续魔陷·灵摆区），只要是怪兽卡就算
	-- 归属：原本控制者是对方，或者持有者是对方
	return (c:IsPreviousControler(tp) or c:GetOwner()==tp) and s.ismonstercard(c)
end

function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	if not s.haspendulum(tp) then return false end
	if not Duel.IsExistingMatchingCard(s.squeakfilter,tp,LOCATION_MZONE,0,1,nil) then return false end
	return eg:IsExists(s.destfilter,1,nil,1-tp)
end

function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local atk=0
	for tc in aux.Next(eg) do
		if s.destfilter(tc,1-tp) then
			atk=atk+math.max(0,tc:GetBaseAttack())
		end
	end
	if atk>0 then
		Duel.Damage(1-tp,atk,REASON_EFFECT)
	end
end

-- ==================== 怪兽① ====================

function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHandAsCost() end
	Duel.SendtoHand(c,nil,REASON_COST)
	Duel.ConfirmCards(1-tp,c)
end

function s.thfilter(c)
	return c:IsCode(CODE_LEGEND) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

return s
