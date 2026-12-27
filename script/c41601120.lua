--棠姊·绿霞
local s,id,o=GetID()
local SET_TANGZI=0xe94
function s.initial_effect(c)
	--①：手卡发动，融合召唤1只炎族融合怪兽，素材作为融合素材破坏
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.fuscon)
	e1:SetCost(s.descost)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fusop)
	c:RegisterEffect(e1)
	--②：代替破坏，从卡组把1张「棠姊」卡破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetCountLimit(1,id+o)
	e2:SetRange(LOCATION_HAND+LOCATION_MZONE+LOCATION_SZONE)
	e2:SetTarget(s.reptg)
	e2:SetOperation(s.repop)
	c:RegisterEffect(e2)
end
--①：自己场上有卡存在
function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)>0
end
--①：丢弃1张手卡
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local g=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,e:GetHandler())
	if g:GetCount()>0 then Duel.SendtoGrave(g,REASON_COST+REASON_DISCARD) end
end
--①
--魔陷区的怪兽卡也当作融合素材（参考 34933456 聖なる法典）
function s.mttg(e,c)
	return c:IsLocation(LOCATION_SZONE) and (c:GetOriginalType()&TYPE_MONSTER~=0)
end
function s.mtval(e,c)
	return c~=nil and c:IsType(TYPE_FUSION) and c:IsRace(RACE_PYRO)
end
function s.extrafus(e,tp)
	local me=Effect.CreateEffect(e:GetHandler())
	me:SetType(EFFECT_TYPE_FIELD)
	me:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
	me:SetTargetRange(LOCATION_SZONE,0)
	me:SetTarget(s.mttg)
	me:SetValue(s.mtval)
	Duel.RegisterEffect(me,tp)
	return me
end
function s.filter(c,e,tp,m,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_PYRO)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
function s.filter2(c,e)
	return not c:IsImmuneToEffect(e)
end
--魔陷区里被当作魔法卡的怪兽卡：判定期间临时补上怪兽类型
function s.mttg2(c)
	return c:IsFaceup() and c:IsLocation(LOCATION_SZONE) and (c:GetOriginalType()&TYPE_MONSTER~=0)
end
function s.asmonster(tp)
	local es={}
	local g=Duel.GetMatchingGroup(s.mttg2,tp,LOCATION_SZONE,0,nil)
	for tc in aux.Next(g) do
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_ADD_TYPE)
		e1:SetValue(TYPE_MONSTER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		es[#es+1]=e1
	end
	return es
end
function s.resetall(es)
	for _,ef in ipairs(es) do ef:Reset() end
end
function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local me=s.extrafus(e,tp)
		local es=s.asmonster(tp)
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter2,nil,e)
		local res=Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,tp)
		s.resetall(es)
		me:Reset()
		return res
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local me=s.extrafus(e,tp)
	local es=s.asmonster(tp)
	local chkf=tp
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter2,nil,e)
	local sg=Duel.GetMatchingGroup(s.filter,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,chkf)
	if sg:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		if tc then
			local mat=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			if mat and mat:GetCount()>0 then
				--素材作为融合素材破坏
				tc:SetMaterial(mat)
				Duel.Destroy(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				Duel.BreakEffect()
				if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
					tc:CompleteProcedure()
				end
			end
		end
	end
	s.resetall(es)
	me:Reset()
end
--②：代替破坏
function s.dspfilter(c)
	return c:IsSetCard(SET_TANGZI) and c:IsFaceupEx()
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return not c:IsReason(REASON_REPLACE)
			and Duel.IsExistingMatchingCard(s.dspfilter,tp,LOCATION_DECK,0,1,nil)
	end
	return Duel.SelectEffectYesNo(tp,c,96)
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,s.dspfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.Destroy(g,REASON_EFFECT+REASON_REPLACE)
	end
	Duel.RaiseEvent(e:GetHandler(),EVENT_CUSTOM+41601145,e,REASON_EFFECT,tp,tp,0)
end
