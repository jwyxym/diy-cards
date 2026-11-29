local s,id,o=GetID()
function s.initial_effect(c)
	-- 独立监听回卡组/额外（本卡自己的标记）
	local e_flag=Effect.CreateEffect(c)
	e_flag:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_flag:SetCode(EVENT_TO_DECK)
	e_flag:SetOperation(s.regflag)
	Duel.RegisterEffect(e_flag,0)
	local e_flagb=e_flag:Clone()
	e_flagb:SetCode(EVENT_TO_EXTRA)
	Duel.RegisterEffect(e_flagb,0)

	-- ① 效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,122650121)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_ANNOUNCE+CATEGORY_CONTROL)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	-- 盖放回合发动（cost：手卡1张回卡组）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCondition(s.actcon)
	e2:SetCost(s.actcost)
	c:RegisterEffect(e2)

	-- ② 效果 墓地触发（独立flag）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_LEAVE_GRAVE+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,122650122)
	e3:SetCondition(s.gycon)
	e3:SetTarget(s.gytg)
	e3:SetOperation(s.gyop)
	c:RegisterEffect(e3)
end

-- 独立标记函数
function s.regflag(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(0,id)==0 then
		Duel.RegisterFlagEffect(0,id,RESET_PHASE+PHASE_END,0,1)
	end
end

-- ==================== 盖放回合发动 ====================
function s.actcon(e)
	local c=e:GetHandler()
	return c:IsStatus(STATUS_SET_TURN) and c:IsLocation(LOCATION_ONFIELD)
end

function s.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

-- ==================== ① ====================
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local b1=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		local b2=Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		return b1 or b2
	end

	local b1=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	local b2=Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	
	local opt=0
	if b1 and b2 then
		opt=Duel.SelectOption(tp,aux.Stringid(id,6),aux.Stringid(id,7))
	elseif b2 then
		opt=1
	end
	e:SetLabel(opt)
	
	if opt==0 then
		local ac=Duel.AnnounceCard(tp,0x52a4,OPCODE_ISSETCARD,TYPE_MONSTER,OPCODE_ISTYPE,OPCODE_AND)
		Duel.SetTargetParam(ac)
		Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,0,0,0)
		if Duel.IsExistingMatchingCard(function(c) return c:IsXyzSummonable(nil) end,tp,LOCATION_EXTRA,0,1,nil) then
			Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
		end
	end
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local opt=e:GetLabel()
	
	if opt==0 then
		local ac=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
		if not ac or ac==0 then return end

		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
		local g=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		local tc=g:GetFirst()
		if not tc then return end

		-- 修改卡名
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(ac)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)

		-- 选中对方怪兽 → 永久夺取控制权
		if tc:IsControler(1-tp) then
			Duel.GetControl(tc,tp,0,0)
		end

		Duel.BreakEffect()

		if Duel.SelectYesNo(tp, aux.Stringid(id,5)) then
			local xyzg=Duel.GetMatchingGroup(function(xc) return xc:IsXyzSummonable(nil) end,tp,LOCATION_EXTRA,0,nil)
			if xyzg:GetCount()<=0 then return end
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local xc=xyzg:Select(tp,1,1,nil):GetFirst()
			if xc then
				Duel.XyzSummon(tp,xc,nil)
			end
		end
	else
		-- ●2：场上1张卡回到卡组最上面
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
	end
end

-- ==================== ② ====================
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and Duel.GetFlagEffect(0,id)>0
end

-- 筛选：卡组/墓地的赋辞魔陷，可盖放或者永续/场地
function s.gyfilter(c)
	if not c:IsSetCard(0x52a4) or not c:IsType(TYPE_SPELL+TYPE_TRAP) then return false end
	return c:IsSSetable() or c:IsType(TYPE_CONTINUOUS+TYPE_FIELD)
end

function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE+LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE+LOCATION_DECK)
end

function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil)
	local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end

	Duel.BreakEffect()

	local can_dual=tc:IsType(TYPE_CONTINUOUS+TYPE_FIELD)
	local opt=1
	if can_dual then
		opt=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))
	else
		if not tc:IsSSetable() then opt=0 end
	end
	
	local loc=LOCATION_SZONE
	if tc:IsType(TYPE_FIELD) then
		loc=LOCATION_FZONE
		local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
		if fc then Duel.Destroy(fc,REASON_EFFECT) end
	end

	if opt==0 then
		Duel.MoveToField(tc,tp,tp,loc,POS_FACEUP,true)
	else
		Duel.SSet(tp,tc)
	end
end
