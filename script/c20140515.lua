local s,id,o=GetID()
s.has_text_type=TYPE_SPIRIT
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.FALSE)
	c:RegisterEffect(e0)
	local et=Effect.CreateEffect(c)
	et:SetType(EFFECT_TYPE_SINGLE)
	et:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	et:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
	et:SetTargetRange(LOCATION_HAND,0)
	et:SetTarget(s.tributefilter)
	et:SetValue(POS_FACEUP_ATTACK)
	c:RegisterEffect(et)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_FLIP)
	c:RegisterEffect(e1b)
	s.monolyn_summon_effect=e1
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	aux.EnableSpiritReturn(c,EVENT_SUMMON_SUCCESS,EVENT_FLIP)
end
function s.tributefilter(e,c)
	return c~=e:GetHandler() and c:IsType(TYPE_SPIRIT) and c:IsLocation(LOCATION_HAND)
end
function s.tgfilter(c)
	return c:IsFaceup() and c:GetOriginalCode()~=id
end
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,0,0)
end
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
	local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil):GetFirst()
	if not tc then return end
	Duel.HintSelection(Group.FromCards(tc))
	local c=e:GetHandler()
	local can_disable=tc:IsCanBeDisabledByEffect(e,false)
	local effs={}
	if tc:IsType(TYPE_SPIRIT) and can_disable and aux.NegateMonsterFilter(tc) then
		effs=s.collect_effects(tc,e,tp,eg,ep,ev,re,r,rp)
	end
	if can_disable then Duel.NegateRelatedChain(tc,RESET_TURN_SET) end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DISABLE_EFFECT)
	e2:SetValue(RESET_TURN_SET)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_SET_ATTACK_FINAL)
	e3:SetValue(0)
	e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e3)
	if #effs>0 and c:IsLocation(LOCATION_MZONE) and c:IsFaceup()
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		local ef
		if #effs==1 then
			ef=effs[1]
		else
			local opts={}
			for i,x in ipairs(effs) do
				local d=x.description
				if d and d~=0 then opts[i]=d
				else opts[i]=aux.Stringid(id,1+math.min(i,6)) end
			end
			local idx=Duel.SelectOption(tp,table.unpack(opts))+1
			ef=effs[idx]
		end
		s.apply_effect(ef,e,tp,eg,ep,ev,re,r,rp)
	end
end
function s.collect_effects(tc,e,tp,eg,ep,ev,re,r,rp)
	local old=Card.RegisterEffect
	local cap={}
	Card.RegisterEffect=function(card,eff)
		old(card,eff)
		if card==tc then cap[#cap+1]=eff end
	end
	local ok=pcall(function() tc:CopyEffect(tc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD,1) end)
	local has_std_return=false
	if ok and tc:IsType(TYPE_SPIRIT) then
		local init={}
		for i=1,#cap do init[i]=cap[i] end
		for _,te in ipairs(init) do
			if te:GetOperation()==aux.SpiritReturnReg then
				has_std_return=true
				break
			end
		end
		if not has_std_return then
			local called={}
			for _,te in ipairs(init) do
				local op=te:GetOperation()
				local code=te:GetCode()
				if op and not called[op] and te:IsHasType(EFFECT_TYPE_CONTINUOUS)
					and (code==EVENT_SUMMON_SUCCESS or code==EVENT_FLIP or code==EVENT_SPSUMMON_SUCCESS or code==EVENT_FLIP_SUMMON_SUCCESS) then
					called[op]=true
					pcall(op,te,tp,eg,ep,ev,re,r,rp)
				end
			end
		end
	end
	Card.RegisterEffect=old
	local res={}
	if ok then
		for _,te in ipairs(cap) do
			if te:GetOperation() and te:IsHasType(EFFECT_TYPE_IGNITION+EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_TRIGGER_F
				+EFFECT_TYPE_QUICK_O+EFFECT_TYPE_QUICK_F+EFFECT_TYPE_FLIP) then
				local meta={
					target=te:GetTarget(),
					operation=te:GetOperation(),
					description=te:GetDescription(),
					property=te:GetProperty(),
					label=te:GetLabel(),
					label_object=te:GetLabelObject()
				}
				if s.can_apply(meta,e,tp,eg,ep,ev,re,r,rp) and not s.has_same_effect(res,meta) then
					res[#res+1]=meta
				end
			end
			te:Reset()
		end
	else
		for _,te in ipairs(cap) do te:Reset() end
	end
	-- 标准灵魂怪兽回手（Auxiliary.SpiritReturnReg）在召唤/反转时才动态注册，
	-- 用上面的操作调用不足以直接得到可复制的 metadata；只在目标确实使用该标准
	-- 回手逻辑时补一个按 Auxiliary.SpiritReturn* 定义的版本。
	if ok and tc:IsType(TYPE_SPIRIT) and has_std_return
		and not tc:IsHasEffect(EFFECT_SPIRIT_DONOT_RETURN) then
		local optional=tc:IsHasEffect(EFFECT_SPIRIT_MAYNOT_RETURN)
		local meta={
			target=optional and aux.SpiritReturnTargetOptional or aux.SpiritReturnTargetForced,
			operation=aux.SpiritReturnOperation,
			description=1104,
			property=0,
			label=nil,
			label_object=nil
		}
		if s.can_apply(meta,e,tp,eg,ep,ev,re,r,rp) and not s.has_same_effect(res,meta) then
			res[#res+1]=meta
		end
	end
	return res
end
function s.can_apply(meta,e,tp,eg,ep,ev,re,r,rp)
	local prop=e:GetProperty()
	local lab,labo=e:GetLabel(),e:GetLabelObject()
	local ck=e:IsCostChecked()
	e:SetProperty(meta.property)
	e:SetLabel(meta.label)
	e:SetLabelObject(meta.label_object)
	e:SetCostCheck(true)
	local ok=(not meta.target) or meta.target(e,tp,eg,ep,ev,re,r,rp,0)
	e:SetProperty(prop)
	e:SetLabel(lab)
	e:SetLabelObject(labo)
	e:SetCostCheck(ck)
	return ok
end
function s.has_same_effect(res,meta)
	for _,ef in ipairs(res) do
		if ef.target==meta.target and ef.operation==meta.operation
			and ef.description==meta.description then
			return true
		end
	end
	return false
end
function s.apply_effect(meta,e,tp,eg,ep,ev,re,r,rp)
	if not meta.operation then return end
	local prop=e:GetProperty()
	local lab,labo=e:GetLabel(),e:GetLabelObject()
	local ck=e:IsCostChecked()
	e:SetProperty(meta.property)
	e:SetLabel(meta.label)
	e:SetLabelObject(meta.label_object)
	e:SetCostCheck(true)
	if meta.target and not meta.target(e,tp,eg,ep,ev,re,r,rp,0) then
		e:SetProperty(prop)
		e:SetLabel(lab)
		e:SetLabelObject(labo)
		e:SetCostCheck(ck)
		return
	end
	Duel.BreakEffect()
	if meta.target then meta.target(e,tp,eg,ep,ev,re,r,rp,1) end
	meta.operation(e,tp,eg,ep,ev,re,r,rp)
	e:SetProperty(prop)
	e:SetLabel(lab)
	e:SetLabelObject(labo)
	e:SetCostCheck(ck)
end
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
