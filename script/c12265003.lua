-- c12265003.lua
-- 赋辞·永续陷阱
local s,id,o=GetID()
function s.initial_effect(c)
	--规则上当作「赋辞」卡使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x52a4)
	c:RegisterEffect(e0)

	-- 独立监听回卡组/额外（本卡自己的标记）
	local e_flag=Effect.CreateEffect(c)
	e_flag:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_flag:SetCode(EVENT_TO_DECK)
	e_flag:SetOperation(s.regflag)
	Duel.RegisterEffect(e_flag,0)
	local e_flagb=e_flag:Clone()
	e_flagb:SetCode(EVENT_TO_EXTRA)
	Duel.RegisterEffect(e_flagb,0)

	--盖放回合发动（参考R-ACE的陷阱盖放回合发动机制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCondition(s.actcon)
	e1:SetCost(s.actcost)
	c:RegisterEffect(e1)

	--Activate
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e2)

	--① 1回合1次，送墓/回卡组，特召赋辞怪兽
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.opt1tg)
	e3:SetOperation(s.opt1op)
	c:RegisterEffect(e3)

	--② 墓地：本回合有卡回到卡组/额外，效果发动时发动
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,122650032)
	e4:SetCondition(s.gycon)
	e4:SetTarget(s.gytg)
	e4:SetOperation(s.gyop)
	c:RegisterEffect(e4)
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
-- 筛选「赋辞」卡（手卡·场上·墓地）
function s.cfilter(c)
	return c:IsSetCard(0x52a4) and (c:IsAbleToGrave() or c:IsAbleToDeck())
end

-- 筛选要特召的「赋辞」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x52a4) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.opt1tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 必须自己手卡·场上·墓地有「赋辞」卡
		local has_card=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
		-- 必须卡组·额外有「赋辞」怪兽
		local has_sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp)
		return has_card and has_sp
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end

function s.opt1op(e,tp,eg,ep,ev,re,r,rp)
	-- 1. 选1张「赋辞」卡（手卡/场上/墓地）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()==0 then return end
	local tc=g:GetFirst()
	local cname=tc:GetOriginalCode() -- 获取原本卡名

	-- 2. 处理卡的移动
	if tc:IsLocation(LOCATION_GRAVE) then
		-- 如果是墓地的卡，回卡组
		Duel.HintSelection(g)
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	else
		-- 如果是手卡或场上，送墓
		Duel.HintSelection(g)
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
	Duel.BreakEffect()

	-- 3. 特召和原本卡名不同的「赋辞」怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local sg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil,e,tp)
	local rg=sg:Filter(function(c)
		return c:GetCode()~=cname and c:GetOriginalCode()~=cname
	end,nil)
	if rg:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local spg=rg:Select(tp,1,1,nil)
		if spg:GetCount()>0 then
			Duel.SpecialSummon(spg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end

-- ==================== ② ====================
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and Duel.GetFlagEffect(0,id)>0
end

function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 只要对方有手卡，就可以发动
		return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_HAND)
end

function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	-- 1. 确认对方手卡
	local g=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
	if g:GetCount()==0 then return end
	Duel.ConfirmCards(tp,g)
	
	-- 2. 选1张回到对方卡组最上面
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 then
		Duel.SendtoDeck(sg,1-tp,SEQ_DECKTOP,REASON_EFFECT)
		Duel.ShuffleHand(1-tp)
	end

	-- 3. 那之后，对方选择适用效果
	if Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)>0 then
		local opt=Duel.SelectOption(1-tp,aux.Stringid(id,3),aux.Stringid(id,4))
		if opt==0 then
			-- ●让自身手卡的1张卡回到卡组最下面，自身抽1张
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TODECK)
			local dg=Duel.SelectMatchingCard(1-tp,Card.IsAbleToDeck,1-tp,LOCATION_HAND,0,1,1,nil)
			if dg:GetCount()>0 then
				Duel.SendtoDeck(dg,1-tp,SEQ_DECKBOTTOM,REASON_EFFECT)
				Duel.BreakEffect()
				Duel.Draw(1-tp,1,REASON_EFFECT)
			end
		else
			-- ●自身的下1次抽卡阶段的通常抽卡变成2张
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_DRAW_COUNT)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetTargetRange(0,1)
			e1:SetValue(2)
			e1:SetReset(RESET_PHASE+PHASE_DRAW)
			Duel.RegisterEffect(e1,1-tp)
		end
	end
end
