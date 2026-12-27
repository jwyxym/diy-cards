-- 冰雪型 冰晶苍龙兽
local s,id=GetID()
local SET_ICE_SNOW = 0xb96 -- 「冰雪型」

function s.initial_effect(c)
	-- 超量召唤手续：水属性5星怪兽×2
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER),5,2)

	-- ①：特殊召唤的场合，取除最多3个超量素材，获得限次数的抗性赋予（卡名1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.immcost)
	e1:SetTarget(s.immtg1)
	e1:SetOperation(s.immop1)
	c:RegisterEffect(e1)

	-- ②-1：持有这张卡为素材的水属性超量怪兽攻守上升超量素材数量×500
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_XMATERIAL)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetCondition(s.matcon)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)

	-- ②-1：在同1战斗阶段可以作出最多2次攻击
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_XMATERIAL)
	e4:SetCode(EFFECT_EXTRA_ATTACK)
	e4:SetCondition(s.matcon)
	e4:SetValue(1)
	c:RegisterEffect(e4)

	-- ②-2：不受对方从额外卡组特殊召唤的怪兽的效果的影响
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_XMATERIAL)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCode(EFFECT_IMMUNE_EFFECT)
	e5:SetCondition(s.matcon)
	e5:SetValue(s.efilter)
	c:RegisterEffect(e5)
end

-- 效果①：取除自己场上1~3个超量素材作为Cost
function s.immcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckRemoveOverlayCard(tp,1,0,1,REASON_COST) end
	local ct=Duel.RemoveOverlayCard(tp,1,0,1,3,REASON_COST)
	e:SetLabel(ct)
end
function s.immtg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetParam(e:GetLabel())
end
function s.immop1(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	if ct<=0 then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetLabel(ct)
	e1:SetCondition(s.immcon)
	e1:SetOperation(s.immop2)
	e1:SetReset(RESET_PHASE+PHASE_END,2)
	Duel.RegisterEffect(e1,tp)
end

-- 效果①的持续监听：对方发动效果时询问是否适用抗性
function s.immfilter(c)
	return c:IsFaceup() and c:IsRankAbove(5) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_XYZ)
end
function s.immcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetLabel()>0
		and Duel.IsExistingMatchingCard(s.immfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.immop2(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	if ct<=0 then return end
	if Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.Hint(HINT_CARD,0,id)
		e:SetLabel(ct-1)
		local owner=e:GetOwner()
		-- 在当前场上的5阶以上水属性超量怪兽上挂载带文本提示的抗性
		local g=Duel.GetMatchingGroup(s.immfilter,tp,LOCATION_MZONE,0,nil)
		local tc=g:GetFirst()
		while tc do
			local e2=Effect.CreateEffect(owner)
			e2:SetDescription(aux.Stringid(id,2))
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CLIENT_HINT)
			e2:SetRange(LOCATION_MZONE)
			e2:SetCode(EFFECT_IMMUNE_EFFECT)
			e2:SetValue(s.immval)
			e2:SetLabelObject(re)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_CHAIN)
			tc:RegisterEffect(e2)
			tc=g:GetNext()
		end
		-- 兜底：若同一连锁中后续再出场5阶以上水属性超量怪兽同样受保护
		local e3=Effect.CreateEffect(owner)
		e3:SetType(EFFECT_TYPE_FIELD)
		e3:SetCode(EFFECT_IMMUNE_EFFECT)
		e3:SetTargetRange(LOCATION_MZONE,0)
		e3:SetTarget(s.immtg2)
		e3:SetValue(s.immval)
		e3:SetLabelObject(re)
		e3:SetReset(RESET_CHAIN)
		Duel.RegisterEffect(e3,tp)
	end
end
function s.immtg2(e,c)
	return s.immfilter(c)
end
function s.immval(e,te)
	return te==e:GetLabelObject()
end

-- 效果②：素材赋予条件与效果值
function s.matcon(e)
	local c=e:GetHandler()
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_XYZ)
end
function s.atkval(e,c)
	return c:GetOverlayCount()*500
end
function s.efilter(e,te)
	local tc=te:GetHandler()
	return te:IsActiveType(TYPE_MONSTER) and te:GetOwnerPlayer()~=e:GetHandlerPlayer()
		and tc:IsLocation(LOCATION_MZONE) and tc:IsSummonLocation(LOCATION_EXTRA)
end