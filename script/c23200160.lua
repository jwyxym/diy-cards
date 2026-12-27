--诺亚<神>阿佛落狄忒
local s,id,o=GetID()
function s.initial_effect(c)

	-- 这张卡不用「诺亚」卡的效果不能特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)

	-- ① 手卡存在才能发动：解放手卡·场上合计12星「诺亚」怪兽，当作仪式召唤特召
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

	-- ② 对方把魔法·陷阱·怪兽效果发动时：发动无效并破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.negcon)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)

	-- ③ 只要这张卡在怪兽区域存在，自己的魔陷区表侧表示卡不会被效果破坏
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_SZONE,0)
	e3:SetTarget(aux.TargetBoolFunction(Card.IsFaceup))
	e3:SetValue(1)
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
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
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

-- ② 无效并破坏
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and Duel.IsChainDisablable(ev)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Destroy(re:GetHandler(),REASON_EFFECT)
	end
end