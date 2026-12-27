-- 天之红宝石
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	c:EnableReviveLimit()
	aux.AddFusionProcFunRep2(c,s.fusfilter,2,127,true)
	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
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
function s.fusfilter(c)
	return c:IsType(TYPE_MONSTER) and aux.IsCodeOrListed(c,41652000)
end
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local maxc=c:GetMaterialCount()
	if chk==0 then
		if maxc<=0 then return false end
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD+LOCATION_PZONE,LOCATION_ONFIELD+LOCATION_PZONE,nil)
		if Duel.IsPlayerAffectedByEffect(tp,41652045) then
			g:Merge(Duel.GetDecktopGroup(1-tp,maxc))
		end
		return g:GetCount()>0
	end
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD+LOCATION_PZONE,LOCATION_ONFIELD+LOCATION_PZONE,nil)
	if Duel.IsPlayerAffectedByEffect(tp,41652045) then
		local dg=Duel.GetDecktopGroup(1-tp,maxc)
		if dg:GetCount()>0 then g:Merge(dg) end
	end
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local sg=g:Select(tp,1,math.min(maxc,g:GetCount()),nil)
	if sg:GetCount()==0 then return end
	-- 场上选中的卡确认（里侧怪兽暂时翻开确认，不改变表示形式）
	local fdg=sg:Filter(Card.IsLocation,nil,LOCATION_ONFIELD+LOCATION_PZONE):Filter(Card.IsFacedown,nil)
	if fdg:GetCount()>0 then
		local og=fdg:Filter(Card.IsControler,nil,tp)
		local eg=fdg:Filter(Card.IsControler,nil,1-tp)
		if og:GetCount()>0 then Duel.ConfirmCards(1-tp,og) end
		if eg:GetCount()>0 then Duel.ConfirmCards(tp,eg) end
	end
	-- 对方卡组顶的卡保持里侧不公开
	for tc in aux.Next(sg) do tc:CreateEffectRelation(e) end
	sg:KeepAlive()
	e:SetLabelObject(sg)
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,1-tp,LOCATION_EXTRA)
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local sg=e:GetLabelObject()
	if not sg then return end
	local ownm=Group.CreateGroup()
	local otherg=Group.CreateGroup()
	for tc in aux.Next(sg) do
		if tc:IsRelateToEffect(e) then
			if tc:IsLocation(LOCATION_ONFIELD+LOCATION_PZONE) then
				if tc:IsControler(tp) then
					-- 自己场上的卡属于「自己场上」分支（魔陷不会触发等级变化，也不属于「那以外」）
					if tc:IsLocation(LOCATION_MZONE) and tc:IsType(TYPE_MONSTER) then
						ownm:AddCard(tc)
					end
				else
					otherg:AddCard(tc)
				end
			else
				otherg:AddCard(tc)
			end
		end
	end
	-- 自己场上：只要确认了自己的怪兽，就宣言1~7，确认的双方场上的表侧怪兽等级变成那个等级直到离场
	if ownm:GetCount()>0 then
		local lv=Duel.AnnounceLevel(tp,1,7)
		for tc in aux.Next(sg) do
			if tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup()
				and tc:IsType(TYPE_MONSTER) and not tc:IsImmuneToEffect(e) then
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_CHANGE_LEVEL)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(lv)
				tc:RegisterEffect(e1)
			end
		end
	end
	-- 那以外：确认对方的额外卡组。那之后，对方必须以对方场上的怪兽作为素材进行1次融合·同调·超量·连接召唤
	if otherg:GetCount()>0 then
		local eg=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
		Duel.ConfirmCards(tp,eg,true)
		Duel.BreakEffect()
		s.extrasummon(1-tp,e)
	end
end
function s.fmatfilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
end
function s.fusfilter2(c,e,tp,m)
	return c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,tp)
end
function s.syncfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsSynchroSummonable(nil)
end
function s.xyzfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsXyzSummonable(nil)
end
function s.linkfilter(c)
	return c:IsType(TYPE_LINK) and c:IsLinkSummonable(nil)
end
function s.extrasummon(tp,e)
	local mg=Duel.GetFusionMaterial(tp):Filter(s.fmatfilter,nil,tp)
	local b1=Duel.IsExistingMatchingCard(s.fusfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
	local b2=Duel.IsExistingMatchingCard(s.syncfilter,tp,LOCATION_EXTRA,0,1,nil)
	local b3=Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil)
	local b4=Duel.IsExistingMatchingCard(s.linkfilter,tp,LOCATION_EXTRA,0,1,nil)
	if not (b1 or b2 or b3 or b4) then return false end
	local op
	if b1 and not b2 and not b3 and not b4 then op=1
	elseif b2 and not b1 and not b3 and not b4 then op=2
	elseif b3 and not b1 and not b2 and not b4 then op=3
	elseif b4 and not b1 and not b2 and not b3 then op=4
	else
		op=aux.SelectFromOptions(tp,{b1,aux.Stringid(id,1),1},{b2,aux.Stringid(id,2),2},{b3,aux.Stringid(id,3),3},{b4,aux.Stringid(id,4),4})
	end
	if op==1 then
		local g=Duel.GetMatchingGroup(s.fusfilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if tc then
			local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
			if mat and mat:GetCount()>0 then
				tc:SetMaterial(mat)
				Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				Duel.BreakEffect()
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
				tc:CompleteProcedure()
			end
		end
	elseif op==2 then
		local g=Duel.GetMatchingGroup(s.syncfilter,tp,LOCATION_EXTRA,0,nil)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if tc then Duel.SynchroSummon(tp,tc,nil) end
	elseif op==3 then
		local g=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if tc then Duel.XyzSummon(tp,tc,nil) end
	elseif op==4 then
		local g=Duel.GetMatchingGroup(s.linkfilter,tp,LOCATION_EXTRA,0,nil)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if tc then Duel.LinkSummon(tp,tc,nil) end
	end
	return true
end
