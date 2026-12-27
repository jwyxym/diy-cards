-- 黑龙的觉醒
local s,id,o=GetID()
local CODE_ROOT=44801010
local function isroot(c) return c:IsCode(CODE_ROOT) or aux.IsCodeListed(c,CODE_ROOT) end

function s.initial_effect(c)
	aux.AddCodeList(c,CODE_ROOT)
	-- 发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e0)
	-- ① 里侧守备怪兽不会被效果破坏
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.indfilter)
	e1:SetValue(s.indval)
	c:RegisterEffect(e1)
	-- ② 主要阶段：手卡·墓地特召
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+1)
	e2:SetTarget(s.sstg)
	e2:SetOperation(s.ssop)
	c:RegisterEffect(e2)
	-- ③ 卡的效果发动时
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+2)
	e3:SetCondition(s.chcon)
	e3:SetTarget(s.chtg)
	e3:SetOperation(s.chop)
	c:RegisterEffect(e3)
end

function s.indfilter(e,c)
	return c:IsFacedown() and c:IsPosition(POS_FACEDOWN_DEFENSE)
end
function s.indval(e,c)
	return c:IsFacedown() and c:IsPosition(POS_FACEDOWN_DEFENSE)
end

-- ②
function s.ssfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and isroot(c)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_HAND+LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(s.ssfilter,tp,LOCATION_HAND+LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local pos=POS_FACEUP_ATTACK
	if not tc:IsType(TYPE_LINK) then
		local opt=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
		if opt==1 then pos=POS_FACEDOWN_DEFENSE end
	end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,pos)==0 then return end
	if Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) then
		local og=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if og:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
			local sg=og:Select(tp,1,1,nil)
			if sg:GetCount()>0 then
				Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
			end
		end
	end
end

-- ③
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	return re and (re:IsHasType(EFFECT_TYPE_ACTIVATE) or re:IsActiveType(TYPE_MONSTER))
end
function s.fusmat(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
function s.fusfilter(c,e,tp,mg,chkf)
	return c:IsType(TYPE_FUSION) and isroot(c)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		and c:CheckFusionMaterial(mg,nil,chkf)
end
function s.synall(c,e,tp,reach)
	return c:IsType(TYPE_SYNCHRO) and isroot(c) and reach[c:GetLevel()]
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.synfilter(c,e,tp,lv)
	return c:IsType(TYPE_SYNCHRO) and isroot(c) and c:GetLevel()==lv
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.canfus(e,tp)
	local mg=Duel.GetMatchingGroup(s.fusmat,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	return mg:GetCount()>0
		and Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,tp)
end
function s.cansyn(e,tp)
	local g=Duel.GetMatchingGroup(s.fusmat,tp,LOCATION_GRAVE,0,nil)
	local tg=g:Filter(Card.IsType,nil,TYPE_TUNER)
	if tg:GetCount()==0 then return false end
	local reach={}
	for tc in aux.Next(tg) do
		local l=tc:GetLevel()
		if l>0 then reach[l]=true end
	end
	if next(reach)==nil then return false end
	local ng=g:Filter(Card.IsType,nil,TYPE_TUNER,false)
	for tc in aux.Next(ng) do
		local l=tc:GetLevel()
		if l>0 then
			local add={}
			for sm in pairs(reach) do add[sm+l]=true end
			for sm in pairs(add) do reach[sm]=true end
		end
	end
	return Duel.IsExistingMatchingCard(s.synall,tp,LOCATION_EXTRA,0,1,nil,e,tp,reach)
end
function s.canss(e,tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
end
function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.canfus(e,tp) or s.cansyn(e,tp) or s.canss(e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local opts={}
	if s.canfus(e,tp) then opts[#opts+1]=0 end
	if s.cansyn(e,tp) then opts[#opts+1]=1 end
	if s.canss(e,tp) then opts[#opts+1]=2 end
	if #opts==0 then return end
	local opt=opts[1]
	if #opts>1 then
		local names={aux.Stringid(id,5),aux.Stringid(id,6),aux.Stringid(id,7)}
		local t={}
		for i,v in ipairs(opts) do t[i]=names[v+1] end
		opt=opts[Duel.SelectOption(tp,table.unpack(t))+1]
	end
	if opt==0 then
		local mg=Duel.GetMatchingGroup(s.fusmat,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
		local sg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,tp)
		if sg:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local fc=sg:Select(tp,1,1,nil):GetFirst()
		if not fc then return end
		local mat=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
		if not mat or mat:GetCount()==0 then return end
		fc:SetMaterial(mat)
		Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		Duel.BreakEffect()
		Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		fc:CompleteProcedure()
	elseif opt==1 then
		local g=Duel.GetMatchingGroup(s.fusmat,tp,LOCATION_GRAVE,0,nil)
		local tg=g:Filter(Card.IsType,nil,TYPE_TUNER)
		local ng=g:Filter(Card.IsType,nil,TYPE_TUNER,false)
		if tg:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local tuner=tg:Select(tp,1,1,nil):GetFirst()
		local mat=Group.FromCards(tuner)
		if ng:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
			local sel=ng:Select(tp,0,math.min(4,ng:GetCount()),nil)
			mat:Merge(sel)
		end
		local sum=0
		for mc in aux.Next(mat) do sum=sum+mc:GetLevel() end
		local sg=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,e,tp,sum)
		if sg:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sc=sg:Select(tp,1,1,nil):GetFirst()
		if not sc then return end
		Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_SYNCHRO)
		Duel.BreakEffect()
		Duel.SpecialSummon(sc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)
		sc:CompleteProcedure()
	else
		local g=Duel.GetMatchingGroup(s.ssfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
		if g:GetCount()==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if not tc then return end
		if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_LEVEL)
			e1:SetValue(8)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
