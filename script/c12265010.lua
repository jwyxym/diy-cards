-- c12265010.lua
-- 赋辞·超量怪兽
local s,id,o=GetID()
function s.initial_effect(c)
	-- 规则上当作「赋辞」卡使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x52a4)
	c:RegisterEffect(e0)

	-- 【完全照搬12265009 FA模板结构，保证召唤判定正常】
	aux.AddXyzProcedure(c,s.matfilter,7,2,s.ovfilter,aux.Stringid(id,0),2,s.xyzop)
	c:EnableReviveLimit()

	-- 独立监听回卡组/额外（本卡自己的标记）
	local e_flag=Effect.CreateEffect(c)
	e_flag:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_flag:SetCode(EVENT_TO_DECK)
	e_flag:SetOperation(s.regflag)
	Duel.RegisterEffect(e_flag,0)
	local e_flagb=e_flag:Clone()
	e_flagb:SetCode(EVENT_TO_EXTRA)
	Duel.RegisterEffect(e_flagb,0)

	-- ① 特殊召唤成功时：双方卡组顶各堆3张，之后可以回收墓地/除外的最多2张
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DECKDES+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,122650101)
	e1:SetTarget(s.opt1tg)
	e1:SetOperation(s.opt1op)
	c:RegisterEffect(e1)

	-- ② 墓地存在时，本回合有卡回到卡组/额外，任意效果发动时发动
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,122650102)
	e2:SetCondition(s.opt2con)
	e2:SetTarget(s.opt2tg)
	e2:SetOperation(s.opt2op)
	c:RegisterEffect(e2)
end

--===== 和12265009一模一样的素材校验函数 =====
function s.matfilter(c,e,tp,xyzc)
	return c:IsLevel(7) and c:IsCanBeXyzMaterial(xyzc)
end
function s.checkmat(c,sg,e,tp,xyzc)
	local tc=sg:GetFirst()
	return tc:GetRace()~=c:GetRace()
end

--===== 替代叠放素材：卡密12265005 =====
function s.ovfilter(c)
	return c:IsFaceup() and c:IsCode(12265005)
end

-- xyzop：叠放召唤一回合只能一次（和参考卡写法一致）
function s.xyzop(e,tp,chk)
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end

-- 独立标记函数
function s.regflag(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(0,id)==0 then
		Duel.RegisterFlagEffect(0,id,RESET_PHASE+PHASE_END,0,1)
	end
end

-- ==================== ① ====================
function s.opt1tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 or Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>0
	end
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,PLAYER_ALL,0)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,PLAYER_ALL,LOCATION_GRAVE+LOCATION_REMOVED)
end

function s.opt1op(e,tp,eg,ep,ev,re,r,rp)
	local ct1=math.min(3, Duel.GetFieldGroupCount(tp,LOCATION_DECK,0))
	local ct2=math.min(3, Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0))
	
	if ct1>0 or ct2>0 then
		Duel.DiscardDeck(tp,ct1,REASON_EFFECT)
		Duel.DiscardDeck(1-tp,ct2,REASON_EFFECT)
	end
	Duel.BreakEffect()

	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,nil)
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local sg=g:Select(tp,1,2,nil)
		if sg:GetCount()>0 then
			local sg_self=sg:Filter(Card.IsControler,nil,tp)
			local sg_opp=sg:Filter(Card.IsControler,nil,1-tp)
			if sg_self:GetCount()>0 then
				Duel.SendtoDeck(sg_self,tp,SEQ_DECKTOP,REASON_EFFECT)
			end
			if sg_opp:GetCount()>0 then
				Duel.SendtoDeck(sg_opp,1-tp,SEQ_DECKTOP,REASON_EFFECT)
			end
		end
	end
end

-- ==================== ② ====================
function s.opt2con(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and Duel.GetFlagEffect(0,id)>0
end

function s.opt2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,0,LOCATION_ONFIELD)
end

function s.opt2op(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		Duel.SendtoDeck(tc,tc:GetControler(),SEQ_DECKTOP,REASON_EFFECT)
	end
end
