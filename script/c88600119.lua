-- 舞台升起 (Passcode: 88600119)
local s,id,o=GetID()
local SET_EXECUTION_TUNE = 0x777 -- 「处刑曲」字段代码

function s.initial_effect(c)
	-- ①：作为这张卡发动时的效果处理，自己可以选卡组1只11星灵摆怪兽加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id) -- ①效果 HOPT
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	-- ②：场上的灵摆怪兽不会成为效果对象
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.tgtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)

	-- ③：场上这张卡被怪兽的效果破坏的场合才能发动。结束阶段选卡组·墓地「处刑曲」永续/场地在场上放置
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,id+o*100) -- ③效果独立 HOPT (规范1.6)
	e3:SetCondition(s.regcon)
	e3:SetOperation(s.regop)
	c:RegisterEffect(e3)
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.thfilter(c)
	return c:IsType(TYPE_PENDULUM) and c:IsLevel(11) and c:IsAbleToHand()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=g:Select(tp,1,1,nil)
		if #sg>0 then
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg)
		end
	end
end

-- ==================== 效果 ② 抗性逻辑 ====================

function s.tgtg(e,c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end

-- ==================== 效果 ③ 破坏遗言逻辑 ====================

function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD)
		and (r&REASON_EFFECT)~=0 and re and re:IsActiveType(TYPE_MONSTER)
end

function s.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 注册仅生效1次的当回合结束阶段处理
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetOperation(s.endop)
	Duel.RegisterEffect(e1,tp)
end

function s.placefilter(c,tp)
	if not c:IsSetCard(SET_EXECUTION_TUNE) then return false end
	local is_cont = c:IsType(TYPE_CONTINUOUS) and c:IsType(TYPE_SPELL+TYPE_TRAP)
	local is_field = c:IsType(TYPE_FIELD)
	if not (is_cont or is_field) then return false end

	-- 场地魔法需检查 F 区域，永续魔陷需检查 S 区域剩余空格
	if is_field then
		return Duel.CheckLocation(tp,LOCATION_FZONE,0) or Duel.GetFieldCard(tp,LOCATION_FZONE,0)==nil
	else
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
	end
end

function s.endop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.placefilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,tp)
	if #g==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end

	if tc:IsType(TYPE_FIELD) then
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
	else
		Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end