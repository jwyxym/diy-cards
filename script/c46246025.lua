--Homticom · 四宫宁月
local s,id,o=GetID()
function s.initial_effect(c)
	--①：这张卡召唤·特殊召唤成功的场合才能发动。从卡组选1张「homticom」卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)

	--②-1：1回合1次，以场上1只同盟怪兽或者「homticom」怪兽为对象才能发动。场上这张卡作为装备卡给那只怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.eqcon2)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)

	--②-2：装备状态的这张卡特殊召唤（与②-1共享1回合1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)

	--同盟标准声明、装备对象限定与陷阱卡效果抗性
	if EFFECT_UNION_LIMIT then
		local e_ulim=Effect.CreateEffect(c)
		e_ulim:SetType(EFFECT_TYPE_SINGLE)
		e_ulim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_ulim:SetCode(EFFECT_UNION_LIMIT)
		e_ulim:SetValue(s.eqlimit)
		c:RegisterEffect(e_ulim)
	end
	local e_lim=Effect.CreateEffect(c)
	e_lim:SetType(EFFECT_TYPE_SINGLE)
	e_lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e_lim:SetCode(EFFECT_EQUIP_LIMIT)
	e_lim:SetCondition(aux.IsUnionState)
	e_lim:SetValue(s.eqlimit)
	c:RegisterEffect(e_lim)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_IMMUNE_EFFECT)
	e4:SetCondition(aux.IsUnionState)
	e4:SetValue(s.efilter)
	c:RegisterEffect(e4)
end

-- ==================== 效果 ① 召唤·特召成功从卡组检索「homticom」卡 ====================

function s.thfilter(c)
	return c:IsSetCard(0x69e) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ==================== 效果 ②-1 给场上同盟或「homticom」怪兽装备 ====================

function s.eqcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)==0
end

function s.eqfilter(c)
	return c:IsFaceup() and (c:IsType(TYPE_UNION) or c:IsSetCard(0x69e))
end

function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc~=c and s.eqfilter(chkc) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
end

function s.eqop(e,tp,eg,ep,ev,re,r,rp)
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

-- ==================== 效果 ②-2 装备状态的这张卡特殊召唤 ====================

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)==0 and aux.IsUnionState(e)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	c:RegisterFlagEffect(id,RESET_EVENT+(RESETS_STANDARD&~(RESET_TOFIELD|RESET_LEAVE))+RESET_PHASE+PHASE_END,0,1)
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)
end

-- ==================== 同盟装备对象限定与陷阱卡效果抗性 ====================

function s.eqlimit(e,c)
	return c:IsType(TYPE_UNION) or c:IsSetCard(0x69e)
end

function s.efilter(e,te)
	return te:IsActiveType(TYPE_TRAP)
end