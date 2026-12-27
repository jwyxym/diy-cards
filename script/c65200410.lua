--「噬神」的安纳提玛·拉拉安瑟姆
local s,id=GetID()
local COUNTER_EARTH=0xa34
function s.initial_effect(c)
	aux.AddCodeList(c,65200400)
	c:EnableReviveLimit()
	--素材：暴食 + 2只以上记述怪兽（暴食以外）
	aux.AddFusionProcMixRep(c,true,true,s.matfilter,2,99,aux.FilterBoolFunction(Card.IsCode,65200400))
	--① 融合召唤成功时，从额外卡组把1只10星以外记述怪兽当作融合召唤特召
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id*10+1)
	e1:SetCondition(s.fuscon)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fusop)
	c:RegisterEffect(e1)
	--② 原攻守 = 融合素材原攻守合计；0只为素材的场合 +1000×土片指示物
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SET_BASE_ATTACK)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_SET_BASE_DEFENSE)
	e3:SetValue(s.defval)
	c:RegisterEffect(e3)
	--③ 自己·对方的主要阶段1次，取除3个土之印，从墓地特召1只记述怪兽
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e4:SetCountLimit(1)
	e4:SetCondition(s.spcon)
	e4:SetCost(s.spcost)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
function s.matfilter(c,fc,sub,mg,sg)
	return aux.IsCodeListed(c,65200400) and c:GetOriginalCode()~=65200400
end
function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.spsfilter(c,e,tp)
	return aux.IsCodeListed(c,65200400) and c:IsType(TYPE_FUSION) and c:GetLevel()~=10
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spsfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spsfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if #g>0 then Duel.SpecialSummon(g,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP) end
end
function s.atkval(e,c)
	local mg=c:GetMaterial()
	if mg and #mg>0 then
		local atk=0
		for tc in aux.Next(mg) do atk=atk+tc:GetBaseAttack() end
		return atk
	end
	return c:GetBaseAttack()+Duel.GetCounter(0,1,1,COUNTER_EARTH)*1000
end
function s.defval(e,c)
	local mg=c:GetMaterial()
	if mg and #mg>0 then
		local def=0
		for tc in aux.Next(mg) do def=def+tc:GetBaseDefense() end
		return def
	end
	return c:GetBaseDefense()+Duel.GetCounter(0,1,1,COUNTER_EARTH)*1000
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=3 end
	Duel.RemoveCounter(tp,1,0,COUNTER_EARTH,3,REASON_COST)
end
local LISTED_CODES={65200405,65200410,65200430,65200435,65200425,65200420}
function s.spfilter(c,e,tp)
	if not (c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)) then return false end
	if c:IsCode(65200400) or aux.IsCodeListed(c,65200400) then return true end
	for _,code in ipairs(LISTED_CODES) do
		if c:IsCode(code) or c:GetOriginalCode()==code then return true end
	end
	return false
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
