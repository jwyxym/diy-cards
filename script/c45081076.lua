--向那加速的未来
-- 这个卡名在规则上也当作「科技属」卡使用。
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：自己场上的「科技属」怪兽的攻击力上升那个等级×100的数值。
-- ②：把1张手卡送去墓地才能发动。从自己的卡组·墓地·除外的卡之中把1张「科技属」永续魔法卡加入手卡。
-- ③：自己把「科技属」同调怪兽同调召唤的场合，可以从以下效果选择1个发动。
--	 ●自己从卡组抽1张。
--	 ●选最多有那只怪兽同调素材数量的对方场上的表侧表示卡的效果直到回合结束时无效。
--
-- 「无效」写法照官方 c5431722：EFFECT_DISABLE + EFFECT_DISABLE_EFFECT + Duel.AdjustInstantly()
local s,id,o=GetID()
local SET_TG=0x27   -- 「科技属」

function s.initial_effect(c)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ①：自己场上的「科技属」怪兽攻击力上升那个等级×100
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)

	-- ②：把1张手卡送去墓地，从卡组·墓地·除外把1张「科技属」永续魔法卡加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.hcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)

	-- ③：自己把「科技属」同调怪兽同调召唤的场合，二选一发动
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DRAW+CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1,id+10000)
	e3:SetCondition(s.drcon)
	e3:SetTarget(s.drtg)
	e3:SetOperation(s.drop)
	c:RegisterEffect(e3)
end

-- ===== ① =====
function s.atktg(e,c)
	return c:IsSetCard(SET_TG) and c:IsType(TYPE_MONSTER)
end
function s.atkval(e,c)
	return c:GetLevel()*100
end

-- ===== ② =====
-- 代价：把1张手卡送去墓地
function s.hcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,e:GetHandler())
	if g:GetCount()>0 then
		Duel.SendtoGrave(g,REASON_COST)
	end
end
-- 「科技属」永续魔法卡
function s.thfilter(c)
	return c:IsSetCard(SET_TG) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_CONTINUOUS)
		and c:IsAbleToHand()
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

-- ===== ③ =====
-- 自己把「科技属」同调怪兽同调召唤
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	if not tc then return false end
	return tc:IsControler(tp) and tc:IsSummonType(SUMMON_TYPE_SYNCHRO)
		and tc:IsSetCard(SET_TG) and tc:IsType(TYPE_SYNCHRO)
end
-- 对方场上的表侧表示卡（可被无效）
function s.disfilter(c)
	return c:IsFaceup()
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local tc=eg:GetFirst()
		local b1=Duel.IsPlayerCanDraw(tp,1)
		local b2=tc and Duel.IsExistingMatchingCard(s.disfilter,tp,0,LOCATION_ONFIELD,1,nil)
		e:SetLabel(tc and tc:GetMaterialCount() or 0)
		return b1 or b2
	end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local maxc=e:GetLabel() or 0
	local b1=Duel.IsPlayerCanDraw(tp,1)
	local b2=maxc>0 and Duel.IsExistingMatchingCard(s.disfilter,tp,0,LOCATION_ONFIELD,1,nil)
	if not b1 and not b2 then return end
	-- 二选一（照官方 c1006081 的 SelectOption 手法）
	local op=0
	if b1 and b2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b2 then
		op=1
	end
	if op==0 then
		-- ●自己从卡组抽1张
		Duel.Draw(tp,1,REASON_EFFECT)
	else
		-- ●选最多有那只怪兽同调素材数量的对方场上表侧表示卡的效果直到回合结束时无效
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local g=Duel.SelectMatchingCard(tp,s.disfilter,tp,0,LOCATION_ONFIELD,1,maxc,nil)
		if g:GetCount()==0 then return end
		Duel.HintSelection(g)
		for tc in aux.Next(g) do
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			tc:RegisterEffect(e2)
		end
		Duel.AdjustInstantly()
	end
end
