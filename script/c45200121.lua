-- 展现合理的宇宙
local s,id=GetID()

local CODE_IGNIZ = 45201055 -- 「格斗天王 伊格尼兹」
local SET_KOF    = 0xd53    -- 「格斗天王」

-- 箭头顺序：↓·↓·↓
local MOVE = {LINK_MARKER_BOTTOM, LINK_MARKER_BOTTOM, LINK_MARKER_BOTTOM}

function s.initial_effect(c)
	-- 这张卡在规则上也当作「格斗天王」卡使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetRange(LOCATION_ONFIELD+LOCATION_GRAVE)
	e0:SetValue(SET_KOF)
	c:RegisterEffect(e0)

	-- ①：自己场上有「格斗天王 伊格尼兹」的场合才能发动。
	--     展示额外卡组的连接1怪兽（箭头顺序↓·↓·↓）以及手卡·卡组风·水·暗中2种属性的怪兽，
	--     成功则对方场上里侧表示的卡全部除外，失败则自己受到100点伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.con)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end

function s.ignizfilter(c)
	return c:IsFaceup() and c:IsCode(CODE_IGNIZ)
end

function s.con(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.ignizfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.link1filter(c)
	return c:IsType(TYPE_LINK) and c:GetLink()==1
end

-- 风/水/暗 之一，且不是 ex 属性
function s.attfilter(c,ex)
	local at=c:GetAttribute()
	if at~=ATTRIBUTE_WIND and at~=ATTRIBUTE_WATER and at~=ATTRIBUTE_DARK then return false end
	return ex==nil or at~=ex
end

function s.attbit(c)
	local at=c:GetAttribute()
	if at==ATTRIBUTE_WIND then return 1 end
	if at==ATTRIBUTE_WATER then return 2 end
	if at==ATTRIBUTE_DARK then return 4 end
	return 0
end

-- 手卡·卡组是否有风/水/暗中2种属性的怪兽
function s.has2attr(tp)
	local g=Duel.GetMatchingGroup(s.attfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil,nil)
	local bits=0
	for tc in aux.Next(g) do
		bits=bits|s.attbit(tc)
	end
	local cnt=0
	if bits&1~=0 then cnt=cnt+1 end
	if bits&2~=0 then cnt=cnt+1 end
	if bits&4~=0 then cnt=cnt+1 end
	return cnt>=2
end

function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.link1filter,tp,LOCATION_EXTRA,0,1,nil)
			and s.has2attr(tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
end

function s.op(e,tp,eg,ep,ev,re,r,rp)
	-- 展示额外卡组的连接1怪兽，按箭头顺序检查
	local match=true
	for i=1,#MOVE do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local g=Duel.SelectMatchingCard(tp,s.link1filter,tp,LOCATION_EXTRA,0,1,1,nil)
		if g:GetCount()==0 then
			match=false
			break
		end
		local tc=g:GetFirst()
		Duel.ConfirmCards(1-tp,tc)
		if tc:GetLinkMarker()~=MOVE[i] then
			match=false
			break
		end
	end
	if not match then
		Duel.Damage(tp,100,REASON_EFFECT)
		return
	end
	-- 展示手卡·卡组 风/水/暗 中2种属性的怪兽
	local ex=nil
	for i=1,2 do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local g=Duel.SelectMatchingCard(tp,s.attfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,ex)
		if g:GetCount()==0 then
			Duel.Damage(tp,100,REASON_EFFECT)
			return
		end
		local tc=g:GetFirst()
		if tc:IsLocation(LOCATION_DECK) then
			Duel.ConfirmCards(tp,tc)
			Duel.ConfirmCards(1-tp,tc)
			Duel.ShuffleDeck(tp)
		else
			Duel.ConfirmCards(1-tp,tc)
		end
		ex=tc:GetAttribute()
	end
	-- 对方场上里侧表示的卡全部除外（盖放的魔陷 + 里侧守备表示的怪兽，两者都在 ONFIELD 里）
	local rg=Duel.GetMatchingGroup(Card.IsFacedown,tp,0,LOCATION_ONFIELD,nil)
	if rg:GetCount()>0 then
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
	end
end

return s
