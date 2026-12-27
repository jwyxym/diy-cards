--熔魂Ω·幽冥
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddXyzProcedureLevelFree(c,s.matfilter,s.xyzcheck,2,2,s.ovfilter,aux.Stringid(id,0),s.xyzop)
	c:EnableReviveLimit()

	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetValue(1)
	c:RegisterEffect(e0)

	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)

	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.cpcost)
	e2:SetOperation(s.cpop)
	c:RegisterEffect(e2)

	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_DECK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.ovcon)
	e3:SetTarget(s.ovtg)
	e3:SetOperation(s.ovop)
	c:RegisterEffect(e3)

	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.checkop)
		Duel.RegisterEffect(ge1,0)
	end
end

function s.matfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetRank()==1
end
function s.xyzcheck(g)
	return g:GetClassCount(Card.GetRank)==1
end
function s.ovfilter(c)
	return c:IsFaceup() and c:IsAllTypes(TYPE_XYZ+TYPE_MONSTER) and Duel.GetFlagEffect(tp,id+100)>=3
end
function s.xyzop(e,tp,chk)
	if chk==0 then return Duel.GetFlagEffect(tp,id+200)==0 end
	Duel.RegisterFlagEffect(tp,id+200,RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL) and re:GetHandler():IsType(TYPE_QUICKPLAY) and rp==tp then
		Duel.RegisterFlagEffect(tp,id+100,RESET_PHASE+PHASE_END,0,1)
	end
end

function s.atkval(e,c)
	local g=c:GetOverlayGroup()
	local atk=0
	local ct=0
	for tc in aux.Next(g) do
		if tc:IsType(TYPE_XYZ) and tc:GetRank()==1 then
			atk=atk+tc:GetAttack()
		elseif tc:IsType(TYPE_QUICKPLAY) and tc:IsType(TYPE_SPELL) then
			ct=ct+1
		end
	end
	return atk+ct*500
end

function s.cpcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=c:GetOverlayGroup():Filter(function(tc) return tc:IsSetCard(0x3572) and tc:IsType(TYPE_XYZ) and tc:IsAbleToExtra() end,nil)
	if chk==0 then return #g>=1 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,1,1,nil)
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	e:SetLabelObject(sg:GetFirst())
end

function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	if not tc then return end
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		c:CopyEffect(tc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_XYZ))
	e1:SetValue(s.indct)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

function s.indct(e,re,r,rp)
	if bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0 then
		return 1
	else
		return 0
	end
end

function s.ovcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsPreviousControler,1,nil,tp) and e:GetHandler():IsFaceup()
end

function s.ovfilter1(c)
	return c:IsSetCard(0x3572) and c:IsType(TYPE_XYZ)
end

function s.ovfilter2(c)
	return c:IsType(TYPE_QUICKPLAY) and c:IsType(TYPE_SPELL)
end

function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local b1=Duel.GetFlagEffect(tp,id+10000)==0
		and Duel.IsExistingMatchingCard(s.ovfilter1,tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,nil)
	local b2=Duel.GetFlagEffect(tp,id+20000)==0
		and Duel.IsExistingMatchingCard(s.ovfilter2,tp,LOCATION_GRAVE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.ovfilter2,tp,LOCATION_DECK,0,1,nil)
	if chk==0 then return b1 or b2 end
	local opt=0
	local off=1
	local ops={}
	if b1 then
		ops[off]=aux.Stringid(id,3)
		off=off+1
	end
	if b2 then
		ops[off]=aux.Stringid(id,4)
		off=off+1
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)
	local sel=Duel.SelectOption(tp,table.unpack(ops))
	if b1 and b2 then
		opt=sel
	elseif b1 then
		opt=0
	else
		opt=1
	end
	e:SetLabel(opt)
end

function s.ovop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local opt=e:GetLabel()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if opt==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		local g=Duel.SelectMatchingCard(tp,s.ovfilter1,tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,1,nil)
		if #g>0 then
			Duel.Overlay(c,g)
		end
		Duel.RegisterFlagEffect(tp,id+10000,RESET_PHASE+PHASE_END,0,1)
	elseif opt==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		local g1=Duel.SelectMatchingCard(tp,s.ovfilter2,tp,LOCATION_GRAVE,0,1,1,nil)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		local g2=Duel.SelectMatchingCard(tp,s.ovfilter2,tp,LOCATION_DECK,0,1,1,nil)
		g1:Merge(g2)
		if #g1>0 then
			Duel.Overlay(c,g1)
		end
		Duel.RegisterFlagEffect(tp,id+20000,RESET_PHASE+PHASE_END,0,1)
	end
end

