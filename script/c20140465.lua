local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
end

function s.b1filter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x2bee) and (c:GetOriginalType()&TYPE_MONSTER)~=0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.b2filter(c)
	return c:IsFaceup() and c:IsSetCard(0x2bee) and c:IsType(TYPE_MONSTER)
end
function s.matfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x2bee)
end
function s.getmatmg(tp)
	local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil)
	local g2=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_SZONE,0,nil)
	if g2:GetCount()>0 then g:Merge(g2) end
	return g
end
function s.getmatmg_for(tp,lc)
	local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil)
	local g2=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_SZONE,0,nil)
	local tc=g2:GetFirst()
	while tc do
		if aux.LExtraFilter(tc,nil,lc,tp) then g:AddCard(tc) end
		tc=g2:GetNext()
	end
	return g
end
function s.lkfilter(c,tp)
	return c:IsLinkSummonable(s.getmatmg_for(tp,c))
end
function s.canlink3(tp)
	return Duel.IsExistingMatchingCard(s.lkfilter,tp,LOCATION_EXTRA,0,1,nil,tp)
end
function s.notfam(c)
	return not c:IsSetCard(0x2bee)
end
function s.getszone(tp,e)
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then
		ft=ft-1
	end
	return ft
end
function s.flag(tp,n)
	return Duel.GetFlagEffect(tp,id+n)==0
end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.b1filter,tp,LOCATION_SZONE,0,1,nil,e,tp)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and s.flag(tp,1)
	local b2=Duel.IsExistingMatchingCard(s.b2filter,tp,LOCATION_MZONE,0,1,nil)
		and s.getszone(tp,e)>0 and s.flag(tp,2)
	local b3=s.canlink3(tp) and s.flag(tp,3)
	if chk==0 then return b1 or b2 or b3 end
	local off=1
	local ops={}
	local opval={}
	if b1 then
		ops[off]=aux.Stringid(id,1)
		opval[off-1]=1
		off=off+1
	end
	if b2 then
		ops[off]=aux.Stringid(id,2)
		opval[off-1]=2
		off=off+1
	end
	if b3 then
		ops[off]=aux.Stringid(id,3)
		opval[off-1]=3
		off=off+1
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)
	local op=opval[Duel.SelectOption(tp,table.unpack(ops))]
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local g=Duel.SelectTarget(tp,s.b1filter,tp,LOCATION_SZONE,0,1,ft,nil,e,tp)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),tp,0)
	elseif op==2 then
		e:SetCategory(CATEGORY_DESTROY)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
		local fz=s.getszone(tp,e)
		Duel.SelectTarget(tp,s.b2filter,tp,LOCATION_MZONE,0,1,fz,nil)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,0,1-tp,LOCATION_ONFIELD)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e:SetProperty(0)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	end
end

function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if not op then return end
	Duel.RegisterFlagEffect(tp,id+op,RESET_PHASE+PHASE_END,0,1)
	if op==1 then
		local sg=Duel.GetTargetsRelateToChain()
		if sg:GetCount()<=0 then return end
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<=0 then return end
		local tc=sg:GetFirst()
		while tc do
			if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetDescription(aux.Stringid(id,5))
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
				e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
				e1:SetValue(1)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1,true)
			end
			tc=sg:GetNext()
		end
		Duel.SpecialSummonComplete()
	elseif op==2 then
		local sg=Duel.GetTargetsRelateToChain()
		if sg:GetCount()<=0 then return end
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		if ft<=0 then return end
		local cnt=0
		local tc=sg:GetFirst()
		while tc do
			if s.place_as_contspell(tc,tp) then cnt=cnt+1 end
			tc=sg:GetNext()
		end
		if cnt<=0 then return end
		Duel.BreakEffect()
		local dg=Duel.GetMatchingGroup(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if dg:GetCount()<=0 then return end
		if not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local sg2=dg:Select(tp,1,math.min(cnt,dg:GetCount()),nil)
		if sg2:GetCount()>0 then
			Duel.HintSelection(sg2)
			Duel.Destroy(sg2,REASON_EFFECT)
		end
	else
		local mg=s.getmatmg(tp)
		if mg:GetCount()<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tg=Duel.SelectMatchingCard(tp,s.lkfilter,tp,LOCATION_EXTRA,0,1,1,nil,tp)
		local tc=tg:GetFirst()
		if not tc then return end
		local ng=Duel.GetMatchingGroup(s.notfam,tp,LOCATION_MZONE+LOCATION_SZONE,0,nil)
		local tmpeff={}
		local nc=ng:GetFirst()
		while nc do
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
			e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
			e1:SetValue(1)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			nc:RegisterEffect(e1)
			tmpeff[#tmpeff+1]=e1
			nc=ng:GetNext()
		end
		Duel.LinkSummon(tp,tc,nil)
		for _,ef in ipairs(tmpeff) do ef:Reset() end
	end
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
