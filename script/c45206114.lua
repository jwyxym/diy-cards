--古朝挽歌·李太白
local s,id=GetID()
function s.initial_effect(c)
	-- 同调素材：幻想魔族调整 + 调整以外怪兽1只以上 或 幻想魔族同调怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_ILLUSION),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	
	-- ① 主要阶段：起动效果（二选一拿卡+特召）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) 
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	
	-- ② 双方回合自由时点：二速炸卡/无效
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) 
	-- 规避灰流丽
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+100)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end

-- ================= ① 效果 =================

function s.thfilter1(c)
	return c:IsRace(RACE_ILLUSION) and c:IsAbleToHand()
end
function s.addfilter(c,e,tp)
	return c:IsFaceup() and c:IsRace(RACE_ILLUSION) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
function s.spfilter1(c,e,tp)
	return c:IsRace(RACE_ILLUSION) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter1,tp,LOCATION_GRAVE,0,1,nil)
			or Duel.IsExistingMatchingCard(s.addfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_EXTRA)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local b1=Duel.IsExistingMatchingCard(s.thfilter1,tp,LOCATION_GRAVE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.addfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	
	if b1 or b2 then
		local opt = 0
		if b1 and b2 then
			opt = Duel.SelectOption(tp, aux.Stringid(id,2), aux.Stringid(id,3)) + 1
		elseif b1 then opt = 1
		else opt = 2 end

		if opt == 1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,s.thfilter1,tp,LOCATION_GRAVE,0,1,1,nil)
			if #g>0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			end
		elseif opt == 2 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,s.addfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
			if #g>0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end

	local g3=Duel.GetMatchingGroup(s.spfilter1,tp,LOCATION_HAND,0,nil,e,tp)
	if #g3>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		if Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local sg3=g3:Select(tp,1,1,nil)
			if #sg3>0 then
				Duel.SpecialSummon(sg3,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end

-- ================= ② 效果 =================

function s.revivefilter(c)
	return c:IsRace(RACE_ILLUSION) and c:IsAbleToHand()
end

function s.destfilter(c)
	return c:IsDestructable()
end

-- ★ 核心修复：绝对不让白板和已被无效的卡出现在无效分支里
function s.disablefilter(c)
	if c:IsFacedown() then return false end
	
	-- 1. 怪物判定
	if c:IsType(TYPE_MONSTER) then
		-- 必须有原本效果（防止二重怪兽变白板、或者本身是通常怪兽）
		local has_effect = c:IsType(TYPE_EFFECT) or (c:IsType(TYPE_NORMAL) and c:GetOriginalType()&TYPE_EFFECT~=0)
		if not has_effect then return false end
		
		-- 已经无效的不能再选
		if c:IsDisabled() then return false end
		-- 防止底层状态没刷新，强制查一下被无效状态
		if c:IsHasEffect(EFFECT_DISABLE) or c:IsHasEffect(EFFECT_DISABLE_EFFECT) then return false end
		
		return true
	end
	
	-- 2. 魔法陷阱判定
	if c:IsType(TYPE_SPELL+TYPE_TRAP) then
		return c:IsFaceup() and not c:IsDisabled() 
			and not c:IsHasEffect(EFFECT_DISABLE_EFFECT)
	end
	
	return false
end

function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local b1 = Duel.IsExistingMatchingCard(s.destfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		local b2 = Duel.IsExistingMatchingCard(s.disablefilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		return b1 or b2
	end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,tp,LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_ONFIELD)
end

function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local b1 = Duel.IsExistingMatchingCard(s.destfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	local b2 = Duel.IsExistingMatchingCard(s.disablefilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	
	local opt = 0
	if b1 and b2 then
		opt = Duel.SelectOption(tp, aux.Stringid(id,5), aux.Stringid(id,6))
	elseif b1 then
		opt = 0
	else
		opt = 1
	end

	Duel.BreakEffect()

	if opt == 0 then
		-- 破坏分支
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectMatchingCard(tp,s.destfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if #g==0 then return end
		local tc=g:GetFirst()
		Duel.Destroy(tc, REASON_EFFECT)
		if tc:GetControler()==tp then s.recycle(e,tp) end
	else
		-- 无效化分支
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local g=Duel.SelectMatchingCard(tp,s.disablefilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if #g==0 then return end
		local tc=g:GetFirst()
		
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD) 
		tc:RegisterEffect(e1)
		
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		
		-- ★ 核心修复：强制底层立刻刷新状态
		Duel.AdjustInstantly(tc)
		
		if tc:GetControler()==tp then s.recycle(e,tp) end
	end
end

function s.recycle(e,tp)
	local rg=Duel.GetMatchingGroup(s.revivefilter, tp, LOCATION_GRAVE+LOCATION_REMOVED, 0, nil)
	if #rg>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=rg:Select(tp,1,1,nil)
		if #sg>0 then
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg)
		end
	end
end

return s