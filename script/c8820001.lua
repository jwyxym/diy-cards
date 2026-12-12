-- 帝王的忠仆 (ID: 88600009)
local s,id,o=GetID()
local SET_MONARCH = 0xbe

function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张
	-- ①：丢弃1张手卡才能发动。从卡组把1只攻击力800而守备力1000的怪兽加入手卡。
	-- 那之后可以从卡组把1只与那只怪兽相同属性而攻击力2400以上而守备力1000的怪兽加入手卡。
	-- 这个效果的发动后，这场决斗中，自己不能把额外卡组的怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.activate1)
	c:RegisterEffect(e1)

	-- ②：把墓地的这张卡除外才能发动。自己抽2张。
	-- 那之后，手卡有「帝王」魔法·陷阱卡或攻击力2400以上而守备力1000的怪兽存在的场合，选那之内的1张丢弃。
	-- 不存在的场合，手卡全部回到卡组。这个效果在这张卡送去墓地的回合不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_HANDES+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(aux.exccon)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.activate2)
	c:RegisterEffect(e2)
end

-- ==================== 效果 ① 相关处理 ====================
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.DiscardHand(tp,nil,1,1,REASON_COST+REASON_DISCARD)
end

-- 800/1000 怪兽过滤
function s.thfilter1(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttack(800) and c:IsDefense(1000) and c:IsAbleToHand()
end

-- 相同属性且 2400+/1000 怪兽过滤
function s.thfilter2(c,attr)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(attr) and c:IsAttackAbove(2400) and c:IsDefense(1000) and c:IsAbleToHand()
end

function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter1,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.activate1(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g1=Duel.SelectMatchingCard(tp,s.thfilter1,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g1:GetFirst()
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,tc)
		local attr=tc:GetAttribute()
		local g2=Duel.GetMatchingGroup(s.thfilter2,tp,LOCATION_DECK,0,nil,attr)
		-- 那之后，可以选同属性且 2400+/1000 的怪兽加入手卡
		if #g2>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local sg2=g2:Select(tp,1,1,nil)
			Duel.SendtoHand(sg2,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg2)
		end
	end

	-- 决斗终身限制：不注册 Reset 属性，自本效果结算后生效至决斗结束
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e1:SetDescription(aux.Stringid(id,3))
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	Duel.RegisterEffect(e1,tp)
end

function s.splimit(e,c,sump,sumtype,sumpos,target_p)
	return c:IsLocation(LOCATION_EXTRA)
end

-- ==================== 效果 ② 相关处理 ====================
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(2)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end

-- 「帝王」魔陷 或 2400+/1000 怪兽过滤
function s.disfilter(c)
	local b1=c:IsSetCard(SET_MONARCH) and c:IsType(TYPE_SPELL+TYPE_TRAP)
	local b2=c:IsType(TYPE_MONSTER) and c:IsAttackAbove(2400) and c:IsDefense(1000)
	return (b1 or b2) and c:IsDiscardable(REASON_EFFECT)
end

function s.activate2(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	if Duel.Draw(p,d,REASON_EFFECT)==2 then
		Duel.ShuffleHand(tp)
		Duel.BreakEffect()
		local g=Duel.GetMatchingGroup(s.disfilter,tp,LOCATION_HAND,0,nil)
		if #g>0 then
			-- 手卡存在对应卡片，必须选 1 张丢弃
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
			local sg=g:Select(tp,1,1,nil)
			Duel.SendtoGrave(sg,REASON_EFFECT+REASON_DISCARD)
		else
			-- 不存在时，展示全部手卡给对方确认（参考《暗之诱惑》裁定），随后全部回到卡组
			local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
			Duel.ConfirmCards(1-tp,hg)
			Duel.SendtoDeck(hg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end