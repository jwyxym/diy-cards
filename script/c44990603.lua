--净化吐息
local s,id=GetID()
function s.initial_effect(c)
	-- 注册有「阿莱克丝塔萨」的卡名记述
	aux.AddCodeList(c,44990600)

	-- 这些效果发动的回合，自己不是龙族怪兽不能从额外卡组特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e0:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e0:SetTargetRange(1,0)
	e0:SetCondition(s.splimcon)
	e0:SetTarget(s.splimit)
	c:RegisterEffect(e0)

	-- ① 融合召唤 + 那之后失去等级×300伤害
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_TOGRAVE+CATEGORY_TODECK+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+300)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fsop)
	c:RegisterEffect(e1)

	-- ② 墓地除外自身，墓地的记述怪兽加入手卡或特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+301)
	e2:SetCost(s.gycost)
	e2:SetTarget(s.thsptg)
	e2:SetOperation(s.thspop)
	c:RegisterEffect(e2)
end

-- 卡名记述判定（与 44990600~610 同口径）
function s.listed(c)
	if aux.IsCodeListed then return aux.IsCodeListed(c,44990600) end
	if c.ListsCode then return c:ListsCode(44990600) end
	return c:IsCode(44990600)
end

-- 自肃
function s.splimcon(e)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),id+400)>0
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	if c:IsRace(RACE_DRAGON) then return false end
	if c:IsLocation(LOCATION_EXTRA) then return true end
	return sumtype==SUMMON_TYPE_FUSION or sumtype==SUMMON_TYPE_SYNCHRO
		or sumtype==SUMMON_TYPE_XYZ or sumtype==SUMMON_TYPE_LINK
end

-- 对方不能对应这张卡的发动把怪兽的效果发动
function s.chainlm(e,rp,tp)
	return rp==tp or not e:IsActiveType(TYPE_MONSTER)
end

-- ① 常规素材池：手卡·场上的记述怪兽（送墓地）
function s.filter0(c)
	return c:IsLocation(LOCATION_HAND+LOCATION_MZONE) and c:IsType(TYPE_MONSTER)
		and s.listed(c) and c:IsCanBeFusionMaterial() and c:IsAbleToGrave()
end
function s.filter1(c,e)
	return s.filter0(c) and not c:IsImmuneToEffect(e)
end
-- ① 追加素材池：自己墓地的怪兽（回到卡组）
function s.gyfilter(c)
	return c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeFusionMaterial() and c:IsAbleToDeck()
end
function s.gyfilter1(c,e)
	return s.gyfilter(c) and not c:IsImmuneToEffect(e)
end
-- ① 可融合召唤的记述融合怪兽
function s.fusfilter(c,e,tp,m,chkf)
	return c:IsType(TYPE_FUSION) and s.listed(c)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end
-- 追加池只对「阿莱克丝塔萨」本体开放
function s.fusfilter_alex(c,e,tp,m,chkf)
	return c:IsCode(44990600) and s.fusfilter(c,e,tp,m,chkf)
end

function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local mg=Duel.GetMatchingGroup(s.filter0,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
		if Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,chkf) then return true end
		-- 「阿莱克丝塔萨」融合召唤的场合，墓地怪兽也能回卡组作素材
		local eg2=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil)
		local mg2=mg:Clone()
		mg2:Merge(eg2)
		return Duel.IsExistingMatchingCard(s.fusfilter_alex,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,chkf)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		Duel.SetChainLimit(s.chainlm)
	end
	Duel.RegisterFlagEffect(tp,id+400,RESET_PHASE+PHASE_END,0,1)
end

function s.fsop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter1),tp,LOCATION_HAND+LOCATION_MZONE,0,nil,e)
	local eg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gyfilter1),tp,LOCATION_GRAVE,0,nil,e)
	local mg2=mg:Clone()
	if #eg>0 then mg2:Merge(eg) end

	-- 候选融合怪：常规池 + （仅600可用的）追加池结果
	local sg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,chkf)
	local alex=Duel.GetMatchingGroup(s.fusfilter_alex,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,chkf)
	local c2=alex:GetFirst()
	while c2 do
		if not sg:IsContains(c2) then sg:AddCard(c2) end
		c2=alex:GetNext()
	end
	if #sg==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()

	-- 选的是「阿莱克丝塔萨」才询问是否启用墓地回卡组素材
	local mat_mg=mg
	if tc:IsCode(44990600) and #eg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
		mat_mg=mg2
	end
	local mat=Duel.SelectFusionMaterial(tp,tc,mat_mg,nil,chkf)
	tc:SetMaterial(mat)
	if mat:IsExists(Card.IsFacedown,1,nil) then
		Duel.ConfirmCards(1-tp,mat:Filter(Card.IsFacedown,nil))
	end
	-- 素材分两路：墓地部分回卡组，其余送墓地
	local rg=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	local gg=mat:Clone()
	gg:Sub(rg)
	if #rg>0 then Duel.SendtoDeck(rg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION) end
	if #gg>0 then Duel.SendtoGrave(gg,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION) end
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
	-- 那之后，自己失去那只怪兽等级×300伤害
	Duel.BreakEffect()
	local lv=tc:GetLevel()
	if lv>0 then Duel.Damage(tp,lv*300,REASON_EFFECT) end
end

-- ②
function s.thspfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and s.listed(c)
		and (c:IsAbleToHand() or c:IsCanBeSpecialSummoned(e,0,tp,false,false))
end
function s.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if c.IsAbleToRemoveAsCost then return c:IsAbleToRemoveAsCost() end
		return c:IsAbleToRemove()
	end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
	Duel.RegisterFlagEffect(tp,id+400,RESET_PHASE+PHASE_END,0,1)
end
function s.thsptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.thspfilter(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.thspfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.thspfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.thspop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	local b1=tc:IsAbleToHand()
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	if not b1 and not b2 then return end
	local op
	if b1 and b2 then op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b1 then op=0
	else op=1 end
	if op==0 then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,Group.FromCards(tc))
	else
		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
			local c=e:GetHandler()
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
			Duel.SpecialSummonComplete()
		end
	end
end
