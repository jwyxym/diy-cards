--诺亚<神>亚历山大
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--融合素材：「诺亚」怪兽+效果怪兽2只以上
	aux.AddFusionProcMix(c,true,true,
		s.noahfilter,
		aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),
		aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT)
	)

	--① 这张卡在怪兽区域存在，不受「诺亚」卡以外的卡的效果影响
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)

	--② 1回合1次：以场上1只表侧表示怪兽为对象，变成里侧守备表示
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.postg)
	e2:SetOperation(s.posop)
	c:RegisterEffect(e2)

	--③ 自己场上的「诺亚」怪兽在1回合各有1次不会被效果破坏
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_ADJUST)
	e3:SetRange(LOCATION_MZONE)
	e3:SetOperation(s.adjustop)
	c:RegisterEffect(e3)
end

function s.noahfilter(c)
	return (c:IsSetCard(0x232) or c:IsSetCard(0x1232)) and c:IsType(TYPE_MONSTER)
end

-- ①
function s.efilter(e,te)
	local tc=te:GetOwner()
	if not tc then return true end
	return not (tc:IsSetCard(0x232) or tc:IsSetCard(0x1232))
end

-- ②
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	if chk==0 then
		return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,0,0)
end
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
	end
end

-- ③ 动态给场上自己控制的「诺亚」怪兽附加每回合1次的破坏抗性
function s.adjustop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (c:IsLocation(LOCATION_MZONE) and c:IsFaceup()) then return end
	local g=Duel.GetMatchingGroup(s.noahfilter,tp,LOCATION_MZONE,0,nil)
	for tc in aux.Next(g) do
		if tc:GetFlagEffect(id)==0 then
			tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
			e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_UNCOPYABLE)
			e1:SetRange(LOCATION_MZONE)
			e1:SetCountLimit(1)
			e1:SetValue(s.indval)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end

function s.indval(e,re,r,rp)
	local tc=e:GetHandler()
	if not s.noahfilter(tc) then return false end
	local tp=tc:GetControler()
	return Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.fusfilter(c)
	return c:IsCode(id) and c:IsFaceup() and not c:IsDisabled()
end