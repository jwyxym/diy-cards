--红玉圣殿
local s,id=GetID()
function s.initial_effect(c)
	-- 注册有「阿莱克丝塔萨」的卡名记述
	aux.AddCodeList(c,44990600)

	-- 卡的发动（永续魔法贴场）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EFFECT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- 这些效果发动的回合，自己不是龙族怪兽不能从额外卡组特殊召唤
	local elim=Effect.CreateEffect(c)
	elim:SetType(EFFECT_TYPE_FIELD)
	elim:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	elim:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	elim:SetTargetRange(1,0)
	elim:SetCondition(s.splimcon)
	elim:SetTarget(s.splimit)
	c:RegisterEffect(elim)

	-- ① 主要阶段：卡组记述卡加入手卡或送去墓地，那之后回复1000
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE+CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,id+500)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ② 自己场上有「阿莱克丝塔萨」存在的场合，对方若不支付500基本分则不能把卡的效果发动
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_ACTIVATE_COST)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,1)
	e2:SetCondition(s.actcon)
	e2:SetCost(s.actcost)
	e2:SetOperation(s.actop)
	c:RegisterEffect(e2)

	-- ③ 这张卡被送去墓地的场合：这张卡在自己场上盖放
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+501)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
end

-- 卡名记述判定（与 44990600~610 同口径）
function s.listed(c)
	if aux.IsCodeListed then return aux.IsCodeListed(c,44990600) end
	if c.ListsCode then return c:ListsCode(44990600) end
	return c:IsCode(44990600)
end

-- 自肃
function s.splimcon(e)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),id+600)>0
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	if c:IsRace(RACE_DRAGON) then return false end
	if c:IsLocation(LOCATION_EXTRA) then return true end
	return sumtype==SUMMON_TYPE_FUSION or sumtype==SUMMON_TYPE_SYNCHRO
		or sumtype==SUMMON_TYPE_XYZ or sumtype==SUMMON_TYPE_LINK
end

-- ①
function s.th_hand(c)
	return s.listed(c) and c:IsAbleToHand()
end
function s.th_grave(c)
	return s.listed(c) and c:IsAbleToGrave()
end
function s.th_any(c)
	return s.th_hand(c) or s.th_grave(c)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.th_any,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1000)
	Duel.RegisterFlagEffect(tp,id+600,RESET_PHASE+PHASE_END,0,1)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local b1=Duel.IsExistingMatchingCard(s.th_hand,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.th_grave,tp,LOCATION_DECK,0,1,nil)
	if b1 or b2 then
		local op
		if b1 and b2 then op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
		elseif b1 then op=0
		else op=1 end
		local f=(op==0) and s.th_hand or s.th_grave
		Duel.Hint(HINT_SELECTMSG,tp,(op==0) and HINTMSG_ATOHAND or HINTMSG_TOGRAVE)
		local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			if op==0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			else
				Duel.SendtoGrave(g,REASON_EFFECT)
			end
		end
	end
	-- 那之后，自己回复1000基本分
	Duel.Recover(tp,1000,REASON_EFFECT)
end

-- ②
function s.alexfilter(c)
	return c:IsFaceup() and c:IsCode(44990600)
end
function s.actcon(e)
	return Duel.IsExistingMatchingCard(s.alexfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- EFFECT_ACTIVATE_COST 的 SetCost 签名：(e,te,tp)，tp 为被要求支付的玩家
function s.actcost(e,te,tp)
	return Duel.CheckLPCost(1-e:GetHandlerPlayer(),500)
end
-- 追加的支付动作由 SetOperation 定义
function s.actop(e,tp,eg,ep,ev,re,r,rp)
	Duel.PayLPCost(1-e:GetHandlerPlayer(),500)
end

-- ③
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and c:IsSSetable()
	end
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
	Duel.RegisterFlagEffect(tp,id+600,RESET_PHASE+PHASE_END,0,1)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE)
		and c:IsSSetable() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		Duel.SSet(tp,c)
	end
end
