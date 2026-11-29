-- 鬼八仙·玉残姑(ID:99849219)
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,99849227)

	-- 注册特召计数器，用于判断“发动的回合，自己不是不死族怪兽不能特殊召唤”
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)

	-- ①：召唤·特殊召唤成功的场合，送墓并降攻防
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e1_sp=e1:Clone()
	e1_sp:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1_sp)

	-- ②：自己的战斗阶段，墓地起跳并加攻破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_ATKCHANGE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_BATTLE_START+TIMING_BATTLE_STEP_END+TIMING_BATTLE_END)
	e2:SetCountLimit(1,id+10000)
	e2:SetCondition(s.spcon3)
	e2:SetTarget(s.sptg3)
	e2:SetOperation(s.spop3)
	c:RegisterEffect(e2)
end

-- ==================== 检测函数 ====================

-- 特召计数器过滤函数：只允许不死族怪兽特召
function s.counterfilter(c)
	return c:IsRace(RACE_ZOMBIE)
end

function s.discard_filter(c)
	return c:IsCode(99849227) or aux.IsCodeListed(c,99849227)
end

function s.has_discard_target(tp)
	return Duel.IsExistingMatchingCard(s.discard_filter,tp,LOCATION_HAND,0,1,nil)
end

function s.opp_monster_filter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end

function s.has_opp_monster(tp)
	return Duel.IsExistingMatchingCard(s.opp_monster_filter,tp,0,LOCATION_MZONE,1,nil)
end

-- 自肃限制函数
function s.sumlimit(e,c)
	return not c:IsRace(RACE_ZOMBIE)
end

-- ==================== ① 处理 ====================

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then 
		-- 检测本回合是否已经进行过非不死族特召
		return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
			and s.has_discard_target(tp) 
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
	if s.has_opp_monster(tp) then
		Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,nil,0,1-tp,LOCATION_MZONE)
		Duel.SetOperationInfo(0,CATEGORY_DEFCHANGE,nil,0,1-tp,LOCATION_MZONE)
	end
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not s.has_discard_target(tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.discard_filter,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()==0 then return end
	if Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end

	local ag=Duel.GetMatchingGroup(s.opp_monster_filter,tp,0,LOCATION_MZONE,nil)
	for tc in aux.Next(ag) do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
		e2:SetValue(0)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end

	-- 【优化点】：添加本回合自肃（替代了原有的决斗自肃）
	local e_limit=Effect.CreateEffect(c)
	e_limit:SetType(EFFECT_TYPE_FIELD)
	e_limit:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e_limit:SetDescription(aux.Stringid(id,2))
	e_limit:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e_limit:SetTargetRange(1,0)
	e_limit:SetTarget(s.sumlimit)
	e_limit:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e_limit,tp)
end

-- ==================== ② 处理 ====================

function s.zombie_filter(c)
	return c:IsFaceup() and c:IsRace(RACE_ZOMBIE)
end

function s.other_card_filter(c, exc)
	return c~=exc and c:IsOnField()
end

function s.spcon3(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	if not (ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE) then return false end
	if Duel.GetTurnPlayer()~=tp then return false end
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) then return false end
	
	-- 【优化点】：删除了“场上有非不死族存在则不能发动”的限制
	return true
end

function s.sptg3(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		-- 检测本回合是否已经进行过非不死族特召
		return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	if Duel.IsExistingMatchingCard(s.zombie_filter,tp,LOCATION_MZONE,0,1,nil) then
		Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,nil,0,tp,0)
	end
	if Duel.IsExistingMatchingCard(s.other_card_filter,tp,LOCATION_ONFIELD,0,1,nil,c) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_ONFIELD)
	end
end

function s.spop3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()

	-- 【优化点】：添加本回合自肃
	local e_limit=Effect.CreateEffect(c)
	e_limit:SetType(EFFECT_TYPE_FIELD)
	e_limit:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e_limit:SetDescription(aux.Stringid(id,2))
	e_limit:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e_limit:SetTargetRange(1,0)
	e_limit:SetTarget(s.sumlimit)
	e_limit:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e_limit,tp)

	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end

	local g=Duel.GetMatchingGroup(s.zombie_filter,tp,LOCATION_MZONE,0,nil)
	for tc in aux.Next(g) do
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(800)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e2)
	end

	if Duel.IsExistingMatchingCard(s.other_card_filter,tp,LOCATION_ONFIELD,0,1,nil,c)
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=Duel.SelectMatchingCard(tp,s.other_card_filter,tp,LOCATION_ONFIELD,0,1,1,nil,c)
		if dg:GetCount()>0 then
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end
end