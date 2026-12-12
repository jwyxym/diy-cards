--Homticom · 梅里千樱梨
local s,id,o=GetID()
function s.initial_effect(c)
	--①-1：1回合1次，以自己场上1只怪兽为对象才能发动。这张卡当作攻击力上升1000的装备卡给那只怪兽装备。（仅限场上发动）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.uncon)
	e1:SetTarget(s.untg)
	e1:SetOperation(s.unop)
	c:RegisterEffect(e1)

	--①-2：装备状态的这张卡特殊召唤（与①-1共享1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.spcon1)
	e2:SetTarget(s.sptg1)
	e2:SetOperation(s.spop1)
	c:RegisterEffect(e2)

	--②：魔法陷阱区域的装备卡从场上离开的场合才能发动。墓地存在的这张卡特殊召唤。那之后，可以选自己墓地1张「homticom」魔法·陷阱卡在场上盖放。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,4))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.spcon2)
	e3:SetTarget(s.sptg2)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)

	--同盟标准声明：兼容新版utility.lua的aux.SetUnionState及《须贺蕾叶》等卡组装备
	if EFFECT_UNION_LIMIT then
		local e_ulim=Effect.CreateEffect(c)
		e_ulim:SetType(EFFECT_TYPE_SINGLE)
		e_ulim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_ulim:SetCode(EFFECT_UNION_LIMIT)
		e_ulim:SetValue(aux.TRUE)
		c:RegisterEffect(e_ulim)
	end
	local e_lim=Effect.CreateEffect(c)
	e_lim:SetType(EFFECT_TYPE_SINGLE)
	e_lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e_lim:SetCode(EFFECT_EQUIP_LIMIT)
	e_lim:SetCondition(aux.IsUnionState)
	e_lim:SetValue(aux.TRUE)
	c:RegisterEffect(e_lim)
	local e_atk=Effect.CreateEffect(c)
	e_atk:SetType(EFFECT_TYPE_EQUIP)
	e_atk:SetCode(EFFECT_UPDATE_ATTACK)
	e_atk:SetCondition(aux.IsUnionState)
	e_atk:SetValue(1000)
	c:RegisterEffect(e_atk)
end

-- ==================== 效果 ①-1 场上给己方怪兽装备（+1000攻击力） ====================

function s.uncon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)==0
end

function s.untg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=c and chkc:IsFaceup() end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,c)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
end

function s.unop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc or not tc:IsRelateToEffect(e) or tc:IsFacedown() then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsForbidden() or not c:CheckUniqueOnField(tp) then return end
	c:RegisterFlagEffect(id,RESET_EVENT+(RESETS_STANDARD&~(RESET_TOFIELD|RESET_LEAVE))+RESET_PHASE+PHASE_END,0,1)
	if Duel.Equip(tp,c,tc) then
		aux.SetUnionState(c)
		if not c:IsHasEffect(EFFECT_UNION_STATUS) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UNION_STATUS)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			c:RegisterEffect(e1)
		end
	end
end

-- ==================== 效果 ①-2 装备状态的这张卡特殊召唤 ====================

function s.spcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)==0 and aux.IsUnionState(e)
end

function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	c:RegisterFlagEffect(id,RESET_EVENT+(RESETS_STANDARD&~(RESET_TOFIELD|RESET_LEAVE))+RESET_PHASE+PHASE_END,0,1)
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)
end

-- ==================== 效果 ② 魔陷区装备卡离场时墓地苏生 + 可盖放本家魔陷 ====================

function s.cfilter2(c)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousLocation(LOCATION_SZONE)
		and c:GetPreviousTypeOnField()&TYPE_EQUIP~=0
end

function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter2,1,nil)
end

function s.setfilter2(c)
	return c:IsSetCard(0x69e) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end

function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
end

function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.setfilter2),tp,LOCATION_GRAVE,0,nil)
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
			local sg=g:Select(tp,1,1,nil)
			Duel.SSet(tp,sg)
		end
	end
end