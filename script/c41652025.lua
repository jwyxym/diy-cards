-- 青狮
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	-- ①：双方回合，确认自己手卡·场上·墓地的这张卡和其他1张有「伟大之作」的卡名记述的卡才能发动
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
	e1:SetCountLimit(2,id)
	e1:SetCost(s.effcost)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	c:RegisterEffect(e1)
	-- 同调召唤「赫尔墨斯之鸟」时，可以把此卡当作调整使用
	local eT=Effect.CreateEffect(c)
	eT:SetType(EFFECT_TYPE_SINGLE)
	eT:SetCode(EFFECT_TUNER)
	eT:SetValue(s.tunerval)
	c:RegisterEffect(eT)
end
function s.tunerval(e,sc)
	return sc and sc:IsCode(41652032) and e:GetHandler():IsControler(sc:GetControler())
end
function s.listed(c)
	return aux.IsCodeOrListed(c,41652000)
end
function s.cfilter(c,tp,ex)
	return c~=ex and s.listed(c) and c:IsControler(tp)
		and c:IsLocation(LOCATION_HAND+LOCATION_ONFIELD+LOCATION_PZONE+LOCATION_GRAVE)
end
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_PZONE+LOCATION_GRAVE,0,nil,tp,c)
		if g:GetCount()>0 then return true end
		return Duel.IsPlayerAffectedByEffect(tp,41652045) and Duel.GetDecktopGroup(1-tp,1):GetCount()>0
	end
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_PZONE+LOCATION_GRAVE,0,nil,tp,c)
	if Duel.IsPlayerAffectedByEffect(tp,41652045) then
		local dg=Duel.GetDecktopGroup(1-tp,1)
		if dg:GetCount()>0 then g:Merge(dg) end
	end
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local sg=Group.CreateGroup()
	sg:AddCard(c)
	sg:AddCard(tc)
	local hg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
	if hg:GetCount()>0 then
		Duel.ConfirmCards(1-tp,hg)
		Duel.ShuffleHand(tp)
	end
	local fg=sg:Filter(Card.IsLocation,nil,LOCATION_ONFIELD+LOCATION_PZONE):Filter(Card.IsFacedown,nil)
	if fg:GetCount()>0 then Duel.ConfirmCards(1-tp,fg) end
	local pg=sg:Filter(Card.IsLocation,nil,LOCATION_ONFIELD+LOCATION_PZONE+LOCATION_GRAVE)
	if pg:GetCount()>0 then Duel.HintSelection(pg) end
	for x in aux.Next(sg) do x:CreateEffectRelation(e) end
	sg:KeepAlive()
	e:SetLabelObject(sg)
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,tp,LOCATION_HAND)
end
function s.hspfilter(c,e,tp)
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
	local fieldg=Group.CreateGroup()
	local otherg=Group.CreateGroup()
	for tc in aux.Next(sg) do
		if tc:IsRelateToEffect(e) then
			if tc:IsLocation(LOCATION_HAND) then handg:AddCard(tc)
			elseif tc:IsLocation(LOCATION_ONFIELD+LOCATION_PZONE) then fieldg:AddCard(tc)
			elseif tc:IsLocation(LOCATION_GRAVE+LOCATION_DECK+LOCATION_REMOVED+LOCATION_EXTRA) then otherg:AddCard(tc)
			end
		end
	end
	-- 手卡：手卡确认的怪兽效果无效特殊召唤（写法参考25924653）
	local hg=handg:Filter(s.hspfilter,nil,e,tp)
	if hg:GetCount()>0 then
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local sumg=Group.CreateGroup()
		for tc in aux.Next(hg) do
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
	-- 场上：场上确认的卡破坏；成功破坏后，从卡组把那个数量的有记述的卡加入手卡
	if fieldg:GetCount()>0 then
		local ct=Duel.Destroy(fieldg,REASON_EFFECT)
		if ct>0 then
			local dg=Duel.GetMatchingGroup(s.dfilter,tp,LOCATION_DECK,0,nil)
			if dg:GetCount()>0 then
				local sg=dg
				if dg:GetCount()>ct then
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
					sg=dg:Select(tp,ct,ct,nil)
				end
				if sg:GetCount()>0 then
					Duel.SendtoHand(sg,nil,REASON_EFFECT)
					Duel.ConfirmCards(1-tp,sg)
				end
			end
		end
	end
	-- 那以外：那些位置确认的卡除外
	if otherg:GetCount()>0 then
		local dg=otherg:Filter(Card.IsLocation,nil,LOCATION_DECK)
		if dg:GetCount()>0 then Duel.DisableShuffleCheck() end
		Duel.Remove(otherg,POS_FACEUP,REASON_EFFECT)
	end
end
function s.dfilter(c)
	return s.listed(c) and c:IsAbleToHand()
end

