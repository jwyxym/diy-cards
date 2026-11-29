-- c12265009.lua
-- 雪松林中新旧迹 碑前无言万声情
local s,id,o=GetID()
function s.initial_effect(c)
	--规则上当作「赋辞」卡使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x52a4)
	c:RegisterEffect(e0)

	-- 【参考FA－ダーク・ナイト・ランサー原版结构】
	-- 基础素材：2只7星，种族不同；替代路线：1只12265006叠放
	aux.AddXyzProcedure(c,s.matfilter,7,2,s.ovfilter,aux.Stringid(id,0),2,s.xyzop)
	c:EnableReviveLimit()

	--① 特殊召唤成功时
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,122650091)
	e1:SetTarget(s.opt1tg)
	e1:SetOperation(s.opt1op)
	c:RegisterEffect(e1)

	--【修复：老内核仅EVENT_TO_DECK，删掉IsMonster、IsExtraDeckMonster报错函数】
	local e_mark=Effect.CreateEffect(c)
	e_mark:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_mark:SetCode(EVENT_TO_DECK)
	e_mark:SetOperation(s.markop)
	Duel.RegisterEffect(e_mark,0)

	--② 场上·墓地效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e2:SetCountLimit(1,122650092)
	e2:SetCondition(s.opt2con)
	e2:SetTarget(s.opt2tg)
	e2:SetOperation(s.opt2op)
	c:RegisterEffect(e2)
end

--===== 超量素材筛选 =====
function s.matfilter(c,e,tp,xyzc)
	return c:IsLevel(7) and c:IsCanBeXyzMaterial(xyzc)
end
function s.checkmat(c,sg,e,tp,xyzc)
	local tc=sg:GetFirst()
	return tc:GetRace()~=c:GetRace()
end

-- 替代叠放素材：12265006
function s.ovfilter(c)
	return c:IsFaceup() and c:IsCode(12265006)
end

-- xyzop：叠放召唤一回合只能一次（参考超银河眼光子嚎龙写法）
function s.xyzop(e,tp,chk)
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end

-- 回合标记：只要触发EVENT_TO_DECK直接打上标记，移除所有报错判断
function s.markop(e,tp,eg,ep,ev,re,r,rp)
	Duel.RegisterFlagEffect(0,id+1000,RESET_PHASE+PHASE_END,0,1)
end

-- ==================== ①效果 ====================
-- 筛选：手卡·卡组·魔陷区·墓地的赋辞魔陷
function s.monstergen_filter(c)
	return c:IsSetCard(0x52a4) and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and (c:IsLocation(LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE) or (c:IsLocation(LOCATION_SZONE) and c:IsFaceup()))
end

function s.opt1tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.monstergen_filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_SZONE+LOCATION_GRAVE,0,1,nil)
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsPlayerCanSpecialSummonMonster(tp,12265006,0x52a4,TYPES_EFFECT_TRAP_MONSTER,2100,1600,7,RACE_ILLUSION,ATTRIBUTE_WATER)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_SZONE+LOCATION_GRAVE)
end

function s.opt1op(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.monstergen_filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_SZONE+LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,12265006,0x52a4,TYPES_EFFECT_TRAP_MONSTER,2100,1600,7,RACE_ILLUSION,ATTRIBUTE_WATER) then return end

	-- 变成怪兽，卡名改为12265006，保留原本魔陷属性（当作魔法·陷阱卡）
	tc:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	Duel.SpecialSummon(tc, SUMMON_VALUE_SELF, tp, tp, true, false, POS_FACEUP_ATTACK)

	-- 修改卡名
	local ename=Effect.CreateEffect(e:GetHandler())
	ename:SetType(EFFECT_TYPE_SINGLE)
	ename:SetCode(EFFECT_CHANGE_CODE)
	ename:SetValue(12265006)
	ename:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(ename)

	-- 种族·属性·等级·攻防
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CHANGE_RACE)
	e1:SetValue(RACE_ILLUSION)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)

	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e2:SetValue(ATTRIBUTE_WATER)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e2)

	local e3=Effect.CreateEffect(e:GetHandler())
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CHANGE_LEVEL)
	e3:SetValue(7)
	e3:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e3)

	local e4=Effect.CreateEffect(e:GetHandler())
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_SET_BASE_ATTACK)
	e4:SetValue(2100)
	e4:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e4)

	local e5=Effect.CreateEffect(e:GetHandler())
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_SET_BASE_DEFENSE)
	e5:SetValue(1600)
	e5:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e5)

	-- 内嵌效果：自己·对方回合1次，解放自己，抽2，然后1张手卡回卡组最上
	local e6=Effect.CreateEffect(e:GetHandler())
	e6:SetDescription(aux.Stringid(id,3))
	e6:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetCode(EVENT_FREE_CHAIN)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCountLimit(1)
	e6:SetCost(s.innercost)
	e6:SetTarget(s.innertg)
	e6:SetOperation(s.innerop)
	e6:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e6)
end
-- 内嵌效果cost
function s.innercost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	Duel.Release(e:GetHandler(),REASON_COST)
end
function s.innertg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(2)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function s.innerop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	if Duel.Draw(p,d,REASON_EFFECT)==2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
	end
end

-- ==================== ②效果【修改后的条件】 ====================
-- 条件：本回合已经有卡回到卡组/额外卡组，此时卡的效果发动时发动
function s.opt2con(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return (c:IsLocation(LOCATION_MZONE) or c:IsLocation(LOCATION_GRAVE))
		and Duel.GetFlagEffect(0,id+1000)>0
end
-- 筛选：赋辞卡，按卡片自身规则决定去向
function s.tdfilter(c)
	return c:IsSetCard(0x52a4) and (c:IsAbleToDeck() or c:IsAbleToExtra())
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x52a4) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.opt2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,2,nil)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE)
end
function s.opt2op(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
	local g=Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,2,2,nil)
	if g:GetCount()<2 then return end
	local tc=g:GetFirst()
	while tc do
		if tc:IsAbleToExtra() and not tc:IsAbleToDeck() then
			-- 只能回额外的卡，送去额外
			Duel.SendtoExtraP(tc,nil,REASON_EFFECT)
		else
			-- 其余一律回卡组（主卡组怪兽/魔陷）
			Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
		tc=g:GetNext()
	end
	Duel.BreakEffect()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp)
	if sg:GetCount()>0 then
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
