--缚魂灵官-终葵
local s,id=GetID()

function s.initial_effect(c)
	c:EnableReviveLimit()
	
	-- 1. 正规同调召唤：调整 + 1只以上「缚魂灵」
	aux.AddSynchroProcedure(c, nil, aux.FilterBoolFunction(Card.IsSetCard,0xD55), 1, 99)

	-- 2. 接触特召（代替同调）：自己场上1只原本持有者是对方的怪兽 + 1只「缚魂灵」解放
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id, 3)) -- 对应 str4
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetTargetRange(POS_FACEUP_ATTACK,0)
	e0:SetCountLimit(0) -- 解除次数限制
	e0:SetCondition(s.spcon)
	e0:SetTarget(s.sptg)
	e0:SetOperation(s.spop)
	c:RegisterEffect(e0)

	-- ①：对方把卡的效果发动时才能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.excon)
	e1:SetTarget(s.extg)
	e1:SetOperation(s.exop)
	c:RegisterEffect(e1)

	-- ②：自己的主要阶段，把自己手卡·卡组·场上·额外卡组原本持有者是对方的卡除外才能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+100)
	e2:SetCondition(s.spcon2)
	e2:SetCost(s.spcost2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end

-- ==================== 接触特召（解放版） ====================

-- 判断：能不能被解放的“牛来的怪”
function s.stealfilter(c)
	return c:GetOwner()~=c:GetControler() and c:IsReleasableByEffect()
end

-- 判断：能不能被解放的“缚魂灵”
function s.soulfilter(c)
	return c:IsSetCard(0xD55) and c:IsType(TYPE_MONSTER) and c:IsReleasableByEffect()
end

function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查场上是否同时存在符合条件的两类怪兽
	return Duel.IsExistingMatchingCard(s.stealfilter, tp, LOCATION_MZONE, 0, 1, nil)
		and Duel.IsExistingMatchingCard(s.soulfilter, tp, LOCATION_MZONE, 0, 1, nil)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	if chk==0 then return true end
	
	local sg = Group.CreateGroup()
	
	-- 1. 选“牛来的怪”
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_RELEASE)
	local g_steal = Duel.SelectMatchingCard(tp, s.stealfilter, tp, LOCATION_MZONE, 0, 1, 1, nil)
	if g_steal:GetCount() == 0 then return false end
	sg:Merge(g_steal)
	
	-- 2. 选“缚魂灵”
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_RELEASE)
	local g_soul = Duel.SelectMatchingCard(tp, s.soulfilter, tp, LOCATION_MZONE, 0, 1, 1, nil)
	if g_soul:GetCount() == 0 then return false end
	sg:Merge(g_soul)
	
	sg:KeepAlive()
	e:SetLabelObject(sg)
	return true
end

function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local sg = e:GetLabelObject()
	if sg then
		-- 直接解放
		Duel.Release(sg, REASON_MATERIAL+REASON_SPSUMMON)
		sg:DeleteGroup()
	end
end

-- ==================== ① 效果 ====================

function s.excon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and Duel.IsChainDisablable(ev)
end

function s.extg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetFieldGroupCount(tp,0,LOCATION_EXTRA)>0
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED)
end

function s.exop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetFieldGroup(1-tp,LOCATION_EXTRA,0)
	if g:GetCount()>0 then
		Duel.ConfirmCards(tp, g)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local sg=g:Select(tp,1,1,nil)
		if sg:GetCount()>0 then
			Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
		end
	end
	local g2=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,nil)
	if g2:GetCount()>0 then
		if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
			local sg2=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,1,1,nil)
			if sg2:GetCount()>0 then
				local tc=sg2:GetFirst()
				Duel.SendtoDeck(tc,tp,SEQ_DECKSHUFFLE,REASON_EFFECT)
			end
		end
	end
end

-- ==================== ② 效果 ====================

function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end

function s.costfilter(c)
	return c:IsAbleToRemoveAsCost() and c:GetOwner()~=c:GetControler()
end

function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE+LOCATION_EXTRA,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE+LOCATION_EXTRA,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end

function s.thfilter(c)
	return (c:IsSetCard(0xD55) or c:GetOwner()~=c:GetControler()) and c:IsAbleToHand()
end

function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end

function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	local b1 = false
	if g:GetCount()>0 then
		if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,g)
			b1 = true
		end
	end

	if b1 and c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) 
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		if Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.BreakEffect()
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		end
	end

	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

function s.splimit(e,c,sump,sumtype,sumpos,targetp)
	if sumtype & SUMMON_TYPE_SYNCHRO == SUMMON_TYPE_SYNCHRO then
		return not (c:IsSetCard(0xD55) or c:GetOwner()~=c:GetControler())
	end
	return false
end
