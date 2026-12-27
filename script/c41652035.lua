-- 盐
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,nil,6,2,nil,nil,99)
	-- 作为这张卡的超量召唤素材的「伟大之作」卡名记述怪兽，等级当作6星使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_XYZ_LEVEL)
	e0:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetTargetRange(LOCATION_MZONE,0)
	e0:SetTarget(s.xyztg)
	e0:SetValue(s.xyzlv)
	c:RegisterEffect(e0)
	-- ①：双方回合，把这张卡任意数量的超量素材取除，确认自己手卡·墓地最多那个数量的有「伟大之作」卡名记述的卡才能发动
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.effcost)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	c:RegisterEffect(e1)
end
function s.listed(c)
	return aux.IsCodeOrListed(c,41652000)
end
function s.xyztg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsLevelAbove(1) and s.listed(c)
end
function s.xyzlv(e,c,rc)
	if rc==e:GetHandler() then return 6 end
	return c:GetLevel()
end
function s.cfilter(c)
	return s.listed(c)
end
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if not c:CheckRemoveOverlayCard(tp,1,REASON_COST) then return false end
		if Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil) then return true end
		return Duel.IsPlayerAffectedByEffect(tp,41652045) and Duel.GetDecktopGroup(1-tp,1):GetCount()>0
	end
	local maxct=c:GetOverlayCount()
	if maxct<=0 then return end
	local ct=c:RemoveOverlayCard(tp,1,maxct,REASON_COST)
	if not ct or ct<=0 then return end
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil)
	if Duel.IsPlayerAffectedByEffect(tp,41652045) then
		local dg=Duel.GetDecktopGroup(1-tp,ct)
		if dg:GetCount()>0 then g:Merge(dg) end
	end
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local sg=g:Select(tp,1,math.min(ct,g:GetCount()),nil)
	if sg:GetCount()==0 then return end
	local hg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
	if hg:GetCount()>0 then
		Duel.ConfirmCards(1-tp,hg)
		Duel.ShuffleHand(tp)
	end
	local pg=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	if pg:GetCount()>0 then Duel.HintSelection(pg) end
	for tc in aux.Next(sg) do tc:CreateEffectRelation(e) end
	sg:KeepAlive()
	e:SetLabelObject(sg)
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK)
end
function s.hspfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp)
end
function s.ospfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp)
end
function s.disable(c,tc)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1,true)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DISABLE_EFFECT)
	e2:SetValue(RESET_TURN_SET)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e2,true)
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local sg=e:GetLabelObject()
	if not sg then return end
	local c=e:GetHandler()
	local handg=Group.CreateGroup()
	local otherg=Group.CreateGroup()
	for tc in aux.Next(sg) do
		if tc:IsRelateToEffect(e) then
			if tc:IsLocation(LOCATION_HAND) then handg:AddCard(tc)
			elseif tc:IsLocation(LOCATION_GRAVE+LOCATION_DECK+LOCATION_REMOVED+LOCATION_EXTRA) then otherg:AddCard(tc)
			end
		end
	end
	-- 手卡：手卡确认的怪兽特殊召唤，自己抽1张（特召失败不抽）
	local hg=handg:Filter(s.hspfilter,nil,e,tp)
	if hg:GetCount()>0 then
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local ok=false
		for tc in aux.Next(hg) do
			if ft<=0 then break end
			if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
				ft=ft-1
				ok=true
			end
		end
		if ok then
			Duel.SpecialSummonComplete()
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
	-- 那以外：那些位置确认的怪兽在自己场上效果无效特殊召唤（写法参考25924653）
	local og=otherg:Filter(s.ospfilter,nil,e,tp)
	if og:GetCount()>0 then
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local sumg=Group.CreateGroup()
		for tc in aux.Next(og) do
			if ft<=0 then break end
			if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
				sumg:AddCard(tc)
				ft=ft-1
			end
		end
		if sumg:GetCount()>0 then
			Duel.SpecialSummonComplete()
			-- 只对实际留在场上的卡无效，避免特招被卷回时把手卡的卡无效
			for tc in aux.Next(sumg) do
				if tc:IsLocation(LOCATION_MZONE) then s.disable(c,tc) end
			end
		end
	end
end
