-- 缚魂灵剑-清风七星
local s,id=GetID()

local SET_BOHUN = 0xD55

function s.initial_effect(c)
	-- 卡片发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- ①：把自己手卡·场上·额外卡组1张原本持有者是对方的卡除外才能发动。
	--     选对方场上·墓地1张加入自己的手卡·额外卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND)
	-- ★ 核心修复：改为二速诱发即时效果
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.rmcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ②：这张卡表侧表示存在的场合，自己场上的「缚魂灵」怪兽攻击力上升
	--     自己场上全部原本持有者是对方的怪兽的原本攻击力和原本守备力合计数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.atktg)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
end

-- ==================== ① ====================

function s.rmcostfilter(c,tp)
	return c:GetOwner()==1-tp and c:IsAbleToRemoveAsCost()
end

function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then 
		return Duel.IsExistingMatchingCard(s.rmcostfilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1,nil,tp)
			or Duel.IsExistingMatchingCard(s.rmcostfilter,tp,LOCATION_ONFIELD,0,1,nil,tp)
	end
	local g = Duel.GetMatchingGroup(s.rmcostfilter,tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_ONFIELD,0,nil,tp)
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local sg = g:Select(tp,1,1,nil)
		if sg:GetCount()>0 then
			Duel.Remove(sg,POS_FACEUP,REASON_COST)
		end
	end
end

function s.thfilter(c)
	return c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,1,nil)
	if g:GetCount()==0 then return end
	local tc=g:GetFirst()
	Duel.HintSelection(g)
	Duel.SendtoHand(tc,tp,REASON_EFFECT)
	if tc:IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,tc)
	end
end

-- ==================== ② ====================

function s.atktg(e,c)
	return c:IsFaceup() and c:IsSetCard(SET_BOHUN) and c:IsType(TYPE_MONSTER)
end

function s.ownfilter(c,tp)
	return c:GetOwner() ~= tp
end

function s.atkval(e,c)
	local tp = e:GetHandlerPlayer()
	local g = Duel.GetMatchingGroup(s.ownfilter, tp, LOCATION_MZONE, 0, nil, tp)
	local val = 0
	for tc in aux.Next(g) do
		local atk = tc:GetBaseAttack()
		local def = tc:GetBaseDefense()
		if atk < 0 then atk = 0 end
		if def < 0 then def = 0 end
		val = val + atk + def
	end
	return val
end

return s