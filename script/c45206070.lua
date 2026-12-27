--混沌魔神-开天
local s,id=GetID()

function s.initial_effect(c)
	-- 超量召唤手续：10星怪兽×4
	aux.AddXyzProcedure(c,nil,10,4)
	c:EnableReviveLimit()

	-- ①：这张卡超量召唤的场合发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.xyzcon)
	e1:SetOperation(s.xyzop)
	c:RegisterEffect(e1)

	-- ②：1回合1次，从卡组·墓地·除外状态把1张场地魔法卡加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)

	-- ③：自己的基本分在3000以下的场合，攻击力翻倍且不受其他卡的效果影响
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_SET_ATTACK_FINAL)
	e3:SetCondition(s.lpcon)
	e3:SetValue(s.atkval)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EFFECT_IMMUNE_EFFECT)
	e4:SetCondition(s.lpcon)
	e4:SetValue(s.immval)
	c:RegisterEffect(e4)
end

-- ==================== ③ ====================

function s.lpcon(e)
	return Duel.GetLP(e:GetHandlerPlayer())<=3000
end

function s.atkval(e,c)
	return c:GetAttack()*2
end

function s.immval(e,te)
	return te:GetOwner()~=e:GetOwner()
end

-- ==================== ① ====================

function s.xyzcon(e,tp,eg,ep,ev,re,r,rp)
	-- 自己的回合才能发动（必发）
	return Duel.GetTurnPlayer()==tp and e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end

function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	g:RemoveCard(c)
	if g:GetCount()>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
	-- 没有破坏的卡双方必须把那些卡送去墓地
	local sg=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	sg:RemoveCard(c)
	if sg:GetCount()>0 then
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
	-- 这个回合：除这张卡所在区域和双方场地区域以外，全部区域不能使用
	local dis=0xffffffff
	dis=dis&~(1<<(8+5))&~(1<<(16+8+5))   -- 双方场地区域（SZONE 第6格）
	if c:IsLocation(LOCATION_MZONE) then
		local p=c:GetControler()
		local sq=c:GetSequence()
		if sq<5 then
			-- 只保留这张卡所在的（主要怪兽）区域；额外怪兽区域也要封
			dis=dis&~(1<<(p*16+sq))
		end
	end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DISABLE_FIELD)
	e1:SetValue(dis)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	-- 这个回合的结束阶段把这张卡里侧表示除外
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetCountLimit(1)
	e2:SetOperation(s.rmop)
	e2:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e2,tp)
end

function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_ONFIELD) then
		Duel.Remove(c,POS_FACEDOWN,REASON_EFFECT)
	end
end

-- ==================== ② ====================

function s.thfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsType(TYPE_FIELD) and c:IsAbleToHand()
		and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
