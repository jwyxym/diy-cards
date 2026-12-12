--散落
local s,id,o=GetID()
function s.initial_effect(c)
	--自己场上的表侧表示怪兽只有1只以下的场合，这张卡在盖放的回合也能发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_SZONE)
	e0:SetCondition(s.setcon)
	e0:SetCost(s.setcost)
	c:RegisterEffect(e0)
	--① 以对方的中央的主要怪兽区域的1只表侧表示怪兽为对象
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK+CATEGORY_TOEXTRA)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
end
--盖放的回合也能发动（码丽丝写法：条件只判盖放+在场）
function s.setcon(e)
	local c=e:GetHandler()
	return c:IsStatus(STATUS_SET_TURN) and c:IsLocation(LOCATION_ONFIELD)
end
--盖放回合的板面要求放在 cost 的 chk==0
function s.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetMatchingGroupCount(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)<=1 end
end
--对方不能对应这张卡的发动把怪兽的效果发动
function s.chlimit(re,rp,tp)
	if rp==tp then return true end
	if not re:IsActiveType(TYPE_MONSTER) then return true end
	return false
end
--对方中央的主要怪兽区域的表侧表示怪兽
function s.tgfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsControler(1-tp)
		and c:GetSequence()==2 and c:IsFaceup()
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
	--对方场上有表侧表示怪兽4只以上的场合，对方不能对应这张卡的发动把怪兽的效果发动
	if Duel.GetMatchingGroupCount(Card.IsFaceup,1-tp,LOCATION_MZONE,0,nil)>=4 then
		Duel.SetChainLimit(s.chlimit)
	end
end
function s.rmfilter(c,tc)
	return c~=tc and c:IsLocation(LOCATION_MZONE)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,tc)
	if g:GetCount()==0 then return end
	--额外卡组怪兽回到额外卡组，其余回到手卡；不能回到手卡的回到卡组
	local ex=Group.CreateGroup()
	local hd=Group.CreateGroup()
	local dk=Group.CreateGroup()
	local c=g:GetFirst()
	while c do
		local nc=g:GetNext()
		if c:IsType(TYPE_FUSION) or c:IsType(TYPE_SYNCHRO)
			or c:IsType(TYPE_XYZ) or c:IsType(TYPE_LINK) then
			ex:AddCard(c)
		elseif c:IsType(TYPE_TOKEN) or c:IsAbleToHand() then
			hd:AddCard(c)
		else
			dk:AddCard(c)
		end
		c=nc
	end
	if hd:GetCount()>0 then
		Duel.SendtoHand(hd,nil,REASON_EFFECT)
	end
	if dk:GetCount()>0 then Duel.SendtoDeck(dk,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
	if ex:GetCount()>0 then Duel.SendtoDeck(ex,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
