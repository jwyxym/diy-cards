-- c12265007.lua
-- 赋辞怪兽【独立标记版本，仅本卡自己识别回卡组/额外事件】
local s,id,o=GetID()
function s.initial_effect(c)
	-- 本卡独立监听：EVENT_TO_DECK / EVENT_TO_EXTRA
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_TO_DECK)
	e0:SetOperation(s.regflag)
	Duel.RegisterEffect(e0,0)
	local e0b=e0:Clone()
	e0b:SetCode(EVENT_TO_EXTRA)
	Duel.RegisterEffect(e0b,0)

	-- ① 从场上·墓地选1张「赋辞」洗回卡组，从卡组·额外送墓1张卡名不同的「赋辞」，之后特召自身
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,122650071)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e1:SetTarget(s.opt1tg)
	e1:SetOperation(s.opt1op)
	c:RegisterEffect(e1)

	-- ② 墓地效果（仅当本回合发生过回卡组/额外，本卡自己的flag才开启）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,122650072)
	e2:SetCondition(s.opt2con)
	e2:SetTarget(s.opt2tg)
	e2:SetOperation(s.opt2op)
	c:RegisterEffect(e2)
end

-- 独立标记：只给自己id的flag，回合结束自动清除
function s.regflag(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(0,id)==0 then
		Duel.RegisterFlagEffect(0,id,RESET_PHASE+PHASE_END,0,1)
	end
end

-- ==================== ① 效果 ====================
function s.tdfilter(c)
	return c:IsSetCard(0x52a4) and c:IsAbleToDeck()
end

function s.opt1tg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local has_card=Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
		local has_deck=Duel.IsExistingMatchingCard(function(c)
			return c:IsSetCard(0x52a4) and c:IsAbleToGrave()
		end,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil)
		return has_card and has_deck
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_ONFIELD+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.opt1op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()==0 then return end
	local tc=g:GetFirst()
	local tc_code=tc:GetOriginalCode()
	
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	Duel.BreakEffect()

	local mg=Duel.GetMatchingGroup(function(c)
		return c:IsSetCard(0x52a4) and c:IsAbleToGrave() and c:GetOriginalCode()~=tc_code
	end,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil)
	
	if mg:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local dg=mg:Select(tp,1,1,nil)
		if dg:GetCount()>0 then
			Duel.SendtoGrave(dg,REASON_EFFECT)
			Duel.BreakEffect()
		end
	end
	
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end

-- ==================== ② 效果 ====================
function s.opt2con(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and Duel.GetFlagEffect(0,id)>0
end

function s.opt2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsAbleToDeck()
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,0,0)
end

function s.opt2op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end

	Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	Duel.BreakEffect()

	local g=Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_DECK,0,nil,id)
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=g:Select(tp,1,1,nil)
		if sg:GetCount()>0 then
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg)
			Duel.ShuffleDeck(tp)
		end
	end
	Duel.BreakEffect()

	if Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.Draw(tp,1,REASON_EFFECT)
	end

	-- 限制自己不能发动光暗怪兽效果
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.actlimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

function s.actlimit(e,re,tp)
	local rc=re:GetHandler()
	return rc:IsType(TYPE_MONSTER) and (rc:IsAttribute(ATTRIBUTE_LIGHT) or rc:IsAttribute(ATTRIBUTE_DARK))
end
