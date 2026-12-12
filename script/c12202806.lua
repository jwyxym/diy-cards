--地下偶像育成
local s,id,o=GetID()
function s.initial_effect(c)
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_RELEASE+CATEGORY_REMOVE)
		e1:SetType(EFFECT_TYPE_ACTIVATE)
		e1:SetCode(EVENT_FREE_CHAIN)
		e1:SetTarget(s.cl_rittg)
		e1:SetOperation(s.cl_ritop)
		c:RegisterEffect(e1)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition1)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
end
function s.cl_ritfilter(c,e,tp)
	if not (c:IsSetCard(0xa05) and c:GetOriginalType()&TYPE_RITUAL~=0 and c:GetLevel()>0) then return false end
	if c:IsLocation(LOCATION_SZONE) and not c:IsFaceup() then return false end
	return true
end
function s.cl_gravefilter(c,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:GetLevel()>0 and c:IsRace(RACE_ROCK) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
--主要怪兽区的怪兽（额外怪兽区序列 5/6 不算：解放它腾不出主要怪兽区的格子）
function s.cl_mainmon(c)
	return c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5
end
--主要怪兽区是否还有空格
function s.cl_mainfree(tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
--素材池：手卡·场上的怪兽经引擎的 IsCanBeRitualMaterial 过滤＋墓地岩石族
function s.cl_getmat(tp,c)
	local mg=Duel.GetRitualMaterial(tp):Filter(Card.IsCanBeRitualMaterial,c,c)
	mg:RemoveCard(c)
	mg:Merge(Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_gravefilter),tp,LOCATION_GRAVE,0,nil,tp))
	return mg
end
--素材子集的合法性：等级合计在仪式怪兽等级以上；主要怪兽区满时还必须含主要怪兽区的怪兽
function s.cl_ritcheck(g,tp,c,lv,needfield)
	if needfield and not g:IsExists(s.cl_mainmon,1,nil) then return false end
	return aux.RitualCheck(g,tp,c,lv,"Greater")
end
--仪式怪兽候选：素材等级足够；主要怪兽区满时素材池里必须有主要怪兽区的怪兽（解放后腾出格子）
function s.cl_ritmat(c,e,tp)
	if not s.cl_ritfilter(c,e,tp) then return false end
	local mg=s.cl_getmat(tp,c)
	if not s.cl_mainfree(tp) and not mg:IsExists(s.cl_mainmon,1,nil) then return false end
	local sum=0
	for tc in aux.Next(mg) do
		sum=sum+tc:GetLevel()
		if sum>=c:GetLevel() then return true end
	end
	return false
end
function s.cl_rittg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.cl_ritmat,tp,LOCATION_HAND+LOCATION_SZONE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_SZONE)
end
function s.cl_ritop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.cl_ritmat,tp,LOCATION_HAND+LOCATION_SZONE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	local mg=s.cl_getmat(tp,tc)
	if mg:GetCount()==0 then return end
	local lv=tc:GetLevel()
	local needfield=not s.cl_mainfree(tp)
	--条件满足时必须完成仪式召唤：素材选择可取消，但取消后重新要求选，不会无事发生
	local mat=nil
	aux.GCheckAdditional=aux.RitualCheckAdditional(tc,lv,"Greater")
	while not mat do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		mat=mg:SelectSubGroup(tp,s.cl_ritcheck,true,1,lv,tp,tc,lv,needfield)
	end
	aux.GCheckAdditional=nil
	tc:SetMaterial(mat)
	if tc:IsLocation(LOCATION_SZONE) then
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_ADD_TYPE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetValue(TYPE_MONSTER)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	local mat2=mat:Filter(s.cl_gravefilter,nil,tp)
	local mat1=mat:Clone()
	mat1:Sub(mat2)
	if mat2:GetCount()>0 then
		Duel.HintSelection(mat2)
		Duel.Remove(mat2,POS_FACEUP,REASON_MATERIAL+REASON_RITUAL)
	end
	if mat1:GetCount()>0 then
		Duel.ReleaseRitualMaterial(mat1)
	end
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,true,true,POS_FACEUP)
	tc:CompleteProcedure()
end
function s.filter1(c,e,tp)
	return c:IsSetCard(0xa05) and c:IsType((TYPE_SPELL|TYPE_TRAP))
end
function s.condition1(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.filter1,tp,(LOCATION_GRAVE|LOCATION_REMOVED),0,1,nil,e,tp)
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.filter2(c,e,tp)
	return c:IsSetCard(0xa05) and c:IsType((TYPE_SPELL|TYPE_TRAP)) and c:IsSSetable()
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter2,tp,(LOCATION_GRAVE|LOCATION_REMOVED),0,1,nil,e,tp) end
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g3=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter2),tp,(LOCATION_GRAVE|LOCATION_REMOVED),0,1,2,nil,e,tp)
	local r4=0
	if #g3>0 then
		r4=Duel.SSet(tp,g3)
	end
end
