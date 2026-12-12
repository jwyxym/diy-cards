--Homticom · 矢仓蓬咲
local s,id,o=GetID()
function s.initial_effect(c)
	--①：自己主要阶段把这张卡送去墓地才能发动。自己装备状态的1只同盟怪兽特殊召唤。（卡名1回合1次，剔除魔陷区）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost1)
	e1:SetTarget(s.sptg1)
	e1:SetOperation(s.spop1)
	c:RegisterEffect(e1)

	--②-1：1回合1次，这张卡当作攻击力上升400的装备卡给自己场上的「homticom」怪兽装备。（仅限怪兽区发动）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.eqcon2)
	e2:SetTarget(s.eqtg2)
	e2:SetOperation(s.eqop2)
	c:RegisterEffect(e2)

	--②-2：装备状态的这张卡特殊召唤（与②-1共享1回合1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.spcon2)
	e3:SetTarget(s.sptg2)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)

	--同盟标准声明与+400攻击力（兼容新版aux.SetUnionState及卡组直接装备）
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
	local e_atk=Effect.CreateEffect(c)
	e_atk:SetType(EFFECT_TYPE_EQUIP)
	e_atk:SetCode(EFFECT_UPDATE_ATTACK)
	e_atk:SetCondition(aux.IsUnionState)
	e_atk:SetValue(400)
	c:RegisterEffect(e_atk)

	--③：装备这张卡的怪兽获得以下效果。●这张卡不会成为攻击·对方效果的对象（自己场上只有适用了这个效果的怪兽存在的状态中对方的攻击变成对自己的直接攻击。）
	local e3a=Effect.CreateEffect(c)
	e3a:SetType(EFFECT_TYPE_SINGLE)
	e3a:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3a:SetCode(EFFECT_IGNORE_BATTLE_TARGET)
	e3a:SetRange(LOCATION_MZONE)
	e3a:SetValue(aux.imval1)
	local e3b=Effect.CreateEffect(c)
	e3b:SetType(EFFECT_TYPE_SINGLE)
	e3b:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3b:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3b:SetRange(LOCATION_MZONE)
	e3b:SetValue(aux.tgoval)
	local e4a=Effect.CreateEffect(c)
	e4a:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e4a:SetRange(LOCATION_SZONE)
	e4a:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e4a:SetTarget(s.eftg)
	e4a:SetLabelObject(e3a)
	c:RegisterEffect(e4a)
	local e4b=e4a:Clone()
	e4b:SetLabelObject(e3b)
	c:RegisterEffect(e4b)
end

-- ==================== 效果 ① 送墓特召自己装备状态的同盟怪兽 ====================

function s.spfilter1(c,e,tp)
	return c:IsFaceup() and c:GetEquipTarget()~=nil
		and (c:IsType(TYPE_UNION) or c:GetOriginalType()&TYPE_UNION~=0)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.spcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
		and Duel.IsExistingMatchingCard(s.spfilter1,tp,LOCATION_SZONE,0,1,c,e,tp) end
	Duel.SendtoGrave(c,REASON_COST)
end

function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_SZONE)
end

function s.spop1(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter1,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

-- ==================== 效果 ②-1 给己方「homticom」怪兽装备（+400攻击力） ====================

function s.eqcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id+o*100)==0
end

function s.eqtgfilter2(c)
	return c:IsFaceup() and c:IsSetCard(0x69e)
end

function s.eqtg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=c and s.eqtgfilter2(chkc) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		and Duel.IsExistingTarget(s.eqtgfilter2,tp,LOCATION_MZONE,0,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.eqtgfilter2,tp,LOCATION_MZONE,0,1,1,c)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
end

function s.eqlimit(e,c)
	return c:IsSetCard(0x69e)
end

function s.eqop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc or not tc:IsRelateToEffect(e) or tc:IsFacedown() then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsForbidden() or not c:CheckUniqueOnField(tp) then return end
	c:RegisterFlagEffect(id+o*100,RESET_EVENT+(RESETS_STANDARD&~(RESET_TOFIELD|RESET_LEAVE))+RESET_PHASE+PHASE_END,0,1)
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

function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id+o*100)==0 and aux.IsUnionState(e)
end

function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	c:RegisterFlagEffect(id+o*100,RESET_EVENT+(RESETS_STANDARD&~(RESET_TOFIELD|RESET_LEAVE))+RESET_PHASE+PHASE_END,0,1)
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)
end

-- ==================== 效果 ③ 赋予装备怪兽攻击无视·取对象抗性 ====================

function s.eftg(e,c)
	return e:GetHandler():GetEquipTarget()==c
end