--诺亚<神>莫拉娜
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,23200145,23200150)
	-- 不写 c:EnableReviveLimit()，避免内置仪式限制挡住「诺亚」卡效果特召

	-- 这张卡不用「诺亚」卡的效果不能特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)

	-- ① 手卡存在才能发动：解放手卡·场上合计12星「诺亚」怪兽，
	--   这张卡当作仪式召唤作特殊召唤；这个回合自己不能把「诺亚」怪兽以外的怪兽效果发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_RELEASE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	-- ② 特殊召唤的场合：从手卡·卡组·墓地同时把「古塔雷斯」和「杰斯雷」当作仪式召唤特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sp2tg)
	e2:SetOperation(s.sp2op)
	c:RegisterEffect(e2)

	-- ③ 自己·对方回合：以除外状态1张「诺亚」卡为对象，那张卡回到卡组，场上1张卡的效果直到回合结束时无效
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
end

function s.noahcard(c)
	return c:IsSetCard(0x232) or c:IsSetCard(0x1232)
end

-- 只有「诺亚」卡的效果才能特殊召唤
function s.splimit(e,se,sp,st)
	if st&SUMMON_TYPE_RITUAL~=0 then
		if se and se:GetHandler() and s.noahcard(se:GetHandler()) then
			return true
		end
		local ev=Duel.GetCurrentChain()
		if ev>0 then
			local te=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_EFFECT)
			if te and te:GetHandler() and s.noahcard(te:GetHandler()) then
				return true
			end
		end
		return false
	end
	return se and se:GetHandler() and s.noahcard(se:GetHandler())
end

-- ① 合计12星解放
function s.costfilter(c,e)
	return c~=e:GetHandler()
		and s.noahcard(c)
		and c:IsType(TYPE_MONSTER)
		and c:GetLevel()>0
		and (c:IsLocation(LOCATION_HAND) or c:IsReleasable())
end
function s.can_sum(mg,target)
	if target<0 then return false end
	local dp={[0]=true}
	for tc in aux.Next(mg) do
		local lv=tc:GetLevel()
		if lv>0 and lv<=target then
			for i=target,lv,-1 do
				if dp[i-lv] then dp[i]=true end
			end
		end
	end
	return dp[target]==true
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,e)
		return s.can_sum(mg,12)
	end
	local mg=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,e)
	local g=Group.CreateGroup()
	local sum=12
	while sum>0 do
		local f=function(tc)
			if tc:GetLevel()>sum then return false end
			local mg2=mg:Clone()
			mg2:RemoveCard(tc)
			return s.can_sum(mg2,sum-tc:GetLevel())
		end
		local sg=mg:Filter(f,nil)
		if #sg==0 then break end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		if not tc then break end
		g:AddCard(tc)
		mg:RemoveCard(tc)
		sum=sum-tc:GetLevel()
	end
	Duel.Release(g,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if (c:IsRelateToEffect(e) or c:IsLocation(LOCATION_HAND))
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		if Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)>0 then
			c:CompleteProcedure()
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetCode(EFFECT_CANNOT_ACTIVATE)
			e1:SetTargetRange(1,0)
			e1:SetValue(s.actlimit)
			e1:SetReset(RESET_PHASE+PHASE_END)
			Duel.RegisterEffect(e1,tp)
		end
	end
end
function s.actlimit(e,re,rp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and not s.noahcard(rc)
end

-- ② 同时召唤「古塔雷斯」与「杰斯雷」
function s.sp2filter(c,e,tp,code)
	return c:IsCode(code)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false)
end
function s.sp2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2
			and Duel.IsExistingMatchingCard(s.sp2filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp,23200145)
			and Duel.IsExistingMatchingCard(s.sp2filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp,23200150)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
function s.sp2op(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	local g=Group.CreateGroup()
	local codes={23200145,23200150}
	for _,code in ipairs(codes) do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.sp2filter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp,code)
		if #sg>0 then
			g:Merge(sg)
		end
	end
	if #g==2 then
		local ct=Duel.SpecialSummon(g,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)
		if ct>0 then
			for tc in aux.Next(g) do
				if tc:IsLocation(LOCATION_MZONE) then
					tc:CompleteProcedure()
				end
			end
		end
	end
end

-- ③
function s.tdfilter(c)
	return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()
		and s.noahcard(c) and c:IsAbleToDeck()
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	if chk==0 then
		return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_REMOVED,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if #g>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local sc=g:Select(tp,1,1,nil):GetFirst()
		if sc then
			Duel.NegateRelatedChain(sc,RESET_TURN_SET)
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e1)
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e2)
		end
	end
end