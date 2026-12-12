local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Auxiliary.AddFusionProcFun2(c,s.fusfilter1,s.fusfilter2,true)

	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.altcon)
	e0:SetTarget(s.alttg)
	e0:SetOperation(s.altop)
	c:RegisterEffect(e0)

	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetValue(500)
	c:RegisterEffect(e1)

	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_HANDES)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.mpcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end

function s.fusfilter1(c)
	return c:IsSetCard(0xcf4) and c:IsType(TYPE_MONSTER)
end
function s.fusfilter2(c)
	return c:IsRace(RACE_FIEND) and c:IsLevelAbove(5)
end

function s.altfilter(c)
	return c:IsSetCard(0xcf0) and c:IsLevelAbove(5)
end
function s.altcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.IsExistingMatchingCard(s.altfilter,tp,LOCATION_MZONE,0,2,nil)
end
function s.alttg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	if chk==0 then return true end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,s.altfilter,tp,LOCATION_MZONE,0,2,2,nil)
	if g:GetCount()<2 then return false end
	g:KeepAlive()
	e:SetLabelObject(g)
	return true
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	Duel.Release(g,REASON_COST)
end

function s.atktg(e,c)
	return c~=e:GetHandler() and (c:IsSetCard(0xcf4) or c:IsSetCard(0xcf0))
end

function s.mpcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function s.ssfilter(c,e,tp)
	return c:IsLevelBelow(5) and (c:IsSetCard(0xcf4) or c:IsSetCard(0xcf0))
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil)
		and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)

	local hg=Duel.GetMatchingGroup(Card.IsDiscardable,tp,LOCATION_HAND,0,nil)
	if hg:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
		local dg=hg:Select(tp,1,1,nil)
		Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
		Duel.BreakEffect()
	end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.ssfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	if g:GetCount()==0 then return end
	if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	Duel.BreakEffect()
	local ops,keys={},{}
	if s.fusok(e,tp) then ops[#ops+1]=aux.Stringid(id,2); keys[#keys+1]=1 end
	if s.lkok(e,tp) then ops[#ops+1]=aux.Stringid(id,3); keys[#keys+1]=2 end
	if s.nsok(tp) then ops[#ops+1]=aux.Stringid(id,4); keys[#keys+1]=3 end
	if #ops==0 then return end
	local sel=Duel.SelectOption(tp,table.unpack(ops))
	local k=keys[sel+1]
	if k==1 then s.fusop(e,tp)
	elseif k==2 then s.lkop(e,tp)
	elseif k==3 then s.nsop(e,tp) end
end

function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
function s.ffilter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_FIEND) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
function s.fusok(e,tp)
	local chkf=tp
	local mg=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	return Duel.IsExistingMatchingCard(s.ffilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,nil,chkf)
end
function s.fusop(e,tp)
	local chkf=tp
	local mg=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	local sg=Duel.GetMatchingGroup(s.ffilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg,nil,chkf)
	if sg:GetCount()==0 then return end
	::cancel::
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
	if #mat==0 then goto cancel end
	tc:SetMaterial(mat)
	Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end

function s.lkfilter(c)
	return c:IsType(TYPE_LINK) and c:IsSetCard(0xcf4) and c:IsLinkSummonable(nil)
end
function s.lkok(e,tp)
	return Duel.IsExistingMatchingCard(s.lkfilter,tp,LOCATION_EXTRA,0,1,nil)
end
function s.lkop(e,tp)
	local g=Duel.GetMatchingGroup(s.lkfilter,tp,LOCATION_EXTRA,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()==0 then return end
	Duel.LinkSummon(tp,sg:GetFirst(),nil)
end

function s.nsfilter(c)
	return c:IsSetCard(0xcf0) and c:IsType(TYPE_MONSTER) and c:IsSummonable(true,nil)
end
function s.nsok(tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.nsfilter,tp,LOCATION_HAND,0,1,nil)
end
function s.nsop(e,tp)
	local g=Duel.GetMatchingGroup(s.nsfilter,tp,LOCATION_HAND,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	Duel.Summon(tp,tc,true,nil)
end