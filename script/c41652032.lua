-- 赫尔墨斯之鸟
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	c:EnableReviveLimit()
	--同调召唤：可以把场上1只有「伟大之作」记述的怪兽当作调整使用
	aux.AddSynchroMixProcedure(c,s.matfilter1,nil,nil,s.matfilter4,1,99)
	--这张卡也能把自己场上2只有记述的怪兽送去墓地，从额外卡组特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.spcon)
	e0:SetTarget(s.sptg)
	e0:SetOperation(s.spop)
	c:RegisterEffect(e0)
	--①：双方回合，确认自己卡组·墓地各1张记述卡
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.effcon)
	e1:SetCost(s.effcost)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	c:RegisterEffect(e1)
end
function s.listed(c)
	return aux.IsCodeOrListed(c,41652000)
end
function s.matfilter1(c,syncard)
	if c:IsTuner(syncard) then return true end
	return s.listed(c) and syncard~=nil and c:IsControler(syncard:GetControler())
		and c:IsLocation(LOCATION_MZONE)
end
function s.matfilter4(c)
	return not c:IsTuner(nil)
end
function s.spfilter(c,tp)
	return s.listed(c) and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
		and c:IsAbleToGrave()
end
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	if not c:IsLocation(LOCATION_EXTRA) then return false end
	if Duel.GetLocationCountFromEx(tp,tp,nil,c)<=0 then return false end
	return Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_MZONE,0,nil,tp):GetCount()>=2
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_MZONE,0,nil,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=g:Select(tp,2,2,nil)
	if sg and sg:GetCount()==2 then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	Duel.SendtoGrave(g,REASON_SPSUMMON)
	g:DeleteGroup()
	if c then
		--这个方法特殊召唤的回合，①不能发动
		c:RegisterFlagEffect(id,RESET_PHASE+PHASE_END,0,1)
	end
end
function s.effcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)<=0
end
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local dg=Duel.GetMatchingGroup(s.listed,tp,LOCATION_DECK,0,nil)
	--唯一之物适用中：对方卡组顶的卡可以替代「卡组」这1张
	if Duel.IsPlayerAffectedByEffect(tp,41652045) then
		local tg=Duel.GetDecktopGroup(1-tp,1)
		if tg:GetCount()>0 then dg:Merge(tg) end
	end
	local gg=Duel.GetMatchingGroup(s.listed,tp,LOCATION_GRAVE,0,nil)
	if chk==0 then return dg:GetCount()>0 and gg:GetCount()>0 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local d1=dg:Select(tp,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g1=gg:Select(tp,1,1,nil)
	if d1:GetCount()==0 or g1:GetCount()==0 then return end
	local dk=d1:Filter(Card.IsControler,nil,tp)
	if dk:GetCount()>0 then
		Duel.ConfirmCards(1-tp,dk)
		Duel.ShuffleDeck(tp)
	end
	Duel.HintSelection(g1)
	local sg=d1:Clone()
	sg:Merge(g1)
	for tc in aux.Next(sg) do tc:CreateEffectRelation(e) end
	sg:KeepAlive()
	e:SetLabelObject(sg)
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local sg=e:GetLabelObject()
	if not sg then return end
	local dg=Group.CreateGroup()
	local og=Group.CreateGroup()
	for tc in aux.Next(sg) do
		if tc:IsRelateToEffect(e) then
			if tc:IsLocation(LOCATION_DECK) then dg:AddCard(tc)
			else og:AddCard(tc) end
		end
	end
	--●卡组：那些卡加入手卡，自己丢弃1张手卡
	if dg:GetCount()>0 then
		Duel.SendtoHand(dg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,dg)
		if Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
			Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT+REASON_DISCARD)
		end
	end
	--●那以外：那些卡除外
	if og:GetCount()>0 then
		Duel.Remove(og,POS_FACEUP,REASON_EFFECT)
	end
end
