-- 龙洄之返始（规则上当作「龙洄之歌」使用）
local s,id,o=GetID()
local SET_RYUKAI=0xe9b

function s.initial_effect(c)
	aux.AddCodeList(c,41670000)
	-- ① 除外卡组1张「龙洄」卡，从卡组把1张「龙洄」卡送去墓地；5种属性以上时可再当作仪式召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DECKDES+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	-- ② 「龙洄」怪兽特殊召唤的场合，除外墓地的这张卡，破坏自己场上1只「龙洄」怪兽抽2张
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.con2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

--========== ① ==========
function s.rkfilter(c)
	return c:IsSetCard(SET_RYUKAI) and c:IsAbleToRemove()
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 代价除外1张 + 效果再送墓1张，卡组至少要有2张「龙洄」卡
		return Duel.GetMatchingGroupCount(s.rkfilter,tp,LOCATION_DECK,0,nil)>=2
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.rkfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.tgfilter(c)
	return c:IsSetCard(SET_RYUKAI) and c:IsAbleToGrave()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1)
	if s.attrcount(tp)>=5 then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	end
end
-- 自己墓地·除外状态的「龙洄」怪兽属性种类数
function s.attrfilter(c)
	return c:IsSetCard(SET_RYUKAI) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
function s.attrcount(tp)
	local g=Duel.GetMatchingGroup(s.attrfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	local t={}
	local ct=0
	local tc=g:GetFirst()
	while tc do
		local a=tc:GetAttribute()
		if a and not t[a] then
			t[a]=true
			ct=ct+1
		end
		tc=g:GetNext()
	end
	return ct
end
function s.rtfilter(c,e,tp)
	return c:IsSetCard(SET_RYUKAI) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	-- 从卡组把1张「龙洄」卡送去墓地
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
	-- 5种属性以上：可以再把自己墓地·除外状态的1只「龙洄」怪兽当作仪式召唤
	if s.attrcount(tp)<5 then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.rtfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local rg=Duel.SelectMatchingCard(tp,s.rtfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	local tc=rg:GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,true,true,POS_FACEUP)>0 then
		tc:CompleteProcedure()
	end
end

--========== ② ==========
function s.mfilter(c)
	return c:IsSetCard(SET_RYUKAI) and c:IsType(TYPE_MONSTER)
end
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.mfilter,1,nil)
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.dfilter(c)
	return c:IsSetCard(SET_RYUKAI) and c:IsType(TYPE_MONSTER)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local g=Duel.GetMatchingGroup(s.dfilter,tp,LOCATION_MZONE,0,nil)
	if g:GetCount()>0 then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
	end
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.dfilter,tp,LOCATION_MZONE,0,nil)
	local ct=0
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local sg=g:Select(tp,1,1,nil)
		if sg:GetCount()>0 then ct=Duel.Destroy(sg,REASON_EFFECT) end
	end
	if ct>0 then
		Duel.Draw(tp,2,REASON_EFFECT)
		return
	end
	-- 没有把卡破坏的场合：可以代替，将双方场上的卡全部直到结束阶段除外
	if not Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then return end
	if Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		s.tempop(e,tp)
	end
end
function s.tempop(e,tp)
	local og=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if og:GetCount()==0 then return end
	local fid=e:GetHandler():GetFieldID()
	local fu=og:Filter(Card.IsFaceup,nil)
	local fd=og:Filter(Card.IsFacedown,nil)
	if fu:GetCount()>0 then Duel.Remove(fu,0,REASON_EFFECT+REASON_TEMPORARY) end
	if fd:GetCount()>0 then Duel.Remove(fd,POS_FACEDOWN,REASON_EFFECT+REASON_TEMPORARY) end
	local tc=og:GetFirst()
	while tc do
		if tc:IsLocation(LOCATION_REMOVED) then
			tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
		end
		tc=og:GetNext()
	end
	og:KeepAlive()
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetLabel(Duel.GetTurnCount())
	e1:SetLabelObject(og)
	e1:SetCondition(s.retcon)
	e1:SetOperation(s.retop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnCount()==e:GetLabel()
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local og=e:GetLabelObject()
	local tc=og:GetFirst()
	while tc do
		if tc:IsLocation(LOCATION_REMOVED) then Duel.ReturnToField(tc) end
		tc=og:GetNext()
	end
end
