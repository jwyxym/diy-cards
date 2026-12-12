--属于我们的family!
local s,id,o=GetID()
function s.initial_effect(c)
	--这个卡名在规则上也当作「homticom」卡使用
	local e_set=Effect.CreateEffect(c)
	e_set:SetType(EFFECT_TYPE_SINGLE)
	e_set:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e_set:SetCode(EFFECT_ADD_SETCODE)
	e_set:SetValue(0x69e)
	c:RegisterEffect(e_set)

	--这个卡名的卡1回合只能发动1张
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e0)

	--①：1回合最多2次，自己主要阶段才能发动。选手卡·墓地1只「homticom」怪兽当作自身的效果给自己场上的怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_EQUIP+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCountLimit(2)
	e1:SetTarget(s.eqtg1)
	e1:SetOperation(s.eqop1)
	c:RegisterEffect(e1)

	--②：1回合最多2次，自己用「homticom」为素材把额外卡组的怪兽特殊召唤成功的场合才能发动。选墓地1张「homticom」魔法·陷阱卡在自己场上盖放(自己场上存在同盟怪兽或者融合怪兽的场合，1回合1次盖放的卡也可以从卡组选择)。这个卡名的这个效果1回合各能把卡组·墓地的卡盖放1次。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(2)
	e2:SetCondition(s.setcon2)
	e2:SetTarget(s.settg2)
	e2:SetOperation(s.setop2)
	c:RegisterEffect(e2)

	--③：自己的结束阶段才能发动。选自己场上·墓地·除外状态最多3张「homticom」卡回到卡组·额外卡组，把3张卡回到卡组的场合，下次回合的结束阶段前，自己场上的怪兽1回合各有1次，不会被战斗·效果破坏
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.tdcon3)
	e3:SetTarget(s.tdtg3)
	e3:SetOperation(s.tdop3)
	c:RegisterEffect(e3)
end

--公共装备限制函数：以目标怪兽为Owner
function s.eqlimit(e,c)
	return e:GetOwner()==c
end

-- ==================== 效果 ① 选手卡·墓地「homticom」怪兽当作自身效果装备 ====================

function s.eqmcfilter(mc,ec,tp)
	if not (mc:IsLocation(LOCATION_MZONE) and mc:IsControler(tp) and mc:IsFaceup()) then return false end
	if ec.CheckUnionTarget and EFFECT_UNION_LIMIT and ec:IsHasEffect(EFFECT_UNION_LIMIT) then
		if not ec:CheckUnionTarget(mc) then return false end
	end
	if ec.old_union then
		return aux.CheckUnionEquip(ec,mc)
	end
	return true
end

function s.eqfilter1(c,tp)
	return c:IsSetCard(0x69e) and c:IsType(TYPE_MONSTER)
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		and Duel.IsExistingMatchingCard(s.eqmcfilter,tp,LOCATION_MZONE,0,1,nil,c,tp)
end

function s.eqtg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.eqfilter1,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,tp) end
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
end

function s.eqop1(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local ec=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter1),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
	if not ec then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local mc=Duel.SelectMatchingCard(tp,s.eqmcfilter,tp,LOCATION_MZONE,0,1,1,nil,ec,tp):GetFirst()
	if mc and Duel.Equip(tp,ec,mc) then
		--【核心修复】Duel.Equip后ec:GetType()已变为装备魔法类型，必须以GetOriginalType()判断是否原本为同盟怪兽
		if (ec:GetOriginalType()&TYPE_UNION)~=0 then
			aux.SetUnionState(ec)
			if not ec:IsHasEffect(EFFECT_UNION_STATUS) then
				local e_us=Effect.CreateEffect(mc)
				e_us:SetType(EFFECT_TYPE_SINGLE)
				e_us:SetCode(EFFECT_UNION_STATUS)
				e_us:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e_us:SetReset(RESET_EVENT+RESETS_STANDARD)
				ec:RegisterEffect(e_us)
			end
		end
		if not ec:IsHasEffect(EFFECT_EQUIP_LIMIT) then
			local e1=Effect.CreateEffect(mc)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE+EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(s.eqlimit)
			ec:RegisterEffect(e1)
		end
	end
end

-- ==================== 效果 ② 额外特召时盖放墓地本家魔陷（有同盟/融合时也可从卡组选） ====================

function s.spconfilter2(c,tp)
	if not (c:IsSummonPlayer(tp) and c:IsSummonLocation(LOCATION_EXTRA)) then return false end
	local mg=c:GetMaterial()
	return mg and mg:IsExists(Card.IsSetCard,1,nil,0x69e)
end

function s.setcon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spconfilter2,1,nil,tp)
end

function s.cfilter_uf(c)
	return c:IsFaceup() and c:IsType(TYPE_UNION+TYPE_FUSION)
end

function s.setfilter2(c)
	return c:IsSetCard(0x69e) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end

function s.get_set_loc(tp)
	local loc=0
	if Duel.GetFlagEffect(tp,id)==0 and Duel.IsExistingMatchingCard(s.cfilter_uf,tp,LOCATION_MZONE,0,1,nil) then
		loc=loc+LOCATION_DECK
	end
	if Duel.GetFlagEffect(tp,id+o*100)==0 then
		loc=loc+LOCATION_GRAVE
	end
	return loc
end

function s.settg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=s.get_set_loc(tp)
	if chk==0 then return loc~=0 and Duel.IsExistingMatchingCard(s.setfilter2,tp,loc,0,1,nil) end
	if (loc&LOCATION_GRAVE)~=0 then
		e:SetCategory(CATEGORY_LEAVE_GRAVE)
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
	else
		e:SetCategory(0)
	end
end

function s.setop2(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	local loc=s.get_set_loc(tp)
	if loc==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter2),tp,loc,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		if tc:IsLocation(LOCATION_DECK) then
			Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
		elseif tc:IsLocation(LOCATION_GRAVE) then
			Duel.RegisterFlagEffect(tp,id+o*100,RESET_PHASE+PHASE_END,0,1)
		end
		Duel.SSet(tp,tc)
	end
end

-- ==================== 效果 ③ 自己结束阶段回收最多3张本家卡（回3张赋予下回合结束前各1次防破） ====================

function s.tdcon3(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp
end

function s.tdfilter3(c)
	return c:IsSetCard(0x69e) and (not c:IsLocation(LOCATION_ONFIELD+LOCATION_REMOVED) or c:IsFaceup())
		and c:IsAbleToDeck()
end

function s.tdtg3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter3,tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
end

function s.indct(e,re,r,rp)
	if (r&(REASON_BATTLE+REASON_EFFECT))~=0 then
		return 1
	else
		return 0
	end
end

function s.tdop3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter3),tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,1,math.min(3,#g),nil)
	Duel.HintSelection(sg)
	local ct=Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	if ct==3 and Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_EXTRA)==3 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetValue(s.indct)
		e1:SetReset(RESET_PHASE+PHASE_END,2)
		Duel.RegisterEffect(e1,tp)
	end
end