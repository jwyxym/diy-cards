-- 格斗天王 八岐大蛇
local s,id=GetID()

-- 箭头顺序
local BOTTOM      = LINK_MARKER_BOTTOM       -- ↓
local BOTTOM_RIGHT= LINK_MARKER_BOTTOM_RIGHT -- ↘
local BOTTOM_LEFT = LINK_MARKER_BOTTOM_LEFT  -- ↙
local RIGHT       = LINK_MARKER_RIGHT        -- →
local LEFT        = LINK_MARKER_LEFT         -- ←

local MOVE1 = {BOTTOM, BOTTOM_RIGHT, RIGHT}                        -- ↓·↘·→
local MOVE2 = {RIGHT, BOTTOM_RIGHT, BOTTOM, BOTTOM_LEFT, LEFT}     -- →·↘·↓·↙·←

function s.initial_effect(c)
	-- ①：自己·对方的主要阶段，以「格斗天王 八岐大蛇」以外的自己场上1只怪兽为对象才能发动。
	--     那只怪兽回到手卡，这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ②：自己·对方回合才能发动。以下效果选1个适用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+100)
	e2:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

-- ==================== ① ====================

function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsMainPhase()
end

function s.filter1(c,c2)
	return c:IsFaceup() and not c:IsCode(c2:GetCode())
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter1(chkc,c) end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingTarget(s.filter1,tp,LOCATION_MZONE,0,1,c,c)
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local g=Duel.SelectTarget(tp,s.filter1,tp,LOCATION_MZONE,0,1,1,c,c)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 then
		if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end

-- ==================== ② ====================

function s.link1filter(c)
	return c:IsType(TYPE_LINK) and c:GetLink()==1
end

function s.darkfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK)
end

function s.lightfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if not Duel.IsExistingMatchingCard(s.link1filter,tp,LOCATION_EXTRA,0,1,nil) then return false end
		return Duel.IsExistingMatchingCard(s.darkfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
			or Duel.IsExistingMatchingCard(s.lightfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

-- 按箭头顺序展示额外卡组的连接1怪兽，全部对上返回 true
function s.checkseq(tp,seq)
	local match=true
	for i=1,#seq do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local g=Duel.SelectMatchingCard(tp,s.link1filter,tp,LOCATION_EXTRA,0,1,1,nil)
		if g:GetCount()==0 then
			match=false
			break
		end
		local tc=g:GetFirst()
		Duel.ConfirmCards(1-tp,tc)
		if tc:GetLinkMarker()~=seq[i] then
			match=false
			break
		end
	end
	return match
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local b1=Duel.IsExistingMatchingCard(s.darkfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.lightfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
	if not b1 and not b2 then return end
	local sel
	if b1 and b2 then
		sel=aux.SelectFromOptions(tp,{b1,aux.Stringid(id,2)},{b2,aux.Stringid(id,3)})
	else
		sel=b1 and 1 or 2
	end
	local seq,afilter
	if sel==1 then
		seq=MOVE1
		afilter=s.darkfilter
	else
		seq=MOVE2
		afilter=s.lightfilter
	end
	-- 展示连接1怪兽，检查箭头顺序
	if not s.checkseq(tp,seq) then
		Duel.Damage(tp,100,REASON_EFFECT)
		return
	end
	-- 展示属性怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local ag=Duel.SelectMatchingCard(tp,afilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
	if ag:GetCount()==0 then
		Duel.Damage(tp,100,REASON_EFFECT)
		return
	end
	local ac=ag:GetFirst()
	if ac:IsLocation(LOCATION_DECK) then
		Duel.ConfirmCards(tp,ac)
		Duel.ConfirmCards(1-tp,ac)
		Duel.ShuffleDeck(tp)
	else
		Duel.ConfirmCards(1-tp,ac)
		local ep=Effect.CreateEffect(c)
		ep:SetType(EFFECT_TYPE_SINGLE)
		ep:SetCode(EFFECT_PUBLIC)
		ep:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		ac:RegisterEffect(ep)
	end
	if sel==1 then
		-- 这张卡相同纵列的对方的卡破坏，给与破坏数量×500伤害
		local col=c:GetColumnGroup():Filter(Card.IsControler,nil,1-tp)
		if col:GetCount()>0 then
			local n=Duel.Destroy(col,REASON_EFFECT)
			if n>0 then
				Duel.Damage(1-tp,n*500,REASON_EFFECT)
			end
		end
	else
		-- 选对方场上1张卡破坏，给与500点伤害
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
		if dg:GetCount()>0 and Duel.Destroy(dg,REASON_EFFECT)>0 then
			Duel.Damage(1-tp,500,REASON_EFFECT)
		end
	end
end

return s
