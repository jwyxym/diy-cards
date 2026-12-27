--万食的安纳提玛·拉拉安瑟姆
local s,id=GetID()
local COUNTER_EARTH=0xa34
function s.initial_effect(c)
	aux.AddCodeList(c,65200400)
	c:EnableReviveLimit()
	aux.AddFusionProcMix(c,true,true,s.lalafilter,s.glutfilter)
	--① 特殊召唤成功时：取除1个，破坏1张卡；破坏怪兽的场合给这张卡放置等级个指示物
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id*10+1)
	e1:SetCost(s.descost)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	--② 对方主要阶段：取除1个，用场上·墓地·除外怪兽融合召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_MAIN_END)
	e2:SetCountLimit(1,id*10+2)
	e2:SetCondition(s.fuscon)
	e2:SetCost(s.fuscost)
	e2:SetTarget(s.fustg)
	e2:SetOperation(s.fusop)
	c:RegisterEffect(e2)
	--③ 卡名当作「暴食」
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CHANGE_CODE)
	e3:SetValue(65200400)
	e3:SetRange(LOCATION_MZONE+LOCATION_GRAVE+LOCATION_EXTRA+LOCATION_HAND+LOCATION_REMOVED)
	c:RegisterEffect(e3)
	-- 可放置土之印指示物（怪兽区，上限 99）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_COUNTER_PERMIT+COUNTER_EARTH)
	e4:SetValue(LOCATION_MZONE)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_COUNTER_LIMIT+COUNTER_EARTH)
	e5:SetValue(99)
	c:RegisterEffect(e5)
end
function s.lalafilter(c,fc,sub,mg,sg)
	return c:IsType(TYPE_MONSTER) and (c:IsSetCard(0x34a) or c:IsSetCard(0x33a)
		or c:IsCode(65200400) or c:IsCode(65200405) or c:IsCode(65200410))
end
local LISTED_CODES={65200405,65200410,65200430,65200435,65200425,65200420}
function s.glutfilter(c,fc,sub,mg,sg)
	if not c:IsType(TYPE_MONSTER) then return false end
	if c:IsCode(65200400) or aux.IsCodeListed(c,65200400) then return true end
	for _,code in ipairs(LISTED_CODES) do
		if c:IsCode(code) or c:GetOriginalCode()==code then return true end
	end
	return false
end
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=1 end
	Duel.RemoveCounter(tp,1,0,COUNTER_EARTH,1,REASON_COST)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	if #g>0 then
		local tc=g:GetFirst()
		local lv=tc:GetLevel()
		if Duel.Destroy(g,REASON_EFFECT)>0 and tc:IsType(TYPE_MONSTER) and e:GetHandler():IsRelateToEffect(e) then
			e:GetHandler():AddCounter(COUNTER_EARTH,lv)
		end
	end
end
function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()~=tp and (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
end
function s.fuscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=1 end
	Duel.RemoveCounter(tp,1,0,COUNTER_EARTH,1,REASON_COST)
end
function s.is_listed_fusion(c)
	if not c:IsType(TYPE_FUSION) then return false end
	if aux.IsCodeListed(c,65200400) then return true end
	for _,code in ipairs(LISTED_CODES) do
		if c:IsCode(code) or c:GetOriginalCode()==code then return true end
	end
	return false
end
function s.fusfilter(c,e,tp,mg)
	return s.is_listed_fusion(c)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(mg,nil,tp)
end
function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		local mg=Duel.GetMatchingGroup(function(tc) return tc:IsType(TYPE_MONSTER) end,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local mg=Duel.GetMatchingGroup(function(tc) return tc:IsType(TYPE_MONSTER) end,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	local g=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
	if #mat==0 then return end
	tc:SetMaterial(mat)
	Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
