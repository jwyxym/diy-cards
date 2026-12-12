--I like your like.
local s,id,o=GetID()
function s.initial_effect(c)
	--这个卡名在规则上也当作「homticom」使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x69e)
	c:RegisterEffect(e0)

	--永续魔法卡片发动
	local e0_act=Effect.CreateEffect(c)
	e0_act:SetType(EFFECT_TYPE_ACTIVATE)
	e0_act:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0_act)

	--①：自己主要阶段才能发动。从卡组把1张「homticom」卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	--②：自己场上使用融合怪兽为素材融合召唤的「homticom」怪兽1回合最多2次，不会被战斗·效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetCountLimit(2)
	e2:SetTarget(s.indtg)
	e2:SetValue(s.indct)
	c:RegisterEffect(e2)

	--③：战斗阶段开始时以自己场上存在的1只「须贺蕾叶」怪兽为对象才能发动。自己场上任意数量的「homticom」卡送去墓地。那只怪兽的攻击力上升送去墓地卡的数量×1000。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id+o*100)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
end

-- ==================== 效果 ① 卡组检索1张「homticom」卡 ====================

function s.thfilter(c)
	return c:IsSetCard(0x69e) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	--永续魔法效果处理时必须仍在场上表侧存在
	if not e:GetHandler():IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ==================== 效果 ② 融合素材含融合怪兽的本家怪兽防破 ====================

function s.indtg(e,c)
	if not (c:IsFaceup() and c:IsSetCard(0x69e) and c:IsSummonType(SUMMON_TYPE_FUSION)) then return false end
	local mg=c:GetMaterial()
	return mg and mg:IsExists(Card.IsType,1,nil,TYPE_FUSION)
end

function s.indct(e,re,r,rp)
	if (r&(REASON_BATTLE+REASON_EFFECT))~=0 then
		return 1
	else
		return 0
	end
end

-- ==================== 效果 ③ 战阶开始时送墓任意「homticom」卡大幅加攻 ====================

function s.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x47c)
end

function s.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x69e) and c:IsAbleToGrave()
end

function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.atkfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_ONFIELD)
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local tc=Duel.GetFirstTarget()
	local sg=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_ONFIELD,0,nil)
	if #sg>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local g=sg:Select(tp,1,#sg,nil)
		Duel.SendtoGrave(g,REASON_EFFECT)
		--精确统计实际进入墓地的卡片数量
		local ct=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
		if ct>0 and tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(ct*1000)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end