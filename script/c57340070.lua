-- 改境的天宫·阿洛艾特
local s,id,o=GetID()
local SET=0x575
local CODE_W = 57340080

function s.macfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and (c:IsRace(RACE_MACHINE) or c:IsSetCard(SET))
end
function s.handfilter(c,e,tp,ex)
	return c~=ex and c:IsType(TYPE_MONSTER) and (c:IsRace(RACE_MACHINE) or c:IsSetCard(SET))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.initial_effect(c)
	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ② remove
	local e0=aux.AddThisCardInGraveAlreadyCheck(c)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.bcon)
	e2:SetCost(s.bcost)
	e2:SetTarget(s.btg)
	e2:SetOperation(s.bop)
	e2:SetLabelObject(e0)
	c:RegisterEffect(e2)
	-- ② release
	local e3=e2:Clone()
	e3:SetCode(EVENT_RELEASE)
	c:RegisterEffect(e3)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
			and Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_HAND,0,1,nil,e,tp,c)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.handfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp,c)
	local tc=g:GetFirst()
	if not tc then return end
	local sg=Group.FromCards(c,tc)
	if Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)<=0 then return end
	for sc in aux.Next(sg) do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		sc:RegisterEffect(e1)
	end
	if c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
		local sel=Group.FromCards(c,tc):Select(tp,1,1,nil):GetFirst()
		local other=sel==c and tc or c
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(other:GetLevel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		sel:RegisterEffect(e1)
	end
end
function s.bfilter(c,tp,se)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and (c:IsRace(RACE_MACHINE) or c:IsSetCard(SET))
		and (se==nil or c:GetReasonEffect()~=se)
end
function s.bcon(e,tp,eg,ep,ev,re,r,rp)
	local se=e:GetLabelObject():GetLabelObject()
	return e:GetHandler():IsLocation(LOCATION_GRAVE)
		and eg:IsExists(s.bfilter,1,nil,tp,se)
		and not eg:IsExists(function(c) return c==e:GetHandler() end,1,nil)
		and Duel.IsExistingMatchingCard(s.macfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.xfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
end
function s.xfilter(c,e,tp)
	return c:IsCode(CODE_W) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.bcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckReleaseGroup(tp,s.macfilter,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectReleaseGroup(tp,s.macfilter,1,1,nil)
	Duel.Release(g,REASON_COST)
end
function s.btg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.bop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=Duel.SelectMatchingCard(tp,s.xfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=sg:GetFirst()
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		tc:RegisterFlagEffect(CODE_W,RESET_EVENT+RESETS_STANDARD,0,1)
	end
end
