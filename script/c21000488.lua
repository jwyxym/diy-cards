--喜多见柚的意见指定
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddEquipSpellEffect(c,true,true,Card.IsFaceup,nil)
	
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_EQUIP)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.eqcon)
	e3:SetTarget(s.eqtg)
	e3:SetOperation(s.eqop)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_DRAW+CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_MOVE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCountLimit(2,id)
	e4:SetCondition(s.con)
	e4:SetTarget(s.target)
	e4:SetOperation(s.prop)
	c:RegisterEffect(e4)
end

function s.eqcfilter(c,tp,ttc,cc)
	local tc=c:GetEquipTarget()
	return tc and tc:GetFieldID()==ttc:GetFieldID() and c:GetFieldID()==cc:GetFieldID()
end
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	local c = e:GetHandler():GetEquipTarget()
	return eg:IsExists(s.eqcfilter,1,nil,tp,c,e:GetHandler())
end
function s.filter(c)
	return c:IsSetCard(0x608) and not c:IsCode(id) and c:IsAbleToHand()
end
function s.filter2(c)
	return c:IsAbleToHand() and not c:IsCode(id)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chkc then return false end
	if chk==0 then return Duel.IsExistingTarget(s.filter2,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,nil)
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_ONFIELD,0,1,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g1=Duel.SelectTarget(tp,s.filter,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler())
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g2=Duel.SelectTarget(tp,s.filter2,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,g1:GetFirst())
	g1:Merge(g2)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g1,2,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	if sg:GetCount()>0 then
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end

function s.cfilter(c)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsLocation(LOCATION_MZONE)
		and (c:GetPreviousSequence()~=c:GetSequence() or c:GetPreviousControler()~=c:GetControler()) and c:IsSetCard(0x608)
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil) and e:GetHandler():GetEquipTarget()
end
function s.sfilter(c,ttg,tp)
	local seq = c:GetSequence()
	local controller = c:GetControler()
	local sc=ttg:GetFirst()
	while sc do
		local tseq = sc:GetSequence()
		if seq<=4 and ((controller==tp and seq==tseq) or (controller==1-tp and seq==4-tseq)) then
			return true
		end
		sc=ttg:GetNext()
	end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ttg = eg:Filter(s.cfilter,nil)
	local ccg = Group.CreateGroup()
	local sc=ttg:GetFirst()
	while sc do
		local sg = sc:GetColumnGroup():Filter(Card.IsAbleToHand,nil)
		ccg:Merge(sg)
		sc=ttg:GetNext()
	end
	if chk==0 then return ccg:GetCount()~=0 end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,ccg,#ccg,0,0)
end
function s.filter0(c)
	return c:IsSetCard(0x608) and c:IsFaceupEx()
end
function s.filter01(c)
	return c:IsSetCard(0x608) and c:IsFaceup()
end
function s.prop(e,tp,eg,ep,ev,re,r,rp)
	local ttg = eg:Filter(s.cfilter,nil)
	local ccg = Group.CreateGroup()
	local sc=ttg:GetFirst()
	while sc do
		local sg = sc:GetColumnGroup():Filter(Card.IsAbleToHand,nil)
		ccg:Merge(sg)
		sc=ttg:GetNext()
	end
	if ccg:GetCount()~=0 and Duel.SendtoHand(ccg,nil,REASON_EFFECT)~=0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter0),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.filter01,tp,LOCATION_MZONE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
		local eeg = Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter0),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
		local etg = Duel.SelectMatchingCard(tp,s.filter01,tp,LOCATION_MZONE,0,1,1,nil)
		if eeg and etg then
			local etc = eeg:GetFirst()
			if Duel.Equip(tp,etc,etg:GetFirst()) then
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(s.eqlimit)
				etc:RegisterEffect(e1)
				
				local fid=etc:GetFieldID()
				etc:RegisterFlagEffect(id,RESET_EVENT+RESET_TURN_SET+RESET_OVERLAY+RESET_MSCHANGE,EFFECT_FLAG_CLIENT_HINT,1,fid,aux.Stringid(id,3))
				local e3=Effect.CreateEffect(e:GetHandler())
				e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
				e3:SetCode(EVENT_LEAVE_FIELD)
				e3:SetLabel(fid)
				e3:SetLabelObject(etc)
				e3:SetOperation(s.damop)
				Duel.RegisterEffect(e3,tp)
			end
			
		end
		
	end
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if not eg:IsContains(tc) then return end
	if tc:GetFlagEffectLabel(id)~=e:GetLabel() then
		e:Reset()
		return
	end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Draw(e:GetHandler():GetOwner(),1,REASON_EFFECT)
	tc:ResetFlagEffect(id)
	e:Reset()
end

function s.eqlimit(e,c)
	return c:GetControler()==e:GetHandlerPlayer() and c:IsSetCard(0x608)
end