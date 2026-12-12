--Homies’s Tie!
local s,id,o=GetID()
function s.initial_effect(c)
	--这个卡名在规则上也当作「融合」「homticom」卡使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x46)
	c:RegisterEffect(e0)
	local e0b=e0:Clone()
	e0b:SetValue(0x69e)
	c:RegisterEffect(e0b)

	--①：只用包含同盟怪兽的自己手卡·场上的怪兽为素材进行1次融合召唤。那之后，可以选墓地1只光·暗属性同盟怪兽给自己场上的怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_EQUIP+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fusop)
	c:RegisterEffect(e1)

	--②：这张卡在墓地存在，把自己场上1只只使用2只的同盟怪兽·融合怪兽·「homticom」怪兽为素材融合召唤的怪兽送去墓地才能发动。选那只融合怪兽使用的融合素材中的1只从墓地特殊召唤。其余的融合素材中的同盟怪兽尽可能地给这个效果特殊召唤的怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+EFFECT_COUNT_CODE_DUEL)
	e2:SetCost(s.spcost2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end

-- ==================== 效果 ① 包含同盟的手卡·场上融合 + 墓地光·暗属性同盟装备 ====================

function s.filter1(c,e)
	return c:IsLocation(LOCATION_HAND+LOCATION_MZONE) and not c:IsImmuneToEffect(e)
end

function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end

function s.fcheck(tp,sg,fc)
	return sg:IsExists(Card.IsFusionType,1,nil,TYPE_UNION)
end

function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
		aux.FCheckAdditional=s.fcheck
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		aux.FCheckAdditional=nil
		return res
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
end

function s.eqfilter1(c,tp)
	return c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsType(TYPE_UNION) and c:IsType(TYPE_MONSTER)
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
end

function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end

function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	aux.FCheckAdditional=s.fcheck
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	if #sg1>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tg=sg1:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
		aux.FCheckAdditional=nil
		tc:SetMaterial(mat1)
		Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		Duel.BreakEffect()
		if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
			tc:CompleteProcedure()
			--那之后，可以选墓地1只光·暗属性同盟怪兽给自己场上的怪兽装备
			if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
				and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.eqfilter1),tp,LOCATION_GRAVE,0,1,nil,tp)
				and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
				Duel.BreakEffect()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
				local ec=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter1),tp,LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
				local mc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
				if ec and mc and Duel.Equip(tp,ec,mc) then
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e1:SetCode(EFFECT_EQUIP_LIMIT)
					e1:SetLabelObject(mc)
					e1:SetValue(s.eqlimit)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					ec:RegisterEffect(e1)
					--【核心修复】赋予同盟装备状态标记，使魔陷区的解除特召与同盟效果可正常发动
					local e_us=Effect.CreateEffect(e:GetHandler())
					e_us:SetType(EFFECT_TYPE_SINGLE)
					e_us:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e_us:SetCode(EFFECT_UNION_STATUS)
					e_us:SetReset(RESET_EVENT+RESETS_STANDARD)
					ec:RegisterEffect(e_us)
				end
			end
		end
	else
		aux.FCheckAdditional=nil
	end
end

-- ==================== 效果 ② 墓地起动送墓融合怪兽，苏生1素材并尽量装备其余同盟素材 ====================

function s.fmatcheck(c)
	return c:IsType(TYPE_UNION+TYPE_FUSION) or c:IsSetCard(0x69e)
end

function s.mgfilter(c,tp,fc)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp) and c:GetReasonCard()==fc
		and (c:GetReason()&(REASON_FUSION+REASON_MATERIAL))==(REASON_FUSION+REASON_MATERIAL)
end

function s.spmatfilter(c,e,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp)
		and (c:GetReason()&(REASON_FUSION+REASON_MATERIAL))==(REASON_FUSION+REASON_MATERIAL)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.cfilter2(c,e,tp)
	if not (c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsAbleToGraveAsCost()
		and Duel.GetMZoneCount(tp,c)>0) then return false end
	local mg=c:GetMaterial()
	if not mg or #mg~=2 or mg:FilterCount(s.fmatcheck,nil)~=2 then return false end
	return mg:Filter(s.mgfilter,nil,tp,c):IsExists(Card.IsCanBeSpecialSummoned,1,nil,e,0,tp,false,false)
end

function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local fc=Duel.SelectMatchingCard(tp,s.cfilter2,tp,LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
	local old=e:GetLabelObject()
	if old then old:DeleteGroup() end
	local mg=fc:GetMaterial():Filter(s.mgfilter,nil,tp,fc)
	mg:KeepAlive()
	e:SetLabelObject(mg)
	Duel.SendtoGrave(fc,REASON_COST)
end

function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)
end

function s.eqmatfilter(c,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp)
		and (c:GetReason()&(REASON_FUSION+REASON_MATERIAL))==(REASON_FUSION+REASON_MATERIAL)
		and c:IsType(TYPE_UNION) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end

function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local mg=e:GetLabelObject()
	if not mg then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		local sg=mg:Filter(aux.NecroValleyFilter(s.spmatfilter),nil,e,tp)
		if #sg>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local sc=sg:Select(tp,1,1,nil):GetFirst()
			if sc and Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)>0 then
				local eqg=mg:Filter(aux.NecroValleyFilter(s.eqmatfilter),sc,tp)
				local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
				if #eqg>0 and ft>0 and sc:IsLocation(LOCATION_MZONE) and sc:IsFaceup() then
					if #eqg>ft then
						Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
						eqg=eqg:Select(tp,ft,ft,nil)
					end
					for ec in aux.Next(eqg) do
						if Duel.Equip(tp,ec,sc,true,true) then
							local e1=Effect.CreateEffect(e:GetHandler())
							e1:SetType(EFFECT_TYPE_SINGLE)
							e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
							e1:SetCode(EFFECT_EQUIP_LIMIT)
							e1:SetLabelObject(sc)
							e1:SetValue(s.eqlimit)
							e1:SetReset(RESET_EVENT+RESETS_STANDARD)
							ec:RegisterEffect(e1)
							local e_us=Effect.CreateEffect(e:GetHandler())
							e_us:SetType(EFFECT_TYPE_SINGLE)
							e_us:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
							e_us:SetCode(EFFECT_UNION_STATUS)
							e_us:SetReset(RESET_EVENT+RESETS_STANDARD)
							ec:RegisterEffect(e_us)
						end
					end
					Duel.EquipComplete()
				end
			end
		end
	end
	mg:DeleteGroup()
	e:SetLabelObject(nil)
end