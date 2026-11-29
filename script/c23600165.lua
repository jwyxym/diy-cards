--忘泉阳 无明断业
local s,id,o=GetID()
local SET_WANGQUAN=0xd87 --「忘泉」字段

function s.initial_effect(c)
	--融合召唤手续：属性不同的「忘泉」怪兽×3
	c:EnableReviveLimit()
	aux.AddFusionProcFunRep(c,s.ffilter,3,true)

	--①：自己·对方的战斗阶段内，这张卡不受对方的效果影响
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.bpcon)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)

	--①：自己·对方的战斗阶段内，在同1次的战斗阶段中可以作3次攻击
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_EXTRA_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.bpcon)
	e2:SetValue(2)
	c:RegisterEffect(e2)

	--②：双方回合1次，以自己墓地·除外1只「忘泉」怪兽为对象，回卡组并令己方海龙族攻守上升其等级×300
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE+CATEGORY_GRAVE_ACTION)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMING_DAMAGE_STEP+TIMING_SUMMON+TIMING_SPSUMMON+TIMING_MAIN_END+TIMING_END_PHASE)
	e3:SetCountLimit(1)
	e3:SetCondition(aux.dscon)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)

	--③：这张卡战斗破坏怪兽的场合必发，给与对方那只怪兽原本攻击力数值的伤害
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetCondition(aux.bdcon)
	e4:SetTarget(s.damtg)
	e4:SetOperation(s.damop)
	c:RegisterEffect(e4)
end

--融合素材属性分配校验（支持单属性与多属性怪兽）
function s.attrcheck(g,fc,used,idx)
	if idx>#g then return true end
	local attr=g[idx]:GetFusionAttribute(fc)
	for i=0,6 do
		local b=1<<i
		if attr&b~=0 and used&b==0 then
			if s.attrcheck(g,fc,used|b,idx+1) then return true end
		end
	end
	return false
end

--融合素材过滤：属性不同的「忘泉」怪兽×3
function s.ffilter(c,fc,sub,mg,sg)
	if not c:IsFusionSetCard(SET_WANGQUAN) then return false end
	if not sg then return true end
	local g={c}
	for tc in aux.Next(sg) do
		if tc~=c then table.insert(g,tc) end
	end
	return s.attrcheck(g,fc,0,1)
end

--①效果：处于自己·对方的战斗阶段内
function s.bpcon(e)
	local ph=Duel.GetCurrentPhase()
	return ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE
end

--①效果：不受对方效果影响
function s.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

--②效果：墓地·表侧除外「忘泉」怪兽过滤（须有等级）
function s.tdfilter(c)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsSetCard(SET_WANGQUAN) and c:IsType(TYPE_MONSTER) and c:IsLevelAbove(1) and c:IsAbleToDeck()
end

--②效果：自己场上表侧海龙族怪兽过滤
function s.atkfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_SEASERPENT)
end

--②效果：Target
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
		and Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end

--②效果：Operation
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		local lv=tc:GetLevel()
		if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
			and tc:IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
			local g=Duel.GetMatchingGroup(s.atkfilter,tp,LOCATION_MZONE,0,nil)
			if lv>0 and #g>0 then
				for sc in aux.Next(g) do
					local e1=Effect.CreateEffect(c)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_UPDATE_ATTACK)
					e1:SetValue(lv*300)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
					sc:RegisterEffect(e1)
					local e2=e1:Clone()
					e2:SetCode(EFFECT_UPDATE_DEFENSE)
					sc:RegisterEffect(e2)
				end
			end
		end
	end
end

--③效果：Target（不取战破怪兽对象，确保兼容衍生物、灵摆与防墓地移除）
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local bc=e:GetHandler():GetBattleTarget()
	local dam=bc:GetBaseAttack()
	if dam<0 then dam=0 end
	Duel.SetTargetPlayer(1-tp)
	Duel.SetTargetParam(dam)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end

--③效果：Operation
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Damage(p,d,REASON_EFFECT)
end