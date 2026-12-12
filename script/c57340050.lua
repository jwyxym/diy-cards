-- 正南之天
local s,id,o=GetID()
local SET=0x575

function s.mfilter(c,xyzc)
	return c:IsFaceup() and (c:IsRace(RACE_WARRIOR) or c:IsSetCard(SET))
		and c:IsCanBeXyzMaterial(xyzc)
end
function s.matgf(g,xyzc,tp)
	return g:GetCount()==2 and g:FilterCount(function(tc) return not tc:IsLevel(4) end,nil)<=1
end
function s.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(SET) and c:IsAbleToHand()
end
function s.initial_effect(c)
	aux.AddXyzProcedureLevelFree(c,s.mfilter,s.matgf,2,2)
	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.tdcost)
	e1:SetTarget(s.tdtg)
	e1:SetOperation(s.tdop)
	c:RegisterEffect(e1)
	-- ②
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
end
function s.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
	if c:GetFlagEffect(id)>0 and Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,TYPE_SPELL+TYPE_TRAP) then
		if Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local dg=Duel.SelectMatchingCard(tp,Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil,TYPE_SPELL+TYPE_TRAP)
			if dg:GetCount()>0 then Duel.Destroy(dg,REASON_EFFECT) end
		end
	end
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetHandler():IsLocation(LOCATION_MZONE)
end
function s.relfilter(c,ex)
	return c~=ex and c:IsFaceup() and c:IsType(TYPE_MONSTER)
		and (c:IsRace(RACE_WARRIOR) or c:IsSetCard(SET))
end
function s.exss(c,e,tp,ex)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(SET) and c:GetCode()~=id
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsReleasable()
			and Duel.IsExistingMatchingCard(s.relfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,c)
	end
	e:SetLabel(c:IsSummonType(SUMMON_TYPE_XYZ) and 1 or 0)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,s.relfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,c)
	g:AddCard(c)
	Duel.Release(g,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		if not c:IsReleasable() then return false end
		if not Duel.IsExistingMatchingCard(s.relfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,c) then return false end
		local bx=c:IsSummonType(SUMMON_TYPE_XYZ)
		local bss=Duel.IsExistingMatchingCard(s.exss,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
		if not bx and not bss then return false end
		if not bss then return Duel.IsChainDisablable(ev) end
		return true
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bx=e:GetLabel()==1
	local bss=Duel.IsExistingMatchingCard(s.exss,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
	local opt=0
	if bx then
		if bss then
			opt=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,2))
		else
			opt=1
		end
	elseif not bss then
		return
	end
	if opt==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=Duel.SelectMatchingCard(tp,s.exss,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c)
		local tc=sg:GetFirst()
		if tc then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) end
	else
		if Duel.NegateEffect(ev) then
			local rc=re:GetHandler()
			if rc and rc:IsRelateToEffect(re) and rc:IsOnField() then
				Duel.Destroy(rc,REASON_EFFECT)
			end
		end
	end
end
