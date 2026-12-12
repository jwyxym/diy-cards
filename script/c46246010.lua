--Giant-slaying song
local s,id,o=GetID()
function s.initial_effect(c)
	--①：自己场上存在「homticom」融合怪兽的场合，对方把效果发动时才能发动。那个效果无效，那张卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.discon)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)

	--②：把墓地这张卡除外才能发动。自己魔法陷阱区域1只「homticom」同盟怪兽或者墓地1只「homticom」融合怪兽特殊召唤。那之后，可以用包含场上的同盟怪兽以及融合怪兽的自己手卡·场上的怪兽进行1次融合·连接召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_SUMMON+TIMING_SPSUMMON+TIMING_MAIN_END+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o*100)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end

-- ==================== 效果 ① 反击无效并除外 ====================

function s.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0x69e) and c:IsType(TYPE_FUSION)
end

function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and Duel.IsChainDisablable(ev)
		and Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_MZONE,0,1,nil)
end

function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return aux.nbcon(tp,re) end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end

function s.disop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)
	end
end

-- ==================== 效果 ② 墓地除外特召 + 包含场上同盟与融合的融合·连接召唤 ====================

function s.spfilter_sz(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x69e)
		and (c:IsType(TYPE_UNION) or c:GetOriginalType()&TYPE_UNION~=0)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.spfilter_gy(c,e,tp)
	return c:IsSetCard(0x69e) and c:IsType(TYPE_FUSION)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter_sz,tp,LOCATION_SZONE,0,1,nil,e,tp)
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter_gy,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_SZONE+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
end

--融合辅助校验：限制手卡·场上怪兽，且必须同时包含场上的同盟怪兽与融合怪兽
function s.ffilter1(c,e)
	return c:IsLocation(LOCATION_HAND+LOCATION_MZONE) and not c:IsImmuneToEffect(e)
end

function s.ffilter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end

function s.fcheck_u(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsFusionType(TYPE_UNION)
end

function s.fcheck_f(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsFusionType(TYPE_FUSION)
end

function s.fcheck(tp,sg,fc)
	return sg:IsExists(s.fcheck_u,1,nil) and sg:IsExists(s.fcheck_f,1,nil)
end

--连接辅助校验：临时绑定强制素材检测与安全清理
function s.lufilter(c)
	return c:IsFaceup() and c:IsType(TYPE_UNION)
end

function s.lffilter(c)
	return c:IsFaceup() and c:IsType(TYPE_FUSION)
end

function s.reg_lmust(c,tp)
	local e=Effect.CreateEffect(c)
	e:SetType(EFFECT_TYPE_FIELD)
	e:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE)
	e:SetCode(EFFECT_MUST_BE_LMATERIAL)
	e:SetRange(LOCATION_MZONE)
	e:SetTargetRange(1,0)
	e:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e,true)
	return e
end

function s.lnk_can_summon(lc,u,f,tp)
	if not lc:IsType(TYPE_LINK) then return false end
	local e1=s.reg_lmust(u,tp)
	local e2=nil
	if f~=u then e2=s.reg_lmust(f,tp) end
	local res=lc:IsLinkSummonable(nil)
	e1:Reset()
	if e2 then e2:Reset() end
	return res
end

