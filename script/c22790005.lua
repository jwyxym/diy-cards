-- 魇狱使的幻蛊虫
local s,id,o=GetID()
function s.initial_effect(c)
	--①：从手卡·墓地特殊召唤，那之后可以融合召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,id+7)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--②：作为融合素材被除外的场合
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+8)
	e2:SetCondition(s.tfcon)
	e2:SetTarget(s.tftg)
	e2:SetOperation(s.tfop)
	c:RegisterEffect(e2)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.matfilter(c,e,tp)
	return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
		and (c:IsRace(RACE_ILLUSION) or c:IsSetCard(0x220))
		and not c:IsImmuneToEffect(e)
end
function s.fusfilter(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	if c:IsSummonLocation(LOCATION_GRAVE) then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
	Duel.AdjustAll()
	local chkf=tp
	local mg=Duel.GetFusionMaterial(tp):Filter(s.matfilter,nil,e,tp)
	local res=Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,nil,chkf)
	if res and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		local sg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,nil,chkf)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
		tc:SetMaterial(mat)
		Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		Duel.BreakEffect()
		Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
function s.tfcon(e,tp,eg,ep,ev,re,r,rp)
	return (r&REASON_MATERIAL)~=0 and (r&REASON_FUSION)~=0
end
function s.retfilter(c)
	return c:IsFaceup() and c:IsLocation(LOCATION_REMOVED) and c:IsRace(RACE_ILLUSION)
		and c:IsType(TYPE_MONSTER) and c:IsAbleToHand() and not c:IsCode(id)
end
function s.setfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function s.monfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local hasST=Duel.IsExistingMatchingCard(s.setfilter,1-tp,LOCATION_HAND,0,1,nil)
	local hasMon=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.monfilter,1-tp,LOCATION_HAND,0,1,nil,e,1-tp)
	local hasHand=hasST or hasMon
	local b2=Duel.IsExistingMatchingCard(s.retfilter,tp,LOCATION_REMOVED,0,1,nil)
	if chk==0 then return hasHand or b2 end
end
function s.tfop(e,tp,eg,ep,ev,re,r,rp)
	local hasST=Duel.IsExistingMatchingCard(s.setfilter,1-tp,LOCATION_HAND,0,1,nil)
	local hasMon=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.monfilter,1-tp,LOCATION_HAND,0,1,nil,e,1-tp)
	local hasHand=hasST or hasMon
	local b2=Duel.IsExistingMatchingCard(s.retfilter,tp,LOCATION_REMOVED,0,1,nil)
	if not hasHand and not b2 then return end
	local op=aux.SelectFromOptions(1-tp,
		{hasHand,aux.Stringid(id,3)},
		{b2,aux.Stringid(id,4)})
	if op==1 then
		local hg=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
		Duel.ConfirmCards(tp,hg)
		if hasST and hasMon then
			local op2=aux.SelectFromOptions(1-tp,
				{true,aux.Stringid(id,5)},
				{true,aux.Stringid(id,6)})
			if op2==1 then
				Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SET)
				local sg=Duel.SelectMatchingCard(1-tp,s.setfilter,1-tp,LOCATION_HAND,0,1,1,nil)
				if sg:GetCount()>0 then Duel.SSet(1-tp,sg) end
			else
				Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)
				local sg=Duel.SelectMatchingCard(1-tp,s.monfilter,1-tp,LOCATION_HAND,0,1,1,nil,e,1-tp)
				if sg:GetCount()>0 then Duel.SpecialSummon(sg,0,1-tp,1-tp,false,false,POS_FACEUP) end
			end
		elseif hasST then
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SET)
			local sg=Duel.SelectMatchingCard(1-tp,s.setfilter,1-tp,LOCATION_HAND,0,1,1,nil)
			if sg:GetCount()>0 then Duel.SSet(1-tp,sg) end
		elseif hasMon then
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)
			local sg=Duel.SelectMatchingCard(1-tp,s.monfilter,1-tp,LOCATION_HAND,0,1,1,nil,e,1-tp)
			if sg:GetCount()>0 then Duel.SpecialSummon(sg,0,1-tp,1-tp,false,false,POS_FACEUP) end
		end
	else
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(1-tp,s.retfilter,tp,LOCATION_REMOVED,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
