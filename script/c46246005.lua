--Homticom · 蕾叶&心玖
local s,id,o=GetID()
function s.initial_effect(c)
	--融合召唤手续：「须贺蕾叶」怪兽+「homticom」怪兽+光属性同盟怪兽
	c:EnableReviveLimit()
	aux.AddFusionProcMix(c,true,false,aux.FilterBoolFunction(Card.IsFusionSetCard,0x47c),aux.FilterBoolFunction(Card.IsFusionSetCard,0x69e),s.mfilter3)

	--这张卡不用融合召唤不能从额外卡组特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)

	--①：场上有这张卡以外的怪兽特殊召唤成功的场合才能发动。选墓地1只「homticom」怪兽回到手卡・当做使用自身的效果给这张卡装备。（1回合最多发动2次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_EQUIP+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(2)
	e1:SetCondition(s.eqcon)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)

	--②：对方把怪兽的效果发动时才能发动。那个效果无效。那之后，可以把自己魔法陷阱区域的1只同盟怪兽卡特殊召唤，进行1次同调召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)

	--③：融合召唤的这张卡从场上离开的场合才能发动。选墓地1只「homticom」融合怪兽特殊召唤。那之后，可以再选墓地1张「homticom」魔法·陷阱卡在自己场上盖放。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,5))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCountLimit(1,id+o*100)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end

-- ==================== 融合素材与召唤限制 ====================

function s.mfilter3(c)
	return c:IsFusionAttribute(ATTRIBUTE_LIGHT) and c:IsFusionType(TYPE_UNION)
end

function s.splimit(e,se,sp,st)
	return not e:GetHandler():IsLocation(LOCATION_EXTRA) or aux.fuslimit(e,se,sp,st)
end

-- ==================== 效果 ① 特召诱发回收或同盟装备 ====================

function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(aux.TRUE,1,e:GetHandler())
end

function s.eqable(c,mc,tp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not mc or mc:IsFacedown() or not mc:IsLocation(LOCATION_MZONE) then
		return false
	end
	if c:IsForbidden() or not c:CheckUniqueOnField(tp) then return false end
	if c:IsType(TYPE_UNION) then
		--兼容新旧版同盟限制校验
		if c.CheckUnionTarget and EFFECT_UNION_LIMIT and c:IsHasEffect(EFFECT_UNION_LIMIT) then
			return c:CheckUnionTarget(mc) and aux.CheckUnionEquip(c,mc)
		end
		return aux.CheckUnionEquip(c,mc)
	end
	return true
end

function s.eqfilter(c,mc,tp)
	return c:IsSetCard(0x69e) and c:IsType(TYPE_MONSTER) and (c:IsAbleToHand() or s.eqable(c,mc,tp))
end

function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE,0,1,nil,e:GetHandler(),tp) end
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)
end

function s.eqlimit(e,c)
	return e:GetOwner()==c
end

function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local mc=(c:IsRelateToEffect(e) and c:IsFaceup()) and c or nil
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_GRAVE,0,1,1,nil,mc,tp)
	local tc=g:GetFirst()
	if not tc then return end
	local b1=tc:IsAbleToHand()
	local b2=mc~=nil and s.eqable(tc,mc,tp)
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
	elseif b1 then
		op=0
	elseif b2 then
		op=1
	else
		return
	end
	if op==0 then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	else
		if Duel.Equip(tp,tc,c) then
			if tc:IsType(TYPE_UNION) then
				aux.SetUnionState(tc)
			else
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_UNION_STATUS)
				e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2)
			end
			--若同盟辅助未自带装备对象限制，则补全标准装备限制防止离场异常
			if not tc:IsHasEffect(EFFECT_EQUIP_LIMIT) then
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_OWNER_RELATE+EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(s.eqlimit)
				tc:RegisterEffect(e1)
			end
		end
	end
end

-- ==================== 效果 ② 无效对方怪兽效果 + 特召魔陷区同盟进行同调 ====================

function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		and rp==1-tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainDisablable(ev)
end

function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,tp,LOCATION_SZONE+LOCATION_EXTRA)
end

function s.spufilter(c,e,tp)
	return c:IsFaceup() and (c:IsType(TYPE_UNION) or c:GetOriginalType()&TYPE_UNION~=0)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.disop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateEffect(ev) then
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spufilter,tp,LOCATION_SZONE,0,1,nil,e,tp)
			and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local g=Duel.SelectMatchingCard(tp,s.spufilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
			if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
				--刷新场上状态（确保失去装备影响后的等级/调整信息实时更新），随后进行1次同调召唤
				Duel.AdjustAll()
				local syg=Duel.GetMatchingGroup(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,nil,nil)
				if #syg>0 then
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
					local sc=syg:Select(tp,1,1,nil):GetFirst()
					Duel.SynchroSummon(tp,sc,nil)
				end
			end
		end
	end
end

-- ==================== 效果 ③ 融合召唤离场复活本家融合 + 盖放墓地本家魔陷 ====================

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsSummonType(SUMMON_TYPE_FUSION)
end

function s.fgfilter(c,e,tp)
	return c:IsSetCard(0x69e) and c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.setfilter(c)
	return c:IsSetCard(0x69e) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.fgfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.fgfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		local stg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.setfilter),tp,LOCATION_GRAVE,0,nil)
		if #stg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,6)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
			local tc=stg:Select(tp,1,1,nil)
			Duel.SSet(tp,tc)
		end
	end
end