--机械分解机
local s,id=GetID()

function s.initial_effect(c)
	-- ①：把自己场上1只机械族怪兽解放才能发动。自己抽2张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) -- 对应 str1
	e1:SetCategory(CATEGORY_RELEASE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE) -- 通常魔法
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id) -- 1回合只能发动1张
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end

-- 解放代价
function s.costfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:IsReleasableByEffect()
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then 
		return Duel.CheckReleaseGroup(tp,s.costfilter,1,nil) 
	end
	local g=Duel.SelectReleaseGroup(tp,s.costfilter,1,1,nil)
	Duel.Release(g,REASON_COST)
end

-- 目标检查（抽卡）
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end

-- 效果处理
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	Duel.Draw(tp,2,REASON_EFFECT)
end
