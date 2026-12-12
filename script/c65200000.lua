--巴别隆城
local s,id=GetID()
local COUNTER_EARTH=0xa34
function s.initial_effect(c)
	--① 发动时：从卡组把1只「安纳提玛」怪兽加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--② 结束阶段：当前回合玩家选1个未选过的效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.endcon)
	e2:SetTarget(s.endtg)
	e2:SetOperation(s.endop)
	c:RegisterEffect(e2)
	--③ 保护：市长 / 安纳提玛 怪兽各1回合1次不被战斗·效果破坏
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_FZONE)
	e3:SetOperation(s.reg)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e5)
end
function s.antima(c)
	return c:IsSetCard(0x33a) or c:IsCode(65200400) or c:IsCode(65200405) or c:IsCode(65200410)
end
function s.thfilter(c)
	return s.antima(c) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end	-- 检索是「可以」，不能因为它卡住整张卡的发动
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
	s.reg(e,tp)
end
--②
function s.usedcount(c)
	return c:GetFlagEffect(id+1)+c:GetFlagEffect(id+2)+c:GetFlagEffect(id+3)
end
function s.endcon(e,tp,eg,ep,ev,re,r,rp)
	return s.usedcount(e:GetHandler())<3
end
function s.endtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	local chooser=Duel.GetTurnPlayer()
	local ops={}
	local descs={}
	for i=1,3 do
		if c:GetFlagEffect(id+i)==0 then
			ops[#ops+1]=i
			descs[#descs+1]=aux.Stringid(id,i)
		end
	end
	local idx=Duel.SelectOption(chooser,table.unpack(descs))
	e:SetLabel(ops[idx+1])
end
function s.endop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	local chooser=Duel.GetTurnPlayer()
	if op==1 then
		local g=Duel.GetMatchingGroup(aux.TRUE,chooser,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if #g>0 then
			Duel.Hint(HINT_SELECTMSG,chooser,HINTMSG_DESTROY)
			local sg=g:Select(chooser,1,1,nil)
			if #sg>0 then Duel.Destroy(sg,REASON_EFFECT) end
		end
	elseif op==2 then
		if Duel.GetLocationCount(chooser,LOCATION_MZONE)>0 then
			local g=Duel.GetMatchingGroup(s.gvfilter,chooser,LOCATION_GRAVE,0,nil,e,chooser)
			if #g>0 then
				Duel.Hint(HINT_SELECTMSG,chooser,HINTMSG_SPSUMMON)
				local sg=g:Select(chooser,1,1,nil)
				if #sg>0 then Duel.SpecialSummon(sg,0,chooser,chooser,false,false,POS_FACEUP) end
			end
		end
	elseif op==3 then
		Duel.Draw(chooser,1,REASON_EFFECT)
	end
	c:RegisterFlagEffect(id+op,RESET_EVENT+RESETS_STANDARD,0,1)
end
function s.gvfilter(c,e,tp)
	return s.antima(c) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
--③
function s.pfilter(c)
	return c:IsFaceup() and (c:IsCode(65201000) or s.antima(c))
end
function s.reg(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return end
	local g=Duel.GetMatchingGroup(s.pfilter,tp,LOCATION_MZONE,0,nil)
	for tc in aux.Next(g) do
		if tc:GetFlagEffect(id)==0 then
			tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCountLimit(1)
			e1:SetValue(1)
			e1:SetCondition(s.hasfield)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
function s.hasfield(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsEnvironment(id)
end
