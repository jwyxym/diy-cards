--甜美存在
local s,id=GetID()
local COUNTER_EARTH=0xa34
local LISTED_CODES={65200400,65200405,65200410,65200430,65200435,65200425,65200420,65200460}
function s.initial_effect(c)
	aux.AddCodeList(c,65200400)
	c:EnableReviveLimit()
	-- 融合素材：恶魔族·暗属性3只 或 有「暴食的安纳提玛·拉拉安瑟姆」卡名记述的怪兽2只
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_FUSION_MATERIAL)
	e0:SetCondition(s.fcondition)
	e0:SetOperation(s.foperation)
	c:RegisterEffect(e0)
	--① 特殊召唤成功：从自己墓地除外素材，把1只恶魔族融合怪兽融合召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id*10+1)
	e1:SetTarget(s.gftg)
	e1:SetOperation(s.gfop)
	c:RegisterEffect(e1)
	--② 墓地·除外有怪兽特殊召唤：取除3个土之印，抽2，送1只恶魔族怪兽去墓地
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id*10+2)
	e2:SetCondition(s.spcon)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ===== 融合素材 =====
function s.darkfiend(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.is_listed(c)
	if c:IsCode(65200400) or aux.IsCodeListed(c,65200400) then return true end
	for _,code in ipairs(LISTED_CODES) do
		if c:IsCode(code) or c:GetOriginalCode()==code then return true end
	end
	return false
end
function s.ffilter(c,fc)
	if not c:IsCanBeFusionMaterial(fc) then return false end
	return s.darkfiend(c) or s.is_listed(c)
end
function s.fcondition(e,g,gc,chkf)
	local c=e:GetHandler()
	local tp=c:GetControler()
	if g==nil then
		if Duel.GetMustMaterial and aux.MustMaterialCheck then
			return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL)
		end
		return true
	end
	if Duel.GetMustMaterial and aux.MustMaterialCheck then
		if not aux.MustMaterialCheck(g,tp,EFFECT_MUST_BE_FMATERIAL) then return false end
	end
	local mg=g:Filter(s.ffilter,c,c)
	if gc and not mg:IsContains(gc) then return false end
	if chkf~=PLAYER_NONE and Duel.GetLocationCountFromEx(tp,tp,mg,c)<=0 then return false end
	local d=mg:Filter(s.darkfiend,nil):GetCount()
	local l=mg:Filter(s.is_listed,nil):GetCount()
	if gc then
		if s.darkfiend(gc) then d=d-1 else d=-99 end
		if s.is_listed(gc) then l=l-1 else l=-99 end
	end
	return d>=3 or l>=2
end
function s.foperation(e,tp,eg,ep,ev,re,r,rp,gc,chkf)
	local c=e:GetHandler()
	local mg=eg:Filter(s.ffilter,c,c)
	local dmg=mg:Filter(s.darkfiend,nil)
	local lmg=mg:Filter(s.is_listed,nil)
	local can3=dmg:GetCount()>=3
	local can2=lmg:GetCount()>=2
	local use3
	if can3 and can2 then
		use3=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))==0
	elseif can3 then
		use3=true
	elseif can2 then
		use3=false
	else
		Duel.SetFusionMaterial(Group.CreateGroup())
		return
	end
	local pool,k=use3 and dmg or lmg,use3 and 3 or 2
	local gc_ok=gc and pool:IsContains(gc)
	if gc_ok then
		pool=pool:Clone()
		pool:RemoveCard(gc)
		k=k-1
	end
	local sg
	if k<=0 then
		sg=Group.CreateGroup()
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
		sg=pool:Select(tp,k,k,nil)
	end
	if gc_ok then sg:AddCard(gc) end
	if #sg==k+(gc_ok and 1 or 0) then
		Duel.SetFusionMaterial(sg)
	else
		Duel.SetFusionMaterial(Group.CreateGroup())
	end
end
-- ===== ① =====
function s.gffilter(c,e,tp,mg)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_FIEND)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(mg,nil,tp)
end
function s.gftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg=Duel.GetMatchingGroup(s.gymat,tp,LOCATION_GRAVE,0,nil)
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.gffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.gymat(c)
	return c:IsType(TYPE_MONSTER)
end
function s.gfop(e,tp,eg,ep,ev,re,r,rp)
	local mg=Duel.GetMatchingGroup(s.gymat,tp,LOCATION_GRAVE,0,nil)
	local g=Duel.GetMatchingGroup(s.gffilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
	if #mat==0 then return end
	tc:SetMaterial(mat)
	Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
-- ===== ② =====
function s.spfilter2(c,tp)
	return c:GetControler()==tp and c:IsType(TYPE_MONSTER)
		and c:IsPreviousLocation(LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spfilter2,1,nil,tp)
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=3 end
	Duel.RemoveCounter(tp,1,0,COUNTER_EARTH,3,REASON_COST)
end
function s.gyfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=2
		and Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Draw(tp,2,REASON_EFFECT)
	local g=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
	if #g>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local sg=g:Select(tp,1,1,nil)
		if #sg>0 then Duel.SendtoGrave(sg,REASON_EFFECT) end
	end
end
