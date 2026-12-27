-- 冰雪型 冰巫师兽
local s,id=GetID()
local SET_ICE_SNOW = 0xb96 -- 「冰雪型」

function s.initial_effect(c)
	-- ①：从手卡丢弃，特招墓地·除外的持有等级的「冰雪型」怪兽；墓地无3星以下「冰雪型」怪兽时可改为从卡组堆墓（卡名1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost1)
	e1:SetTarget(s.sptg1)
	e1:SetOperation(s.spop1)
	c:RegisterEffect(e1)

	-- ②：自己·对方回合，解放场上1只怪兽，墓地特招并适用对应效果（卡名1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_LEAVE_GRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+1)
	e2:SetCost(s.spcost2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end

-- 效果①：过滤器
function s.spfilter1(c,e,tp)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsLevelAbove(1)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.gy3filter(c)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsLevelAbove(1) and c:IsLevelBelow(3)
end
function s.tgfilter(c)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end

-- 效果①：Cost、Target、Operation
function s.spcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end
function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
	local b2=not Duel.IsExistingMatchingCard(s.gy3filter,tp,LOCATION_GRAVE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil)
	if chk==0 then return b1 or b2 end
	if b1 then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	end
	if b2 then
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	end
end
function s.spop1(e,tp,eg,ep,ev,re,r,rp)
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
	local b2=not Duel.IsExistingMatchingCard(s.gy3filter,tp,LOCATION_GRAVE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil)
	if not (b1 or b2) then return end
	if b2 and (not b1 or Duel.SelectYesNo(tp,aux.Stringid(id,2))) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoGrave(g,REASON_EFFECT)
		end
	elseif b1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.spfilter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
		if #g>0 then
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end

-- 效果②：解放怪兽的Cost检查与分类记录
function s.cfilter2(c,tp)
	return Duel.GetMZoneCount(tp,c)>0 and c:IsReleasable()
end
function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_MZONE,0,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter2,tp,LOCATION_MZONE,0,1,1,nil,tp)
	local tc=g:GetFirst()
	local flag=0
	if tc:IsSetCard(SET_ICE_SNOW) then
		local lv=tc:GetLevel()
		if lv>=1 and lv<=3 then
			flag=flag|1
		elseif lv>=4 then
			flag=flag|2
		end
	end
	if tc:IsType(TYPE_XYZ) then
		flag=flag|4
	end
	e:SetLabel(flag)
	Duel.Release(tc,REASON_COST)
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	local flag=e:GetLabel()
	Duel.SetTargetParam(flag)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	if (flag&1)~=0 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	end
	if (flag&4)~=0 then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	end
end

-- 效果②：三个分支的过滤器
function s.thfilter(c)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsAbleToHand()
end
function s.setfilter(c)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsSSetable()
end
function s.xyzfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsXyzSummonable(nil)
end

-- 效果②：特招及适用分支效果
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 从场上离开的场合除外
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(3300)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)

		local flag=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
		-- ● 3星以下的「冰雪型」怪兽
		if (flag&1)~=0 then
			local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
			if #g>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
				local sg=g:Select(tp,1,1,nil)
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,sg)
			end
		end
		-- ● 4星以上的「冰雪型」怪兽
		if (flag&2)~=0 then
			local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.setfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
			if #g>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
				local sg=g:Select(tp,1,1,nil)
				local tc=sg:GetFirst()
				if tc and Duel.SSet(tp,tc)>0 then
					if tc:IsType(TYPE_QUICKPLAY) then
						local e2=Effect.CreateEffect(c)
						e2:SetDescription(aux.Stringid(id,3))
						e2:SetType(EFFECT_TYPE_SINGLE)
						e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
						e2:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
						e2:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e2)
					elseif tc:IsType(TYPE_TRAP) then
						local e2=Effect.CreateEffect(c)
						e2:SetDescription(aux.Stringid(id,3))
						e2:SetType(EFFECT_TYPE_SINGLE)
						e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
						e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
						e2:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e2)
					end
				end
			end
		end
		-- ● 超量怪兽
		if (flag&4)~=0 then
			local g=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil)
			if #g>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local sg=g:Select(tp,1,1,nil)
				Duel.XyzSummon(tp,sg:GetFirst(),nil)
			end
		end
	end
end