--无底沼的落穴
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o*1)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.operation2)
	c:RegisterEffect(e2)
end
function s.filter1(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup()
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter1(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.filter1,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.filter1,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,tp)
end
function s.filter4(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup() and c:IsAttack(0) and c:IsFaceup()
end
function s.filter6(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup() and c:IsAttack(0)
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local re2=Effect.CreateEffect(c)
		re2:SetType(EFFECT_TYPE_SINGLE)
		re2:SetCode(EFFECT_UPDATE_ATTACK)
		re2:SetValue(-2000)
		re2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(re2)
	end
	local ops,opv={},{}
	ops[#ops+1]=aux.Stringid(id,2) opv[#opv+1]=1
	ops[#ops+1]=aux.Stringid(id,3) opv[#opv+1]=2
	ops[#ops+1]=aux.Stringid(id,4) opv[#opv+1]=3
	if #ops>0 then
		local sel=opv[Duel.SelectOption(tp,table.unpack(ops))+1]
		if sel==1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
			local g3=Duel.SelectMatchingCard(tp,s.filter4,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,tp)
			for rc in aux.Next(g3) do
				if rc:IsFaceup() then
					local re5=Effect.CreateEffect(c)
					re5:SetType(EFFECT_TYPE_SINGLE)
					re5:SetCode(EFFECT_DISABLE)
					re5:SetReset(RESET_EVENT+RESETS_STANDARD)
					rc:RegisterEffect(re5)
				end
			end
		elseif sel==2 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
			local vA=Duel.SelectMatchingCard(tp,s.filter6,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,tp)
			s.v_A=vA vA:KeepAlive()
			local r7=0
			if #vA>0 then
				r7=Duel.ChangePosition(vA,POS_FACEDOWN_DEFENSE)
			end
				-- 不能把表示形式变更：对刚才实际变成里侧的卡登记，去掉积木默认的表侧筛选
				local og=Duel.GetOperatedGroup()
				local sc=og:GetFirst()
				while sc do
					if sc:IsLocation(LOCATION_MZONE) and sc:IsFacedown() then
						local e1=Effect.CreateEffect(e:GetHandler())
						e1:SetType(EFFECT_TYPE_SINGLE)
						e1:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
						e1:SetReset(RESET_EVENT+RESETS_STANDARD)
						sc:RegisterEffect(e1)
					end
					sc=og:GetNext()
				end
		elseif sel==3 then
		end
	end
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.filter8(c,e,tp)
	return c:IsSetCard(0xa06) and c:IsType((TYPE_SPELL|TYPE_TRAP)) and c:IsSSetable()
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter8,tp,LOCATION_DECK,0,1,nil,e,tp) end
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g9=Duel.SelectMatchingCard(tp,s.filter8,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local r10=0
	if #g9>0 then
		r10=Duel.SSet(tp,g9)
	end
end
