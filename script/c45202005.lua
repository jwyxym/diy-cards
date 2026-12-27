--记录死亡的笔记本
local s,id=GetID()

function s.initial_effect(c)
	-- 卡的发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- ①：以自己场上·墓地的1只怪兽为对象才能发动。那只怪兽当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_SZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ②：把自己场上的1张卡解放才能发动。宣言1个怪兽的卡名，这个回合的结束阶段，宣言的怪兽在对方场上存在的场合，对方玩家必须把那张卡里侧表示除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+100)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

-- ==================== ① ====================
function s.tg1filter(c)
	return c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and chkc:IsControler(tp) and s.tg1filter(chkc) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(s.tg1filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g=Duel.SelectTarget(tp,s.tg1filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end

-- ==================== ② ====================
function s.cost2filter(c,hc)
	return c:IsReleasable() and c~=hc
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 自己场上的1张卡（怪兽·魔法·陷阱，含盖放的卡）解放；不能解放这张卡自身
	-- 注意：CheckReleaseGroup 只列出怪兽区域的卡，所以这里用 SelectMatchingCard 扫描整个场上
	if chk==0 then return Duel.IsExistingMatchingCard(s.cost2filter,tp,LOCATION_ONFIELD,0,1,nil,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,s.cost2filter,tp,LOCATION_ONFIELD,0,1,1,nil,c)
	Duel.Release(g,REASON_COST)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)
	local ac=Duel.AnnounceCard(tp,TYPE_MONSTER,OPCODE_ISTYPE)
	e:GetHandler():SetHint(CHINT_CARD,ac)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetLabel(ac)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetOperation(s.rmop)
	Duel.RegisterEffect(e1,tp)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 宣言的怪兽在对方场上（含魔法与陷阱区域、灵摆区域、当作永续魔法卡的怪兽）存在的场合，
	-- 对方玩家必须把那张卡里侧表示除外（对玩家效果：用 REASON_RULE、由对方玩家执行，全抗也吃）
	if not Duel.IsPlayerCanRemove(1-tp) then return end
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,0,LOCATION_ONFIELD,nil,e:GetLabel(),1-tp)
	if g:GetCount()>0 then
		Duel.Remove(g,POS_FACEDOWN,REASON_RULE,1-tp)
	end
end
function s.rmfilter(c,code,playerid)
	return c:IsCode(code) and c:IsAbleToRemove(playerid,POS_FACEDOWN,REASON_RULE)
end

return s
