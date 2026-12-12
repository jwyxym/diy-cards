local s,id,o=GetID()
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetOperation(s.acop)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(4179255)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.accon)
	e1:SetTarget(s.rctg)
	e1:SetOperation(s.rcop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DISABLE)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD)
	e2:SetTarget(s.distg)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVING)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCondition(s.negcon)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)

	s.init_record()
end

function s.init_record()
	if s.record_inited then return end
	s.record_inited=true
	s.record={}
	local ge1=Effect.GlobalEffect()
	ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge1:SetCode(EVENT_DESTROYED)
	ge1:SetOperation(s.recop)
	Duel.RegisterEffect(ge1,0)
	local ge2=Effect.GlobalEffect()
	ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge2:SetCode(EVENT_REMOVE)
	ge2:SetOperation(s.recop)
	Duel.RegisterEffect(ge2,0)
end

function s.check_turn()
	local t=Duel.GetTurnCount()
	if s.rec_turn~=t then
		s.record={}
		s.rec_turn=t
	end
end

function s.recfilter(c,p,re,r)
	if not c or p==nil or r==nil then return false end
	if c:IsControler(p) then return false end
	if re then
		local rc=re:GetHandler()
		return rc~=nil and rc:IsSetCard(0x2bee)
	elseif r&REASON_BATTLE~=0 then
		local a=Duel.GetAttacker()
		return a~=nil and a:IsSetCard(0x2bee) and a:GetControler()==p
	end
	return false
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	if not s.record then s.record={} end
	s.check_turn()
	local p
	if re then
		p=rp
	elseif r&REASON_BATTLE~=0 then
		local a=Duel.GetAttacker()
		if a then p=a:GetControler() end
	end
	if p==nil then return end
	local g=eg:Filter(s.recfilter,nil,p,re,r)
	local tc=g:GetFirst()
	while tc do
		if tc:IsType(TYPE_MONSTER) or tc:IsType(TYPE_SPELL) or tc:IsType(TYPE_TRAP) then
			s.record[p]=s.record[p] or {}
			s.record[p][tc:GetOriginalCode()]=true
		end
		tc=g:GetNext()
	end
end
function s.clrop(e,tp,eg,ep,ev,re,r,rp)
	s.record={}
	s.rec_turn=Duel.GetTurnCount()
end
function s.isrec(tp,code)
	if not s.record then s.record={} end
	s.check_turn()
	local rec=s.record[tp]
	return rec~=nil and rec[code]==true
end

function s.acop(e,tp,eg,ep,ev,re,r,rp,chk)
	Duel.RaiseEvent(e:GetHandler(),4179255,e,0,tp,tp,Duel.GetCurrentChain())
end
function s.accon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:IsActiveType(TYPE_FIELD) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and re:GetHandler()==e:GetHandler()
end

function s.famfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x2bee)
end
function s.anyfilter(c)
	return true
end
function s.rctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.famfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,1-tp,LOCATION_GRAVE)
end
function s.gselect(g)
	return g:IsExists(s.famfilter,1,nil)
end
function s.rcop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(Card.IsAbleToDeck),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if g:GetCount()<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:SelectSubGroup(tp,s.gselect,false,1,3)
	if not sg or sg:GetCount()<=0 then return end
	Duel.HintSelection(sg)
	local ct=Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	if ct<=0 then return end
	Duel.BreakEffect()
	local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,nil)
	if rg:GetCount()<=0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end
	local n=math.min(ct,rg:GetCount())
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local sg=rg:Select(tp,1,n,nil)
	if sg:GetCount()>0 then
		Duel.HintSelection(sg)
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end

function s.distg(e,c)
	if c:IsFacedown() then return false end
	if not s.isrec(e:GetHandlerPlayer(),c:GetOriginalCode()) then return false end
	local ot=c:GetOriginalType()
	if (ot&TYPE_MONSTER)~=0 then
		return (ot&TYPE_EFFECT)~=0
	end
	return true
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if not rc then return false end
	if rc:IsCode(id) then return false end
	return s.isrec(tp,rc:GetOriginalCode())
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end
