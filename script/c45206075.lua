--永殇融合
local s,id=GetID()

function s.initial_effect(c)
	--①：展示额外卡组1只只有固定卡名作为融合素材的融合怪兽才能发动。把自己额外卡组的怪兽作为融合素材，把展示的那只融合怪兽融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

-- 「只有固定卡名作为融合素材」的融合怪兽判断：
-- 素材以卡名记载（c.material 有内容），字段/泛用类条件不算
-- 注：material_setcode 表示卡名素材属于某字段（如「电子龙」），material_type 表示卡名素材含某类怪兽
-- 仅用 c.material（卡名记载）+ material_setcode 作为混合写法的排除依据
function s.revfilter(c)
	if not c:IsType(TYPE_FUSION) then return false end
	if c.material_setcode then return false end
	if not c.material or next(c.material)==nil then return false end
	if c:GetAttack()<3000 then return false end
	return true
end

-- 自己额外卡组的怪兽作为融合素材
function s.mfilter(c,e)
	return c:IsCanBeFusionMaterial() and not c:IsImmuneToEffect(e)
end

function s.fusfilter(c,e,tp,m,chkf)
	return s.revfilter(c)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local chkf=tp
	if chk==0 then
		local mg=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_EXTRA,0,nil,e)
		return Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,chkf)
	end
	local mg=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_EXTRA,0,nil,e)
	local g=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,chkf)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local sg=g:Select(tp,1,1,nil)
	Duel.ConfirmCards(1-tp,sg)
	e:SetLabelObject(sg:GetFirst())
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked() end
	local tc=e:GetLabelObject()
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,tp,LOCATION_EXTRA)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if not tc or not tc:IsLocation(LOCATION_EXTRA) then return end
	if not tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) then return end
	local chkf=tp
	local mg=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_EXTRA,0,nil,e)
	mg:RemoveCard(tc)
	if not tc:CheckFusionMaterial(mg,nil,chkf) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
	if not mat or mat:GetCount()==0 then return end
	tc:SetMaterial(mat)
	Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end

return s
