--龙洄之日坠·薇丝佩拉
local s,id,o=GetID()
function s.initial_effect(c)
	--同调召唤：仪式调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,s.tunerfilter,aux.NonTuner(nil),1)
	--①：这张卡特殊召唤的场合才能发动。从卡组将1张「龙洄」卡加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--②：对方把怪兽特殊召唤时发动。那些怪兽直到结束阶段除外。那之后，对方可以从卡组把1只属性和那之中1只怪兽相同的怪兽加入手卡。
	--这个回合，那些属性的怪兽特殊召唤时，这张卡不能把这个效果发动
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.rmcon)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	--③：光属性怪兽仪式召唤时发动。墓地的这张卡特殊召唤，那些卡回到卡组
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCountLimit(1,id+2)
	e3:SetCondition(s.rtcon)
	e3:SetTarget(s.rttg)
	e3:SetOperation(s.rtop)
	c:RegisterEffect(e3)
end
function s.tunerfilter(c)
	return c:IsType(TYPE_TUNER) and c:IsType(TYPE_RITUAL)
end
--①
function s.thfilter(c)
	return c:IsSetCard(0xe9b) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
--②
--本回合已经被这个效果除外过的属性（按卡记录，回合结束清空）
function s.getlock(c)
	local t=s.atlock
	if not t then return 0 end
	local rec=t[c]
	if not rec or rec.turn~=Duel.GetTurnCount() then return 0 end
	return rec.mask
end
function s.addlock(c,mask)
	s.atlock=s.atlock or {}
	local t=s.atlock
	local rec=t[c]
	if not rec or rec.turn~=Duel.GetTurnCount() then
		rec={turn=Duel.GetTurnCount(),mask=0}
		t[c]=rec
	end
	rec.mask=bit.bor(rec.mask,mask)
end
function s.opfilter(c,p)
	return c:IsControler(p) and c:IsType(TYPE_MONSTER)
end
function s.rmfilter(c,mask)
	return c:IsAbleToRemove() and bit.band(mask,c:GetAttribute())==0
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(s.opfilter,nil,1-tp)
	if g:GetCount()==0 then return false end
	local mask=s.getlock(e:GetHandler())
	return g:IsExists(s.rmfilter,1,nil,mask)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=eg:Filter(s.opfilter,nil,1-tp)
	if g:GetCount()==0 then return end
	local mask=s.getlock(c)
	local rg=g:Filter(s.rmfilter,nil,mask)
	if rg:GetCount()==0 then return end
	--先记录属性：无论对方之后是否把怪兽加入手卡，都进入这个自肃
	local nm=0
	local tc=rg:GetFirst()
	while tc do
		nm=bit.bor(nm,tc:GetAttribute())
		tc=rg:GetNext()
	end
	s.addlock(c,nm)
	--记录属性：即使对方之后不加卡，也照样进入自肃
	local attrs={}
	local tc3=rg:GetFirst()
	while tc3 do
		local a=tc3:GetAttribute()
		if a>0 then attrs[#attrs+1]=a end
		tc3=rg:GetNext()
	end
	--一时除外（直到结束阶段除外）：结束阶段返回场上，不是特殊召唤
	if Duel.Remove(rg,0,REASON_EFFECT+REASON_TEMPORARY)==0 then return end
	local og=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_REMOVED)
	if og:GetCount()==0 then return end
	local fid=c:GetFieldID()
	local tc2=og:GetFirst()
	while tc2 do
		tc2:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
		tc2=og:GetNext()
	end
	og:KeepAlive()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetLabel(fid)
	e1:SetLabelObject(og)
	e1:SetCondition(s.retcon)
	e1:SetOperation(s.retop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	if Duel.GetCurrentPhase()==PHASE_END then
		--已经在结束阶段：立刻返回
		s.doret(tp,fid,og)
		e1:Reset()
	end
	--那之后，对方可以从卡组把1只属性和那些怪兽之中任意1只相同的怪兽加入手卡
	if #attrs==0 then return end
	if not Duel.IsExistingMatchingCard(s.deckfilter,1-tp,LOCATION_DECK,0,1,nil,attrs) then return end
	if not Duel.SelectYesNo(1-tp,aux.Stringid(id,4)) then return end
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_ATOHAND)
	local dg=Duel.SelectMatchingCard(1-tp,s.deckfilter,1-tp,LOCATION_DECK,0,1,1,nil,attrs)
	if dg:GetCount()>0 then
		Duel.SendtoHand(dg,1-tp,REASON_EFFECT)
		Duel.ConfirmCards(tp,dg)
	end
end
function s.deckfilter(c,attrs)
	local a=c:GetAttribute()
	for i=1,#attrs do
		if a==attrs[i] then return true end
	end
	return false
end
function s.retfilter(c,fid)
	return c:GetFlagEffectLabel(id)==fid
end
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local og=e:GetLabelObject()
	if not og or not og:IsExists(s.retfilter,1,nil,e:GetLabel()) then
		if og then og:DeleteGroup() end
		e:Reset()
		return false
	end
	return true
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	s.doret(tp,e:GetLabel(),e:GetLabelObject())
end
--结束阶段：把这次一时除外的卡返回场上（按持有者分边，格子不够则选部分返回、其余规则送墓）
function s.doret(tp,fid,og)
	local g=og:Filter(s.retfilter,nil,fid)
	if g:GetCount()<=0 then
		og:DeleteGroup()
		return
	end
	for p=0,1 do
		local tg=g:Filter(Card.IsPreviousControler,nil,p)
		if tg:GetCount()>0 then
			local ft=Duel.GetLocationCount(p,LOCATION_MZONE)
			if ft<=0 then
				Duel.SendtoGrave(tg,REASON_RULE)
			elseif tg:GetCount()>ft then
				Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TOFIELD)
				local sg=tg:Select(p,ft,ft,nil)
				local tc=sg:GetFirst()
				while tc do
					Duel.ReturnToField(tc)
					tc=sg:GetNext()
				end
				tg:Sub(sg)
				Duel.SendtoGrave(tg,REASON_RULE)
			else
				local tc=tg:GetFirst()
				while tc do
					Duel.ReturnToField(tc)
					tc=tg:GetNext()
				end
			end
		end
	end
	og:DeleteGroup()
end
--③
function s.rfilter(c)
	return c:IsSummonType(SUMMON_TYPE_RITUAL) and c:IsAttribute(ATTRIBUTE_LIGHT)
		and c:IsLocation(LOCATION_MZONE) and c:IsAbleToDeck()
end
function s.rtcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and eg:IsExists(s.rfilter,1,nil)
end
function s.rttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
			and eg:IsExists(s.rfilter,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,0,0)
end
function s.rtop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	local g=eg:Filter(s.rfilter,nil)
	if g:GetCount()>0 then
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
