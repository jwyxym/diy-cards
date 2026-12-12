local s,id,o=GetID()
function s.initial_effect(c)
	local proc=aux.AddLinkProcedure(c,s.lfilter,2,2)
	c:EnableReviveLimit()
	-- 1回合只能从额外卡组连接召唤1次：在连接召唤手续的条件里检查
	local oldcon=proc:GetCondition()
	proc:SetCondition(function(e,lc,og,lmat,min,max)
		if lc and Duel.GetFlagEffect(lc:GetControler(),id)>0 then return false end
		return oldcon(e,lc,og,lmat,min,max)
	end)
	-- 只能从额外卡组以连接召唤方式特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)
	-- 记录本回合已从额外卡组连接召唤
	local e_reg=Effect.CreateEffect(c)
	e_reg:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e_reg:SetCode(EVENT_SPSUMMON_SUCCESS)
	e_reg:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e_reg:SetOperation(s.splimit_reg)
	c:RegisterEffect(e_reg)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_LINK_MATERIAL)
	e1:SetRange(LOCATION_EXTRA+LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_SZONE,0)
	e1:SetTarget(s.matfilter)
	e1:SetValue(s.matval)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetTarget(s.placetg)
	e2:SetOperation(s.placeop)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_HAND)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end

function s.splimit(e,se,sp,st)
	-- 从额外卡组只能连接召唤；从其他区域可以被卡片效果特殊召唤
	if e:GetHandler():IsLocation(LOCATION_EXTRA) then
		return bit.band(st,SUMMON_TYPE_LINK)==SUMMON_TYPE_LINK
	end
	return true
end

function s.splimit_reg(e,tp,eg,ep,ev,re,r,rp)
	-- 只有连接召唤才消耗“1回合1次”
	local c=e:GetHandler()
	if c:IsSummonType(SUMMON_TYPE_LINK) then
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
	end
end

function s.lfilter(c)
	return c:IsSetCard(0x2bee)
end
function s.matfilter(e,c)
	return c:IsSetCard(0x2bee) and (c:GetOriginalType()&TYPE_MONSTER)~=0
end
function s.matval(e,lc,mg,c,tp)
	if e:GetHandler()~=lc then return false,nil end
	if not c:IsLocation(LOCATION_SZONE) then return false,nil end
	if not s.matfilter(e,c) then return false,nil end
	if c:IsFacedown() then return false,nil end
	return true,true
end

function s.place_as_contspell(tc,tp)
	if not tc or tc:IsForbidden() then return false end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return false end
	if not Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return false end
	local e1=Effect.CreateEffect(tc)
	e1:SetCode(EFFECT_CHANGE_TYPE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
	tc:RegisterEffect(e1)
	return true
end

function s.pfilter(c)
	if not c:IsSetCard(0x2bee) then return false end
	if (c:GetOriginalType()&TYPE_MONSTER)==0 then return false end
	if c:IsLocation(LOCATION_SZONE) then return false end
	if c:IsLocation(LOCATION_ONFIELD) then return c:IsFaceup() end
	return true
end
function s.placetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.pfilter,tp,
				LOCATION_HAND+LOCATION_ONFIELD+LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,0,1-tp,LOCATION_ONFIELD)
end
function s.placeop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.pfilter),tp,
		LOCATION_HAND+LOCATION_ONFIELD+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()<=0 then return end
	local tc=g:GetFirst()
	local from_hand_or_field=tc:IsLocation(LOCATION_HAND+LOCATION_ONFIELD)
	if not s.place_as_contspell(tc,tp) then return end
	if from_hand_or_field and Duel.IsExistingMatchingCard(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if dg:GetCount()>0 then
			Duel.HintSelection(dg)
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end
end

function s.thfilter(c)
	return not c:IsReason(REASON_DRAW)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.thfilter,1,nil)
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x2bee) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
