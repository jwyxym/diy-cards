-- 冰雪型 召唤冰霜
local s,id=GetID()
local SET_ICE_SNOW = 0xb96 -- 「冰雪型」

function s.initial_effect(c)
	-- ①-1：以对方场上最多2张表侧表示的卡为对象，无效化并可特招持有等级的「冰雪型」怪兽（1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)

	-- ①-2：检索1只「冰雪型」怪兽，之后可把己方场上1张魔陷作为「冰雪型」怪兽的超量素材（1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1,id+1,EFFECT_COUNT_CODE_OATH)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)

	-- ②：持有这张卡作为超量素材的超量怪兽得到的效果（适用①-1）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,4))
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_XMATERIAL+EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e3:SetCondition(s.xcon)
	e3:SetCost(s.xcost)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)

	-- ②：持有这张卡作为超量素材的超量怪兽得到的效果（适用①-2）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,5))
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_XMATERIAL+EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e4:SetCondition(s.xcon)
	e4:SetCost(s.xcost)
	e4:SetTarget(s.thtg)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
end

-- 效果①-1：对象无效化与特招
function s.negfilter(c)
	return c:IsFaceup() and not c:IsDisabled()
		and (c:IsType(TYPE_SPELL+TYPE_TRAP) or c:IsType(TYPE_EFFECT) or (c:GetOriginalType()&TYPE_EFFECT)~=0)
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsLevelAbove(1)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and s.negfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.negfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
	local g=Duel.SelectTarget(tp,s.negfilter,tp,0,LOCATION_ONFIELD,1,2,nil)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,#g,0,0)
	if g:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,tp,LOCATION_HAND+LOCATION_GRAVE)
	end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	local dg=Group.CreateGroup()
	local tc=g:GetFirst()
	while tc do
		if tc:IsFaceup() and not tc:IsDisabled() and not tc:IsImmuneToEffect(e) then
			local ismon=tc:IsLocation(LOCATION_MZONE)
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			tc:RegisterEffect(e2)
			if tc:IsType(TYPE_TRAPMONSTER) then
				local e3=e1:Clone()
				e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				tc:RegisterEffect(e3)
			end
			if ismon then
				dg:AddCard(tc)
			end
		end
		tc=g:GetNext()
	end
	Duel.AdjustInstantly()
	local ct=dg:FilterCount(Card.IsDisabled,nil)
	if ct>0 then
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft>0 then
			local maxct=math.min(ct,ft)
			if Duel.IsPlayerAffectedByEffect(tp,59822133) then maxct=1 end
			if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
				and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				Duel.BreakEffect()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,maxct,nil,e,tp)
				if #sg>0 then
					Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
				end
			end
		end
	end
end

-- 效果①-2：检索与垫入魔陷素材
function s.thfilter(c)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.stfilter(c,e)
	return c:IsLocation(LOCATION_ONFIELD) and not c:IsLocation(LOCATION_MZONE)
		and not c:IsType(TYPE_TOKEN)
		and (not c:IsStatus(STATUS_LEAVE_CONFIRMED) or (c==e:GetHandler() and e:IsHasType(EFFECT_TYPE_ACTIVATE)))
		and not c:IsImmuneToEffect(e)
end
function s.ovmfilter(c,e)
	return c:IsFaceup() and c:IsSetCard(SET_ICE_SNOW) and not c:IsImmuneToEffect(e)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
		if Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_ONFIELD,0,1,nil,e)
			and Duel.IsExistingMatchingCard(s.ovmfilter,tp,LOCATION_MZONE,0,1,nil,e)
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
			local stg=Duel.SelectMatchingCard(tp,s.stfilter,tp,LOCATION_ONFIELD,0,1,1,nil,e)
			local tc=stg:GetFirst()
			if tc then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
				local mcg=Duel.SelectMatchingCard(tp,s.ovmfilter,tp,LOCATION_MZONE,0,1,1,nil,e)
				local mc=mcg:GetFirst()
				if mc then
					Duel.HintSelection(stg)
					Duel.HintSelection(mcg)
					if tc==e:GetHandler() and tc:IsStatus(STATUS_LEAVE_CONFIRMED) then
						tc:CancelToGrave()
					end
					Duel.Overlay(mc,stg)
				end
			end
		end
	end
end

-- 效果②：取除超量素材中的「冰雪型 召唤冰霜」
function s.xcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsType(TYPE_XYZ)
end
function s.cfilter(c)
	return c:IsCode(id)
end
function s.xcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:GetOverlayGroup():IsExists(s.cfilter,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)
	local g=c:GetOverlayGroup():FilterSelect(tp,s.cfilter,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
	Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,REASON_COST,tp,tp,0)
	Duel.RaiseEvent(c,EVENT_DETACH_MATERIAL,e,REASON_COST,tp,tp,0)
end