function s.lnk_monster_check(lc,ug,fg,tp)
	if not lc:IsType(TYPE_LINK) then return false end
	for u in aux.Next(ug) do
		for f in aux.Next(fg) do
			if s.lnk_can_summon(lc,u,f,tp) then
				return true
			end
		end
	end
	return false
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local b1=Duel.IsExistingMatchingCard(s.spfilter_sz,tp,LOCATION_SZONE,0,1,nil,e,tp)
	local b2=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter_gy),tp,LOCATION_GRAVE,0,1,nil,e,tp)
	local sel=0
	if b1 and b2 then
		sel=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b1 then
		sel=0
	elseif b2 then
		sel=1
	else
		return
	end
	local spg=nil
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	if sel==0 then
		spg=Duel.SelectMatchingCard(tp,s.spfilter_sz,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	else
		spg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter_gy),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	end
	if not spg or #spg==0 or Duel.SpecialSummon(spg,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	--刷新场上状态，使刚特殊召唤出来的同盟/融合怪兽可以立即参与融合·连接召唤判定
	Duel.AdjustAll()

	--检测融合召唤可行性
	local chkf=tp
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.ffilter1,nil,e)
	aux.FCheckAdditional=s.fcheck
	local sg_fus=Duel.GetMatchingGroup(s.ffilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg_fus2=nil
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp):Filter(s.ffilter1,nil,e)
		local mf=ce:GetValue()
		sg_fus2=Duel.GetMatchingGroup(s.ffilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	aux.FCheckAdditional=nil
	local b_fus=(#sg_fus>0) or (sg_fus2~=nil and #sg_fus2>0)

	--检测连接召唤可行性
	local ug=Duel.GetMatchingGroup(s.lufilter,tp,LOCATION_MZONE,0,nil)
	local fg=Duel.GetMatchingGroup(s.lffilter,tp,LOCATION_MZONE,0,nil)
	local sg_lnk=Group.CreateGroup()
	if #ug>0 and #fg>0 then
		sg_lnk=Duel.GetMatchingGroup(s.lnk_monster_check,tp,LOCATION_EXTRA,0,nil,ug,fg,tp)
	end
	local b_lnk=#sg_lnk>0

	if (b_fus or b_lnk) and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
		Duel.BreakEffect()
		local op=0
		if b_fus and b_lnk then
			op=Duel.SelectOption(tp,aux.Stringid(id,5),aux.Stringid(id,6))
		elseif b_fus then
			op=0
		else
			op=1
		end
		if op==0 then
			--执行融合召唤
			aux.FCheckAdditional=s.fcheck
			local sg=sg_fus:Clone()
			if sg_fus2 then sg:Merge(sg_fus2) end
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local tc=sg:Select(tp,1,1,nil):GetFirst()
			if sg_fus:IsContains(tc) and (sg_fus2==nil or not sg_fus2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
				local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
				aux.FCheckAdditional=nil
				tc:SetMaterial(mat1)
				Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				Duel.BreakEffect()
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			elseif ce and mg2 then
				local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
				aux.FCheckAdditional=nil
				local fop=ce:GetOperation()
				fop(ce,e,tp,tc,mat2)
			end
			aux.FCheckAdditional=nil
			tc:CompleteProcedure()
		else
			--执行连接召唤
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local lc=sg_lnk:Select(tp,1,1,nil):GetFirst()
			local valid_u=ug:Filter(function(uc)
				return fg:IsExists(function(fc) return s.lnk_can_summon(lc,uc,fc,tp) end,1,nil)
			end,nil)
			local u=valid_u:GetFirst()
			if #valid_u>1 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_LMATERIAL)
				u=valid_u:Select(tp,1,1,nil):GetFirst()
			end
			local valid_f=fg:Filter(function(fc)
				return s.lnk_can_summon(lc,u,fc,tp)
			end,nil)
			local f=valid_f:GetFirst()
			if #valid_f>1 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_LMATERIAL)
				f=valid_f:Select(tp,1,1,nil):GetFirst()
			end
			--在连接召唤完成或无效后自动清零强制素材标记，防止污染后续连锁
			local e_u=s.reg_lmust(u,tp)
			local e_f=nil
			if f~=u then e_f=s.reg_lmust(f,tp) end
			local e_clean=Effect.CreateEffect(e:GetHandler())
			e_clean:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e_clean:SetCode(EVENT_SPSUMMON_SUCCESS)
			e_clean:SetReset(RESET_PHASE+PHASE_END)
			e_clean:SetOperation(function(ce_ev)
				if e_u then e_u:Reset() end
				if e_f then e_f:Reset() end
				ce_ev:Reset()
			end)
			Duel.RegisterEffect(e_clean,tp)
			local e_clean2=e_clean:Clone()
			e_clean2:SetCode(EVENT_SPSUMMON_NEGATED)
			Duel.RegisterEffect(e_clean2,tp)
			Duel.LinkSummon(tp,lc,nil)
		end
	end
end