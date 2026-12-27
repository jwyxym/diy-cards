--无底沼的暗涡
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(s.condition2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3))
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,EFFECT_COUNT_CODE_SINGLE)
	e3:SetCondition(s.cl_3con)
	e3:SetTarget(s.cl_3tg)
	e3:SetOperation(s.cl_3op)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,4))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_SZONE)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START+TIMING_END_PHASE)
	e4:SetCountLimit(1)
	e4:SetTarget(s.cl_a4_tg)
	e4:SetOperation(s.cl_a4_op)
	c:RegisterEffect(e4)
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.filter2(c,e,tp)
	return c:IsType((TYPE_SPELL|TYPE_TRAP)) and c:IsSetCard(0xa06) and c:IsSSetable()
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local g1=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter2),tp,(LOCATION_HAND|LOCATION_GRAVE),0,1,1,nil,e,tp)
		local r3=0
		if #g1>0 then
			r3=Duel.SSet(tp,g1)
		end
	end
end
function s.condition2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsBattlePhase()
end
function s.filter4(c,e,tp)
	return c:IsSetCard(0xa06) and c:IsFaceup() and c:IsAbleToGrave()
end
function s.filter5(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup() and c:IsAttack(0) and c:IsAbleToGrave()
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter4,tp,LOCATION_ONFIELD,0,1,nil,e,tp) and Duel.IsExistingMatchingCard(s.filter5,tp,0,LOCATION_MZONE,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_MZONE)
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g6=Duel.SelectMatchingCard(tp,s.filter4,tp,LOCATION_ONFIELD,0,1,1,nil,e,tp)
	local r7=0
	if #g6>0 then
		r7=Duel.SendtoGrave(g6,REASON_EFFECT)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g8=Duel.SelectMatchingCard(tp,s.filter5,tp,0,LOCATION_MZONE,1,1,nil,e,tp)
	local r9=0
	if #g8>0 then
		r9=Duel.SendtoGrave(g8,REASON_EFFECT)
	end
	local r10=Duel.Damage(1-tp,Duel.GetOperatedGroup():GetFirst():GetBaseAttack(),REASON_EFFECT)
end
function s.cl_3con(e,tp,eg,ep,ev,re,r,rp)
	if rp~=1-tp then return false end
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2 or ph==PHASE_STANDBY or ph==PHASE_END or ph==PHASE_DRAW
end

function s.cl_3sc(c,tp)
	return c:IsSetCard(0xa06) and c:IsFaceup() and c:IsControler(tp)
end

function s.cl_3oc(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:GetAttack()==0
end

function s.cl_3tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.cl_3sc,tp,LOCATION_ONFIELD,0,1,nil,tp)
			and Duel.IsExistingMatchingCard(s.cl_3oc,tp,0,LOCATION_MZONE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,0,0)
end

function s.cl_3op(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.cl_3sc,tp,LOCATION_ONFIELD,0,nil,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 then
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
	local og=Duel.GetMatchingGroup(s.cl_3oc,tp,0,LOCATION_MZONE,nil)
	if og:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local rg=og:Select(tp,1,1,nil)
	if rg:GetCount()>0 then
		Duel.SendtoGrave(rg,REASON_EFFECT)
	end
end
function s.cl_a4_z(c)
    return c:IsSetCard(0xa06) and c:IsFaceup() and c:IsType(TYPE_MONSTER)
end

function s.cl_a4_m(c)
    return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end

function s.cl_a4_getmat(tp)
    return Duel.GetMatchingGroup(s.cl_a4_m,tp,LOCATION_MZONE,0,nil)
end

function s.cl_a4_xsel(g,sc)
    return g:IsExists(s.cl_a4_z,1,nil) and sc:IsXyzSummonable(g,#g,#g)
end

function s.cl_a4_lfilter(c,sc)
    return c:IsSetCard(0xa06) and sc:IsLinkSummonable(nil,c)
end

function s.cl_a4_efilter(c,mg,zg)
    if not c:IsAttribute(ATTRIBUTE_EARTH) then return false end
    if c:IsType(TYPE_XYZ) then
        return mg:CheckSubGroup(s.cl_a4_xsel,1,#mg,c)
    elseif c:IsType(TYPE_LINK) then
        local zc=zg:GetFirst()
        while zc do
            if c:IsLinkSummonable(nil,zc) then return true end
            zc=zg:GetNext()
        end
    end
    return false
end

function s.cl_a4_check(tp)
    local mg=s.cl_a4_getmat(tp)
    local zg=mg:Filter(s.cl_a4_z,nil)
    if zg:GetCount()==0 then return false end
    return Duel.IsExistingMatchingCard(s.cl_a4_efilter,tp,LOCATION_EXTRA,0,1,nil,mg,zg)
end

function s.cl_a4_tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return s.cl_a4_check(tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.cl_a4_op(e,tp,eg,ep,ev,re,r,rp)
    local mg=s.cl_a4_getmat(tp)
    local zg=mg:Filter(s.cl_a4_z,nil)
    if zg:GetCount()==0 then return end
    if not Duel.IsExistingMatchingCard(s.cl_a4_efilter,tp,LOCATION_EXTRA,0,1,nil,mg,zg) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.cl_a4_efilter,tp,LOCATION_EXTRA,0,1,1,nil,mg,zg)
    local sc=g:GetFirst()
    if not sc then return end
    if sc:IsType(TYPE_XYZ) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
        local msg=mg:SelectSubGroup(tp,s.cl_a4_xsel,false,1,#mg,sc)
        if not msg or msg:GetCount()==0 then return end
        Duel.XyzSummon(tp,sc,msg)
    else
        local zcg=zg:Filter(s.cl_a4_lfilter,nil,sc)
        if zcg:GetCount()==0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,5))
        local zc=zcg:Select(tp,1,1,nil):GetFirst()
        if not zc then return end
        Duel.LinkSummon(tp,sc,nil,zc)
    end
end
