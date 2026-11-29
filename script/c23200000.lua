--诺亚<神>鸢栽
local s,id,o=GetID()
function s.initial_effect(c)
	--连接召唤：3只以上「诺亚」怪兽
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,s.matfilter,3,99)
	
	--① 特殊召唤时：对方场上·墓地·手卡各1张卡里侧除外（共3张）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	
	--② 2速：里侧除外的「诺亚」怪兽加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	
	--③ 2速：解放10张卡名不同的「诺亚〈神〉」→决斗胜利
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_RELEASE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetTarget(s.wintg)
	e3:SetOperation(s.winop)
	c:RegisterEffect(e3)
end

-- 连接素材判定
function s.matfilter(c)
	return (c:IsSetCard(0x232) or c:IsSetCard(0x1232)) and c:IsType(TYPE_MONSTER)
end

-- ① 除外判定与处理
function s.rmfilter(c)
	return c:IsAbleToRemove()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查对方场上、墓地、手牌是否各有至少1张可除外的卡
		return Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_ONFIELD,1,nil)
			and Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_GRAVE,1,nil)
			and Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_HAND,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,3,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_HAND)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g=Group.CreateGroup()
	
	-- 场上选1张
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g1=Duel.SelectMatchingCard(tp,s.rmfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	g:Merge(g1)
	
	-- 墓地选1张
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g2=Duel.SelectMatchingCard(tp,s.rmfilter,tp,0,LOCATION_GRAVE,1,1,nil)
	g:Merge(g2)
	
	-- 手卡选1张（看手卡选）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g3=Duel.SelectMatchingCard(tp,s.rmfilter,tp,0,LOCATION_HAND,1,1,nil)
	g:Merge(g3)
	
	if g:GetCount()>0 then
		Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
	end
end

-- ② 回收里侧除外的诺亚怪兽
function s.thfilter(c)
	return (c:IsSetCard(0x232) or c:IsSetCard(0x1232)) and c:IsType(TYPE_MONSTER)
		and c:IsFacedown() and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ③ 10张不同名解放获得胜利
function s.winfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1232) and c:IsType(TYPE_MONSTER)
		and c:IsReleasable()
end
function s.wintg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local g=Duel.GetMatchingGroup(s.winfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		return g:GetClassCount(Card.GetCode)>=10
	end
	Duel.SetOperationInfo(0,CATEGORY_RELEASE,nil,10,0,0)
end
function s.winop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,s.winfilter,tp,LOCATION_MZONE,LOCATION_MZONE,10,10,nil)
	if g:GetCount()<10 then return end
	if g:GetClassCount(Card.GetCode)~=10 then return end
	if Duel.Release(g,REASON_EFFECT)~=0 then
		Duel.Win(tp,0x10)
	end
end