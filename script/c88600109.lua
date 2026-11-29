-- 处刑曲・轮辇炎炽车 (Passcode: 88600109)
local s,id=GetID()
local SET_EXECUTION_TUNE    = 0x777    -- 「处刑曲」字段代码
local TOKEN_CHARRED_REMAINS = 88600113 -- 「烧焦残骸衍生物」卡号

function s.initial_effect(c)
	-- ①：对方从额外特召时发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_RELEASE+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN+CATEGORY_DISABLE+CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.actcon)
	e1:SetTarget(s.acttg)
	e1:SetOperation(s.actop)
	c:RegisterEffect(e1)

	-- ②：墓地除外自身，除外的「处刑曲」陷阱卡回到墓地
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(aux.exccon)
	e2:SetCost(s.bfgcost)
	e2:SetTarget(s.rttg)
	e2:SetOperation(s.rtop)
	c:RegisterEffect(e2)
end

-- ==================== 自定义 bfgcost ====================

function s.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

-- ==================== 效果 ① 相关逻辑（未改动） ====================

function s.exfilter(c,p)
	return c:IsSummonPlayer(p) and c:IsSummonLocation(LOCATION_EXTRA)
end

function s.nonplfilter(c)
	return not (c:IsFaceup() and c:IsType(TYPE_PENDULUM+TYPE_LINK))
end

function s.actcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.exfilter,1,nil,1-tp)
		and not Duel.IsExistingMatchingCard(s.nonplfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(Card.IsReleasableByEffect,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_RELEASE,nil,1,0,LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,3,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

function s.pfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end

function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	return re:GetHandlerPlayer()==1-tp and re:IsActiveType(TYPE_MONSTER)
		and Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.damop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	Duel.Damage(1-tp,600,REASON_EFFECT)
end

function s.actop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,Card.IsReleasableByEffect,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	if #g==0 or Duel.Release(g,REASON_EFFECT)==0 then return end

	Duel.BreakEffect()

	local oppo=1-tp
	local can_sp = Duel.GetLocationCount(oppo,LOCATION_MZONE)>=3
		and not Duel.IsPlayerAffectedByEffect(oppo,CARD_BLUEEYES_SPIRIT)
		and Duel.IsPlayerCanSpecialSummonMonster(oppo,TOKEN_CHARRED_REMAINS,0,TYPE_MONSTER+TYPE_TOKEN,0,0,1,RACE_PYRO,ATTRIBUTE_DARK,POS_FACEUP,oppo)

	local sp_success=false
	if can_sp then
		local ct=0
		for i=1,3 do
			local token=Duel.CreateToken(oppo,TOKEN_CHARRED_REMAINS)
			if Duel.SpecialSummonStep(token,0,oppo,oppo,false,false,POS_FACEUP) then
				ct=ct+1
			end
		end
		Duel.SpecialSummonComplete()
		sp_success=(ct==3)
	end

	if not sp_success then
		local dg=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		for tc in aux.Next(dg) do
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
		end
		local destg=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
		if #destg>0 then
			Duel.Destroy(destg,REASON_EFFECT)
		end
	end

	local e3=Effect.CreateEffect(e:GetHandler())
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAINING)
	e3:SetReset(RESET_PHASE+PHASE_END)
	e3:SetCondition(s.damcon)
	e3:SetOperation(s.damop)
	Duel.RegisterEffect(e3,tp)
end

-- ==================== 效果 ② 相关逻辑（已修正） ====================

function s.rtfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_EXECUTION_TUNE) and c:IsType(TYPE_TRAP)
end

function s.rttg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		-- ✅ 排除自身，找其他除外的「处刑曲」陷阱
		return Duel.IsExistingMatchingCard(s.rtfilter,tp,LOCATION_REMOVED,0,1,c)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_REMOVED)
end

function s.rtop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ✅ 修正：LOCATION_REMOVED（原来是 LOCATION_REMOONE）
	local g=Duel.GetMatchingGroup(s.rtfilter,tp,LOCATION_REMOVED,0,c)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=g:Select(tp,1,#g,nil)
	if #sg>0 then
		-- ✅ 去掉 REASON_RETURN，陷阱回GY用 REASON_EFFECT 即可
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end
