--天斧深渊
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,57350000)
	--①●1：同名怪兽特殊召唤，再只用那2只超量召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.sp1tg)
	e1:SetOperation(s.sp1op)
	c:RegisterEffect(e1)
	--①●2：在怪兽上重叠超量召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(s.ovtg)
	e2:SetOperation(s.ovop)
	c:RegisterEffect(e2)
end
function s.listed(c)
	return aux.IsCodeOrListed(c,57350000) and c:IsType(TYPE_MONSTER)
end
--●1
function s.copyfilter(c,e,tp,tc)
	if c==tc or not c:IsCode(tc:GetCode()) or not c:IsType(TYPE_MONSTER) then return false end
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return false end
	if c:IsLocation(LOCATION_EXTRA) then
		return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
	else
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	end
end
function s.copyexist(c,tc)
	return c~=tc and c:IsCode(tc:GetCode()) and c:IsType(TYPE_MONSTER)
end
function s.exfilter(xc,e,tp,tc)
	if not xc:IsType(TYPE_XYZ) or xc:IsAttribute(tc:GetAttribute()) then return false end
	local sg=Duel.GetMatchingGroup(s.copyexist,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE,0,nil,tc)
	local res=false
	for cc in aux.Next(sg) do
		if xc:IsXyzSummonable(Group.FromCards(tc,cc),2,2) then
			res=true
			break
		end
	end
	return res
end
function s.tgfilter1(c,e,tp)
	if not s.listed(c) then return false end
	if c:IsLocation(LOCATION_MZONE) then
		if not c:IsFaceup() or not c:IsControler(tp) then return false end
	elseif not c:IsLocation(LOCATION_GRAVE) then
		return false
	end
	local need=1
	if c:IsLocation(LOCATION_GRAVE) then need=2 end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<need then return false end
	return Duel.IsExistingMatchingCard(s.copyfilter,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE,0,1,nil,e,tp,c)
		and Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
function s.sp1tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and s.tgfilter1(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter1,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tgfilter1,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE)
end
function s.sp1op(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc then return end
	local ingrave=tc:IsLocation(LOCATION_GRAVE)
	if not ingrave and (not tc:IsRelateToEffect(e) or tc:IsFacedown()) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.copyfilter,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE,0,1,1,nil,e,tp,tc)
	local sc=g:GetFirst()
	if not sc then return end
	if Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	local mg=Group.FromCards(sc)
	if ingrave then
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		tc:RegisterEffect(e2)
		Duel.SpecialSummonComplete()
		mg:AddCard(tc)
	elseif tc:IsLocation(LOCATION_MZONE) then
		mg:AddCard(tc)
	end
	if mg:GetCount()<2 or mg:FilterCount(Card.IsLocation,nil,LOCATION_MZONE)<2 then return end
	local exg=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil,e,tp,tc,mg)
	if exg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local xc=exg:Select(tp,1,1,nil):GetFirst()
	if xc then Duel.XyzSummon(tp,xc,mg) end
end
function s.xyzfilter(c,e,tp,tc,mg)
	return c:IsType(TYPE_XYZ) and not c:IsAttribute(tc:GetAttribute())
		and c:IsXyzSummonable(mg,2,2)
end
--●2
function s.ovfilter(c,e,tp,tc)
	return aux.IsCodeOrListed(c,57350000) and c:IsType(TYPE_XYZ)
		and not c:IsAttribute(tc:GetAttribute())
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0
end
function s.ovtgfilter(c,e,tp)
	return s.listed(c) and c:IsFaceup() and c:IsControler(tp)
		and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
		and Duel.IsExistingMatchingCard(s.ovfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.ovtgfilter(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.ovtgfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.ovtgfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.ovop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	if not aux.MustMaterialCheck(tc,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	if tc:IsFacedown() or tc:IsControler(1-tp) or tc:IsImmuneToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.ovfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc)
	local sc=g:GetFirst()
	if not sc then return end
	local mg=tc:GetOverlayGroup()
	if mg:GetCount()~=0 then Duel.Overlay(sc,mg) end
	sc:SetMaterial(Group.FromCards(tc))
	Duel.Overlay(sc,Group.FromCards(tc))
	Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
	sc:CompleteProcedure()
end
