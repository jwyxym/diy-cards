-- 处刑意志-舞台装置 (Passcode: 88600112)
local s,id,o=GetID()
local SET_EXECUTION_TUNE = 0x777 -- 「处刑曲」字段代码

function s.initial_effect(c)
	-- 超量召唤手续：11星怪兽×2只以上
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,nil,11,2,nil,nil,99)
	-- 开启灵摆刻度手续（额外卡组灵摆怪兽禁止注册手卡发动）
	aux.EnablePendulumAttribute(c,false)

	-- 【灵摆效果】①：场上里侧魔陷不受对方效果影响
	local ep1=Effect.CreateEffect(c)
	ep1:SetType(EFFECT_TYPE_FIELD)
	ep1:SetCode(EFFECT_IMMUNE_EFFECT)
	ep1:SetRange(LOCATION_PZONE)
	ep1:SetTargetRange(LOCATION_ONFIELD,0)
	ep1:SetTarget(s.immtg)
	ep1:SetValue(s.immval)
	c:RegisterEffect(ep1)

	-- 【怪兽效果】①：●2个：通常陷阱发动时送墓并给予500伤害
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.damcon)
	e1:SetTarget(s.damtg)
	e1:SetOperation(s.damop)
	c:RegisterEffect(e1)

	-- 【怪兽效果】①：●4个：对方不能用抽卡以外的方法从卡组加手
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_TO_HAND)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_DECK)
	e2:SetCondition(s.srcon)
	c:RegisterEffect(e2)

	-- 【怪兽效果】②：陷阱卡被送去墓地的场合，从卡组·墓地盖放「处刑曲」陷阱
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id) -- ②效果 HOPT
	e3:SetCondition(s.setcon)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)

	-- 【怪兽效果】③：取除1个超量素材让「处刑曲」陷阱可以在盖放的回合发动
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_SET_AVAILABLE) -- 关键修复：声明作用于里侧卡片
	e4:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(LOCATION_SZONE,0)       -- 关键修复：准确指定魔陷区
	e4:SetCondition(s.actcon)
	e4:SetTarget(s.acttg)
	c:RegisterEffect(e4)

	-- 只要盖放回合的「处刑曲」陷阱卡激活，立刻强制从自身取除1个超量素材
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_CHAINING)
	e5:SetRange(LOCATION_MZONE)
	e5:SetOperation(s.chainop)
	c:RegisterEffect(e5)
end

-- ==================== 灵摆效果逻辑 ====================

function s.immtg(e,c)
	return c:IsFacedown() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end

function s.immval(e,re)
	return re:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

-- ==================== 怪兽效果 ① 逻辑 ====================

function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetOverlayCount()<2 then return false end
	local rc=re:GetHandler()
	local is_normal_trap = rc:GetType()&(TYPE_TRAP|TYPE_CONTINUOUS|TYPE_COUNTER)==TYPE_TRAP
	return rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and is_normal_trap and rc:IsAbleToGrave()
end

function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local rc=re:GetHandler()
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,rc,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end

function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if rc and rc:IsRelateToEffect(re) and Duel.SendtoGrave(rc,REASON_EFFECT)>0 and rc:IsLocation(LOCATION_GRAVE) then
		Duel.Damage(1-tp,500,REASON_EFFECT)
	end
end

function s.srcon(e)
	return e:GetHandler():GetOverlayCount()>=4
end

-- ==================== 怪兽效果 ② 逻辑 ====================

function s.trapfilter(c)
	return c:IsType(TYPE_TRAP)
end

function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.trapfilter,1,nil)
end

function s.setfilter(c)
	return c:IsSetCard(SET_EXECUTION_TUNE) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end

function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
end

function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SSet(tp,g)
	end
end

-- ==================== 怪兽效果 ③ 逻辑（修复核心） ====================

-- 只有自身有超量素材可拔时，才赋予盖放当回合发动的特权
function s.actcon(e)
	return e:GetHandler():CheckRemoveOverlayCard(e:GetHandlerPlayer(),1,REASON_EFFECT)
end

-- 过滤自己魔陷区里侧的「处刑曲」陷阱卡
function s.acttg(e,c)
	return c:IsSetCard(SET_EXECUTION_TUNE) and c:IsType(TYPE_TRAP)
end

-- 当回合盖放的「处刑曲」陷阱卡发动时，底层强制拔除自身 1 个超量素材
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	-- 双重精准核验：确保必须是本回合盖下的「处刑曲」陷阱卡（严禁误拔往回合盖放的卡）
	local is_set_turn = rc:IsStatus(STATUS_SET_TURN) or (rc:GetTurnID()==Duel.GetTurnCount() and not rc:IsStatus(STATUS_ACT_FROM_HAND))
	if rp==tp and re:IsActiveType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and rc:IsSetCard(SET_EXECUTION_TUNE) and is_set_turn then
		Duel.Hint(HINT_CARD,0,id)
		c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
	end
end