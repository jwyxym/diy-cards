--任意门融合
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_TOGRAVE+CATEGORY_REMOVE+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.checkop)
		Duel.RegisterEffect(ge1,0)
	end
end

function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsHasCategory(CATEGORY_FUSION_SUMMON) then
		Duel.RegisterFlagEffect(rp,id+100,RESET_PHASE+PHASE_END,0,1)
	end
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(tp,id+100)==0
end

function s.matfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial()
end

function s.fusfilter(c,e,tp,m,chkf)
	return c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local m=Group.CreateGroup()

		local g1=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND,0,nil):Filter(Card.IsAbleToGrave,nil)
		m:Merge(g1)
		local g2=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil):Filter(Card.IsAbleToGrave,nil)
		m:Merge(g2)
		local g3=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_GRAVE,0,nil):Filter(Card.IsAbleToRemove,nil)
		m:Merge(g3)
		local g4=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_EXTRA,0,nil):Filter(Card.IsFaceup,nil):Filter(Card.IsAbleToRemove,nil)
		m:Merge(g4)
		local g5=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_REMOVED,0,nil):Filter(Card.IsFaceup,nil):Filter(Card.IsAbleToDeck,nil)
		m:Merge(g5)

		return Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)>0
			and Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,m,chkf)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local m=Group.CreateGroup()

	local g1=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND,0,nil):Filter(Card.IsAbleToGrave,nil)
	m:Merge(g1)
	local g2=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil):Filter(Card.IsAbleToGrave,nil)
	m:Merge(g2)
	local g3=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_GRAVE,0,nil):Filter(Card.IsAbleToRemove,nil)
	m:Merge(g3)
	local g4=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_EXTRA,0,nil):Filter(Card.IsFaceup,nil):Filter(Card.IsAbleToRemove,nil)
	m:Merge(g4)
	local g5=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_REMOVED,0,nil):Filter(Card.IsFaceup,nil):Filter(Card.IsAbleToDeck,nil)
	m:Merge(g5)

	if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)<=0 then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local fg=Duel.SelectMatchingCard(tp,s.fusfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,m,chkf)
	local fc=fg:GetFirst()
	if not fc then return end

	local mat=Duel.SelectFusionMaterial(tp,fc,m,nil,chkf)
	fc:SetMaterial(mat)

	local grave_mat=mat:Filter(Card.IsLocation,nil,LOCATION_HAND+LOCATION_MZONE)
	local remove_mat=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE+LOCATION_EXTRA)
	local deck_mat=mat:Filter(Card.IsLocation,nil,LOCATION_REMOVED)

	if #grave_mat>0 then
		Duel.SendtoGrave(grave_mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	end
	if #remove_mat>0 then
		Duel.Remove(remove_mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	end
	if #deck_mat>0 then
		Duel.SendtoDeck(deck_mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	end

	Duel.BreakEffect()
	if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)~=0 then
		fc:CompleteProcedure()
	end
end

