--拙劣的人偶
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,57350000)
	aux.AddXyzProcedureLevelFree(c,s.matfilter,s.matgroup,2,2)
	--①：特殊召唤成功时，取除1个素材宣言种类，得到无效并破坏的效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCost(s.declcost)
	e1:SetTarget(s.decltg)
	e1:SetOperation(s.declop)
	c:RegisterEffect(e1)
	--②：自己·对方回合，取除1个素材，从卡组盖放本家魔陷
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,5))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.detcost)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
function s.listed(c)
	return aux.IsCodeOrListed(c,57350000) and c:IsType(TYPE_MONSTER)
end
function s.matfilter(c,xyzc)
	return c:IsFaceup() and c:IsCanBeXyzMaterial(xyzc)
		and ((c:IsLevel(5) and c:IsRace(RACE_MACHINE)) or s.listed(c))
end
function s.lvval(c)
	local l=c:GetLevel()
	if l>0 then return l end
	return c:GetRank()
end
function s.matgroup(g,xyzc,tp)
	if g:GetCount()~=2 then return false end
	local a,b=g:GetFirst(),g:GetNext()
	if not a or not b then return false end
	if a:IsLevel(5) and b:IsLevel(5) and a:IsRace(RACE_MACHINE) and b:IsRace(RACE_MACHINE) then return true end
	if s.listed(a) and s.listed(b) then
		local la,lb=s.lvval(a),s.lvval(b)
		return la>0 and la==lb
	end
	return false
end
--①
function s.declcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.curdecl(tp)
	local t=Duel.GetTurnCount()
	s.declared=s.declared or {}
	s.declared[tp]=s.declared[tp] or {}
	s.declared[tp][t]=s.declared[tp][t] or {}
	return s.declared[tp][t]
end
function s.decltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local d=s.curdecl(tp)
		return not d[TYPE_MONSTER] or not d[TYPE_SPELL] or not d[TYPE_TRAP]
	end
	local d=s.curdecl(tp)
	local op=aux.SelectFromOptions(tp,
		{not d[TYPE_MONSTER],aux.Stringid(id,2),1},
		{not d[TYPE_SPELL],aux.Stringid(id,3),2},
		{not d[TYPE_TRAP],aux.Stringid(id,4),3})
	e:SetLabel(op)
end
function s.declop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local op=e:GetLabel()
	local ctype=0
	if op==1 then ctype=TYPE_MONSTER
	elseif op==2 then ctype=TYPE_SPELL
	elseif op==3 then ctype=TYPE_TRAP end
	if ctype==0 then return end
	s.curdecl(tp)[ctype]=true
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetLabel(ctype)
	e1:SetCondition(s.negcon)
	e1:SetOperation(s.negop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local ctype=e:GetLabel()
	return rp==1-tp and re:IsActiveType(ctype)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	Duel.NegateEffect(ev)
	if rc and rc:IsOnField() and rc:IsRelateToEffect(re) then
		Duel.Destroy(rc,REASON_EFFECT)
	end
	if c:IsOnField() and c:IsRelateToEffect(e) then
		Duel.Destroy(c,REASON_EFFECT)
	end
end
--②
function s.detcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.setfilter(c)
	return aux.IsCodeOrListed(c,57350000) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then Duel.SSet(tp,g) end
end
