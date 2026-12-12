--喜多见柚的例行整理
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.prop0)
	c:RegisterEffect(e1)
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_LEAVE_GRAVE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_MOVE)
	e4:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCountLimit(1,id)
	e4:SetCondition(s.con)
	e4:SetTarget(s.target2)
	e4:SetOperation(s.prop2)
	c:RegisterEffect(e4)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.prop0(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_MOVE)
	e1:SetCountLimit(2)
	e1:SetCondition(s.con)
	e1:SetOperation(s.prop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.cfilter(c)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsLocation(LOCATION_MZONE)
		and (c:GetPreviousSequence()~=c:GetSequence() or c:GetPreviousControler()~=c:GetControler()) and c:IsSetCard(0x608)
end
function s.filter0(c)
	return c:IsSetCard(0x608) and not c:IsForbidden()
end
function s.filter1(c)
	return c:IsSetCard(0x615) and c:IsFaceup()
end
function s.filter11(c)
	return c:IsFaceup()
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.GetMatchingGroupCount(s.filter11,tp,LOCATION_MZONE,0,nil)>0
end
function s.prop(e,tp,eg,ep,ev,re,r,rp)
	local g = Duel.GetDecktopGroup(tp,4)
	if g:GetCount()~=4 then 
		e:Reset()
		return
	end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,5))
	Duel.ConfirmDecktop(tp,4)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
	local g2 = g:Filter(s.filter0,nil):Select(tp,1,1,nil)
	if g2:GetCount()~=0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
		local g3 = Duel.SelectMatchingCard(tp,s.filter11,tp,LOCATION_MZONE,0,1,1,nil)
		if g3:GetCount()~=0 then
			local etc = g2:GetFirst()
			local etg = g3:GetFirst()
			if Duel.Equip(tp,etc,etg) then
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(s.eqlimit)
				etc:RegisterEffect(e1)
				
				local e2=Effect.CreateEffect(e:GetHandler())
				e2:SetType(EFFECT_TYPE_EQUIP)
				e2:SetCode(EFFECT_UPDATE_ATTACK)
				e2:SetValue(1000)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				etc:RegisterEffect(e2)
			end
		end
	end
	Duel.ShuffleDeck(tp)
	
end
function s.eqlimit(e,c)
	return true
end


function s.filter00(c)
	return c:IsSetCard(0x608) and not c:IsForbidden() and c:IsFaceupEx()
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter00,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,e:GetHandler()) and Duel.GetLocationCount(tp,LOCATION_SZONE)>1 and Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_MZONE,0,1,nil) end
	
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),2,0,0)
end
function s.prop2(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) or not e:GetHandler():IsFaceupEx() then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
	local eeg = Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter00),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,e:GetHandler())
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local etg = Duel.SelectMatchingCard(tp,s.filter1,tp,LOCATION_MZONE,0,1,1,nil)
	eeg:AddCard(e:GetHandler())
	if eeg and etg then
		local tc=eeg:GetFirst()
		while tc do
			Duel.Equip(tp,tc,etg:GetFirst(),true,true)
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(s.eqlimit)
			tc:RegisterEffect(e1)
			
			local fid=tc:GetFieldID()
			tc:RegisterFlagEffect(id,RESET_EVENT+RESET_TURN_SET+RESET_OVERLAY+RESET_MSCHANGE,EFFECT_FLAG_CLIENT_HINT,1,fid,aux.Stringid(id,3))
			
			local e3=Effect.CreateEffect(e:GetHandler())
			e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e3:SetCode(EVENT_CHAINING)
			e3:SetRange(LOCATION_SZONE)
			e3:SetLabel(fid)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetOperation(s.regop)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
			local e4=Effect.CreateEffect(e:GetHandler())
			e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e4:SetCode(EVENT_CHAIN_SOLVED)
			e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e4:SetRange(LOCATION_SZONE)
			e4:SetLabel(fid)
			e4:SetCondition(s.seqcon)
			e4:SetOperation(s.seqop)
			e4:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e4)
			
			tc=eeg:GetNext()
		end
		Duel.EquipComplete()
		
	end
end
function s.eqlimit(e,c)
	return c:GetControler()==e:GetHandlerPlayer() and c:IsSetCard(0x615)
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(e:GetLabel(),RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_CHAIN,0,1)
end
function s.seqcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetFlagEffect(e:GetLabel())~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,PLAYER_NONE,0)>0
end
function s.seqop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetEquipTarget()
	if not tc or Duel.GetLocationCount(tp,LOCATION_MZONE,PLAYER_NONE,0)<1 or not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,6))
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
	local s=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0)
	local nseq=math.log(s,2)
	Duel.MoveSequence(tc,nseq)
end