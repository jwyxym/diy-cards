--龙族研习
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

	-- ① 速攻融合召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_TOGRAVE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+1400)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fusop)
	c:RegisterEffect(e1)

	-- ② 在墓地存在状态，自己基本分回复的场合：这张卡加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_RECOVER)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+1401)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end

-- 卡名记述判定（与 44990600~611 同口径）
function s.listed(c)
	if aux.IsCodeListed then return aux.IsCodeListed(c,44990600) end
	if c.ListsCode then return c:ListsCode(44990600) end
	return c:IsCode(44990600)
end
-- 单卡同时满足「龙族」+「有记述」，用作 gc（老核心 gc 只收 Card）
function s.dlisted(c)
	return c:IsRace(RACE_DRAGON) and s.listed(c)
end

-- 自肃
function s.splimcon(e)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),id+1500)>0
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	if c:IsRace(RACE_DRAGON) then return false end
	if c:IsLocation(LOCATION_EXTRA) then return true end
	return sumtype==SUMMON_TYPE_FUSION or sumtype==SUMMON_TYPE_SYNCHRO
		or sumtype==SUMMON_TYPE_XYZ or sumtype==SUMMON_TYPE_LINK
end

-- ① 常规素材池：手卡·场上（怪兽区）的怪兽，送墓地（不限记述）
function s.matfilter0(c)
	return c:IsLocation(LOCATION_HAND+LOCATION_MZONE) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeFusionMaterial() and c:IsAbleToGrave()
end
function s.matfilter1(c,e)
	return s.matfilter0(c) and not c:IsImmuneToEffect(e)
end
-- ① 追加素材池：自己墓地的怪兽，除外
function s.gyfilter(c)
	return c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeFusionMaterial() and c:IsAbleToRemove()
end
function s.gyfilter1(c,e)
	return s.gyfilter(c) and not c:IsImmuneToEffect(e)
end
-- 自肃下实际只能出龙族融合怪，显式过滤避免选中后被自肃拦下
function s.fusfilter(c,e,tp,m,gc,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_DRAGON)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,gc,chkf)
end
-- 追加模式合法性：某只「龙族且记述」的怪兽作必须使用素材
function s.check_extra(e,tp,mg,eg,chkf)
	local dgl=mg:Filter(s.dlisted,nil)
	if #dgl==0 then return false end
	local mg2=mg:Clone()
	mg2:Merge(eg)
	local dc=dgl:GetFirst()
	while dc do
		if Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,dc,chkf) then return true end
		dc=dgl:GetNext()
	end
	return false
end

function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local mg=Duel.GetMatchingGroup(s.matfilter0,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
		local dg=mg:Filter(Card.IsRace,nil,RACE_DRAGON)
		-- 常规模式：某只龙族作必须使用素材（Card）
		local dc=dg:GetFirst()
		while dc do
			if Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,dc,chkf) then return true end
			dc=dg:GetNext()
		end
		-- 追加模式：龙族且记述的怪兽作素材，墓地怪兽除外作素材
		local eg2=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil)
		if #eg2>0 then return s.check_extra(e,tp,mg,eg2,chkf) end
		return false
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	Duel.RegisterFlagEffect(tp,id+1500,RESET_PHASE+PHASE_END,0,1)
end

function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter1),tp,LOCATION_HAND+LOCATION_MZONE,0,nil,e)
	local eg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gyfilter1),tp,LOCATION_GRAVE,0,nil,e)
	local dg=mg:Filter(Card.IsRace,nil,RACE_DRAGON)
	local dgl=mg:Filter(s.dlisted,nil)
	if #dg==0 then return end

	-- 是否启用「把记述怪兽作素材 → 墓地怪兽除外作素材」
	local use_extra=false
	if #eg>0 and #dgl>0 and s.check_extra(e,tp,mg,eg,chkf)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		use_extra=true
	end

	local gc
	if use_extra then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
		gc=dgl:Select(tp,1,1,nil):GetFirst()
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
		gc=dg:Select(tp,1,1,nil):GetFirst()
	end

	local mat_mg=mg
	if use_extra then
		mat_mg=mg:Clone()
		mat_mg:Merge(eg)
	end
	local sg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mat_mg,gc,chkf)
	if #sg==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mat_mg,gc,chkf)
	tc:SetMaterial(mat)
	if mat:IsExists(Card.IsFacedown,1,nil) then
		Duel.ConfirmCards(1-tp,mat:Filter(Card.IsFacedown,nil))
	end
	-- 素材分两路：墓地部分除外，其余送墓地
	local rg=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	local gg=mat:Clone()
	gg:Sub(rg)
	if #rg>0 then Duel.Remove(rg,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION) end
	if #gg>0 then Duel.SendtoGrave(gg,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION) end
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end

-- ②
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and ev>0
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
	Duel.RegisterFlagEffect(tp,id+1500,RESET_PHASE+PHASE_END,0,1)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsAbleToHand() then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,Group.FromCards(c))
	end
end
