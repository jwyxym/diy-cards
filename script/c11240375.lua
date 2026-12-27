-- 冰雪型 冰霜瓦尔格兽
local s,id=GetID()
local SET_ICE_SNOW = 0xb96 -- 「冰雪型」

function s.initial_effect(c)
	-- 超量召唤手续：水属性6星怪兽×2
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER),6,2)

	-- ①：特殊召唤的场合，从卡组把1张「冰雪型」魔陷加入手卡或在这张卡下面重叠作为超量素材（卡名1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ②：取除1个超量素材，对方场上最多2张魔陷在这张卡下面重叠作为超量素材（通常为启动效果，卡名1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.igcon)
	e2:SetCost(s.ovcost)
	e2:SetTarget(s.ovtg)
	e2:SetOperation(s.ovop)
	c:RegisterEffect(e2)

	-- ②：对方场上有从额外卡组特殊召唤的怪兽存在的场合，变为诱发即时效果（对方回合也能发动）
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e3:SetCondition(s.qkcon)
	c:RegisterEffect(e3)
end

-- 效果①：检索或叠放「冰雪型」魔法·陷阱卡
function s.thfilter(c,ov)
	return c:IsSetCard(SET_ICE_SNOW) and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and (c:IsAbleToHand() or ov)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ov=c:IsFaceup() and c:IsType(TYPE_XYZ)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,ov) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ov=c:IsRelateToEffect(e) and c:IsFaceup() and c:IsType(TYPE_XYZ) and not c:IsImmuneToEffect(e)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,ov)
	local tc=g:GetFirst()
	if tc then
		local b1=tc:IsAbleToHand()
		local b2=ov and not tc:IsImmuneToEffect(e)
		if b1 and (not b2 or Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))==0) then
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,tc)
		elseif b2 then
			Duel.Overlay(c,Group.FromCards(tc))
		end
	end
end

-- 效果②：条件判定
function s.quickcheck(tp)
	return Duel.IsExistingMatchingCard(Card.IsSummonLocation,tp,0,LOCATION_MZONE,1,nil,LOCATION_EXTRA)
end
function s.igcon(e,tp,eg,ep,ev,re,r,rp)
	return not s.quickcheck(tp)
end
function s.qkcon(e,tp,eg,ep,ev,re,r,rp)
	return s.quickcheck(tp)
end

-- 效果②：Cost、Target、Operation
function s.ovcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.ovfilter(c,e)
	return (c:IsLocation(LOCATION_SZONE) or c:IsType(TYPE_SPELL+TYPE_TRAP))
		and not c:IsType(TYPE_TOKEN) and not c:IsStatus(STATUS_LEAVE_CONFIRMED)
		and not c:IsImmuneToEffect(e)
end
function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsType(TYPE_XYZ)
		and Duel.IsExistingMatchingCard(s.ovfilter,tp,0,LOCATION_ONFIELD,1,nil,e) end
end
function s.ovop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() or not c:IsType(TYPE_XYZ) or c:IsImmuneToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local g=Duel.SelectMatchingCard(tp,s.ovfilter,tp,0,LOCATION_ONFIELD,1,2,nil,e)
	if #g>0 then
		Duel.HintSelection(g)
		Duel.Overlay(c,g)
	end
end