-- 吾等之事
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	--①：作为这张卡发动时的效果处理
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_TOGRAVE+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.acttg)
	e1:SetOperation(s.actop)
	c:RegisterEffect(e1)
	--②：1回合1次，对方发动的效果处理时，丢弃1张记述卡，那个效果变为双方抽到6张
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCondition(s.chcon)
	e2:SetOperation(s.chop)
	c:RegisterEffect(e2)
	--③：这张卡被除外的场合，在自己的场地区域盖放
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_REMOVE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.setcon)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
end
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.monfilter(c)
	return c:IsType(TYPE_MONSTER)
end
function s.thfilter(c,att)
	return c:IsType(TYPE_MONSTER) and aux.IsCodeOrListed(c,41652000) and c:IsAttribute(att)
end
function s.actop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.monfilter,1-tp,LOCATION_HAND,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_CONFIRM)
	local tc=Duel.SelectMatchingCard(1-tp,s.monfilter,1-tp,LOCATION_HAND,0,1,1,nil):GetFirst()
	if not tc then return end
	Duel.ConfirmCards(tp,tc)
	local att=tc:GetAttribute()
	Duel.ShuffleHand(1-tp)
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil,att)
	local hg=g:Filter(Card.IsAbleToHand,nil)
	local gg=g:Filter(Card.IsAbleToGrave,nil)
	if hg:GetCount()==0 and gg:GetCount()==0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
	local op
	if hg:GetCount()>0 and gg:GetCount()>0 then
		op=aux.SelectFromOptions(tp,{true,aux.Stringid(id,1),1},{true,aux.Stringid(id,2),2})
	elseif hg:GetCount()>0 then
		op=1
	else
		op=2
	end
	if op==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=hg:Select(tp,1,1,nil)
		if sg:GetCount()>0 then
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg)
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local sg=gg:Select(tp,1,1,nil)
		if sg:GetCount()>0 then
			Duel.SendtoGrave(sg,REASON_EFFECT)
		end
	end
end
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and not Duel.IsChainDisabled(ev) and e:GetHandler():GetFlagEffect(id)<=0
end
function s.disfilter(c)
	return aux.IsCodeOrListed(c,41652000) and c:IsDiscardable()
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local ct=Duel.DiscardHand(tp,s.disfilter,1,1,REASON_EFFECT+REASON_DISCARD)
	if ct>0 then
		local g=Group.CreateGroup()
		Duel.ChangeTargetCard(ev,g)
		Duel.ChangeChainOperation(ev,s.chpop)
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,4))
	end
end
function s.chpop(e,tp,eg,ep,ev,re,r,rp)
	--tp为原效果控制者（控制者视角的对方）：先由对方抽到6张，再由控制者抽到6张
	local p=tp
	local n=6-Duel.GetFieldGroupCount(p,LOCATION_HAND,0)
	if n>0 then Duel.Draw(p,n,REASON_EFFECT) end
	local q=1-p
	local m=6-Duel.GetFieldGroupCount(q,LOCATION_HAND,0)
	if m>0 then Duel.Draw(q,m,REASON_EFFECT) end
end
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldCard(tp,LOCATION_FZONE,0)==nil end
	Duel.SetOperationInfo(0,CATEGORY_TOFIELD,e:GetHandler(),1,tp,LOCATION_FZONE)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_REMOVED) or not c:IsFaceup() then return end
	if Duel.GetFieldCard(tp,LOCATION_FZONE,0)~=nil then return end
	Duel.MoveToField(c,tp,tp,LOCATION_FZONE,POS_FACEDOWN,true)
end
