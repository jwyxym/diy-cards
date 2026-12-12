-- c12260013.lua
-- 山水-流返｜速攻魔法
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,0x63a0)

	-- 盖放回合发动（速攻魔法专用）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCondition(s.actcon)
	e0:SetCost(s.actcost)
	c:RegisterEffect(e0)

	-- ① 主效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	-- ② 墓效
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+1000+EFFECT_COUNT_CODE_OATH)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end

--[[ ========== 盖放回合发动 ========== ]]
function s.pos_filter_up(c)
	return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsCanTurnSet()
end
function s.pos_filter_down(c)
	return c:IsFacedown() and c:IsLocation(LOCATION_MZONE) and c:IsCanChangePosition()
end

function s.actcon(e)
	local c=e:GetHandler()
	return c:IsStatus(STATUS_SET_TURN)
end

function s.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.pos_filter_up,tp,LOCATION_MZONE,0,1,nil)
			or Duel.IsExistingMatchingCard(s.pos_filter_down,tp,LOCATION_MZONE,0,1,nil)
	end
	local b1=Duel.IsExistingMatchingCard(s.pos_filter_up,tp,LOCATION_MZONE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.pos_filter_down,tp,LOCATION_MZONE,0,1,nil)
	local opt
	if b1 and b2 then
		opt=Duel.SelectOption(tp,aux.Stringid(id,7),aux.Stringid(id,8))
	elseif b1 then
		opt=0
	else
		opt=1
	end
	if opt==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
		local g=Duel.SelectMatchingCard(tp,s.pos_filter_up,tp,LOCATION_MZONE,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
		local g=Duel.SelectMatchingCard(tp,s.pos_filter_down,tp,LOCATION_MZONE,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.ConfirmCards(1-tp,g)
			local sel=Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5))
			if sel==0 then
				Duel.ChangePosition(g,POS_FACEUP_ATTACK)
			else
				Duel.ChangePosition(g,POS_FACEUP_DEFENSE)
			end
		end
	end
end

--[[ ========== 效果① ========== ]]
function s.mon_filter(c)
	return c:IsType(TYPE_MONSTER)
		and not c:IsAttribute(ATTRIBUTE_LIGHT)
		and not c:IsAttribute(ATTRIBUTE_DARK)
		and c:IsAbleToDeck()
end

function s.st_filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToDeck()
end

function s.ex_filter(c,e,tp)
	return c:IsSetCard(0x63a0)
		and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.set_filter(c,tp)
	return c:IsSetCard(0x63a0) and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ok1=Duel.IsExistingMatchingCard(s.mon_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
		local ok2=Duel.IsExistingMatchingCard(s.st_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
		return ok1 or ok2
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local ok1=Duel.IsExistingMatchingCard(s.mon_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	local ok2=Duel.IsExistingMatchingCard(s.st_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	if not ok1 and not ok2 then return end
	local opt
	if ok1 and ok2 then
		opt=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif ok1 then
		opt=0
	else
		opt=1
	end
	if opt==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,s.mon_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,3,nil)
		if g:GetCount()==0 then return end
		local attr=g:GetFirst():GetAttribute()
		local same=true
		local tc
		for tc in aux.Next(g) do
			if tc:GetAttribute()~=attr then
				same=false
				break
			end
		end
		Duel.SendtoDeck(g,nil,2,REASON_EFFECT)
		if same then
			if Duel.GetLocationCountFromEx(tp)>0
				and Duel.IsExistingMatchingCard(s.ex_filter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
				and Duel.SelectYesNo(tp,aux.Stringid(id,9)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local sg=Duel.SelectMatchingCard(tp,s.ex_filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
				if sg:GetCount()>0 then
					Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
				end
			end
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,s.st_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,3,nil)
		if g:GetCount()==0 then return end
		local is_spell = g:GetFirst():IsType(TYPE_SPELL)
		local same=true
		local tc
		for tc in aux.Next(g) do
			if tc:IsType(TYPE_SPELL) ~= is_spell then
				same=false
				break
			end
		end
		Duel.SendtoDeck(g,nil,2,REASON_EFFECT)
		if same then
			if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
				and Duel.IsExistingMatchingCard(s.set_filter,tp,LOCATION_DECK,0,1,nil,tp)
				and Duel.SelectYesNo(tp,aux.Stringid(id,10)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
				local sg=Duel.SelectMatchingCard(tp,s.set_filter,tp,LOCATION_DECK,0,1,1,nil,tp)
				if sg:GetCount()>0 then
					Duel.SSet(tp,sg)
				end
			end
		end
	end
end

--[[ ========== 效果② ========== ]]
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEDOWN) and c:IsPreviousLocation(LOCATION_ONFIELD)
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHand() end
	Duel.SetTargetCard(c)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end

-- ② 那之后：直接选怪兽，自动判断方向（不分选项）
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SendtoHand(c,nil,REASON_EFFECT)~=0 and c:IsLocation(LOCATION_HAND) then
		local g=Duel.GetMatchingGroup(Card.IsCanChangePosition,tp,LOCATION_MZONE,0,nil)
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,11)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
			local sc=g:Select(tp,1,1,nil):GetFirst()
			if not sc then return end
			if sc:IsFacedown() then
				Duel.ConfirmCards(1-tp,sc)
				local sel=Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5))
				if sel==0 then
					Duel.ChangePosition(sc,POS_FACEUP_ATTACK)
				else
					Duel.ChangePosition(sc,POS_FACEUP_DEFENSE)
				end
			else
				Duel.ChangePosition(sc,POS_FACEDOWN_DEFENSE)
			end
		end
	end
end
