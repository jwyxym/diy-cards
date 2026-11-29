--以下犯上
local s,id=GetID()
function s.initial_effect(c)
	-- ①：特定战斗破坏的场合发动，对方场上的卡全部破坏
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE) -- 速攻魔法
	e1:SetCode(EVENT_BATTLE_DESTROYED) -- 战破离场的瞬间（此时怪兽已在墓地/除外区）
	-- e1:SetCountLimit(1,id) -- 【修复】原卡无此限制，删去
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
end

-- 发动条件判定
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次被战斗破坏的对方怪兽（此时已在墓地）
	local tc=eg:GetFirst()
	if not tc or not tc:IsControler(1-tp) or not tc:IsReason(REASON_BATTLE) then return false end
	
	-- 获取我方发起攻击的怪兽
	local ac=Duel.GetAttacker()
	if not ac or ac:GetControler()~=tp then return false end
	-- 确保必须是我方怪兽攻击对方怪兽（不是对方打我，也不是直接攻击）
	if Duel.GetAttackTarget() ~= tc then return false end

	-- 1. 我方判定：检查这只攻击怪兽的【原本攻击力】是否为我方场上最低
	local my_monsters = Duel.GetMatchingGroup(nil, tp, LOCATION_MZONE, 0, nil)
	for mc in aux.Next(my_monsters) do
		-- 使用 GetBaseAttack() 检查原本攻击力
		if mc ~= ac and mc:GetBaseAttack() < ac:GetBaseAttack() then
			return false
		end
	end

	-- 2. 对方判定：检查被战破的怪兽的【当前攻击力】是否为对方场上最高
	local opp_monsters = Duel.GetMatchingGroup(nil, 1-tp, LOCATION_MZONE, 0, nil)
	-- 关键：因为 tc 已经不在场上了，必须把它加回来一起对比
	opp_monsters:AddCard(tc)
	
	for oc in aux.Next(opp_monsters) do
		-- 使用 GetAttack() 检查当前攻击力
		if oc ~= tc and oc:GetAttack() > tc:GetAttack() then
			return false
		end
	end

	return true
end

-- 目标设定
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_ONFIELD,1,nil)
	end
	local g=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end

-- 效果处理：对方场上的卡全部破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD,nil)
	if #g>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end
