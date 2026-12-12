--暴食的零嘴
local s,id=GetID()
local COUNTER_EARTH=0xa34
function s.initial_effect(c)
	aux.AddCodeList(c,65200400)
	--① 选择以下1个效果（每个效果1回合各1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
	--② 自己的拉拉从除外状态特殊召唤的场合：墓地的这张卡回到手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id*10+3)
	e2:SetCondition(s.retcon)
	e2:SetTarget(s.rettg)
	e2:SetOperation(s.retop)
	c:RegisterEffect(e2)
end
--①
function s.dfilter(c)
	return c:IsCode(65200455)
end
function s.b1ok(tp)
	return Duel.GetFlagEffect(tp,id*10+1)==0
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.dfilter,tp,LOCATION_DECK,0,1,nil)
end
function s.b2ok(tp)
	return Duel.GetFlagEffect(tp,id*10+2)==0
		and Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=2
		and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=s.b1ok(tp)
	local b2=s.b2ok(tp)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
	elseif b1 then
		Duel.SelectOption(tp,aux.Stringid(id,0))
	else
		op=1
		Duel.SelectOption(tp,aux.Stringid(id,1))
	end
	e:SetLabel(op)
	if op==1 then
		Duel.RemoveCounter(tp,1,0,COUNTER_EARTH,2,REASON_COST)
	end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local op=e:GetLabel()
	if op==0 then
		if chk==0 then
			return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
				and Duel.IsExistingMatchingCard(s.dfilter,tp,LOCATION_DECK,0,1,nil)
		end
	else
		if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) end
		if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==0 then
		local g=Duel.SelectMatchingCard(tp,s.dfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			local tc=g:GetFirst()
			if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
				tc:AddCounter(COUNTER_EARTH,4)
			end
		end
		Duel.ShuffleDeck(tp)
		Duel.RegisterFlagEffect(tp,id*10+1,RESET_PHASE+PHASE_END,0,1)
	else
		local tc=Duel.GetFirstTarget()
		if tc and tc:IsRelateToEffect(e) then
			Duel.Destroy(tc,REASON_EFFECT)
		end
		Duel.RegisterFlagEffect(tp,id*10+2,RESET_PHASE+PHASE_END,0,1)
	end
end
--②
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.retfilter,1,nil,tp)
end
function s.retfilter(c,tp)
	return c:IsCode(65200400) and c:GetControler()==tp and c:IsPreviousLocation(LOCATION_REMOVED)
end
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsAbleToHand() then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
