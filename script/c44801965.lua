--加州梦
local s,id,o=GetID()
local WIN_REASON_CALIFORNIA_DREAM=0x10
function s.initial_effect(c)
	--① 最左侧怪兽移到最右侧空位，再向相邻怪兽区域移动，之后本回合满足条件即胜利
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
end
--自己的最左侧的主要怪兽区域（seq 0）的怪兽
function s.tgfilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:GetSequence()==0
end
--没有使用的主要怪兽区域的最右侧
function s.freezone(tp)
	for i=4,0,-1 do
		if Duel.CheckLocation(tp,LOCATION_MZONE,i) then return i end
	end
	return nil
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc,tp) end
	if chk==0 then
		return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil,tp)
			and s.freezone(tp)~=nil
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
end
--本回合胜利光环：作为对象的怪兽所在区及其左侧的主要怪兽区域上
--存在等级比那只怪兽高1星、高2星、高9星的怪兽
function s.zonefilter(c,seq)
	return c:GetSequence()<=seq
end
function s.wincheck(tp,tc)
	if not tc or not tc:IsLocation(LOCATION_MZONE) or not tc:IsControler(tp) then return false end
	local seq=tc:GetSequence()
	if seq>4 then return false end
	local lv=tc:GetLevel()
	if lv<=0 then return false end
	local g=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_MZONE,0,nil,TYPE_MONSTER)
	local sg=g:Filter(s.zonefilter,nil,seq)
	return sg:IsExists(Card.IsLevel,1,nil,lv+1)
		and sg:IsExists(Card.IsLevel,1,nil,lv+2)
		and sg:IsExists(Card.IsLevel,1,nil,lv+9)
end
function s.wwin(tp,tc)
	if not s.wincheck(tp,tc) then return false end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Win(tp,WIN_REASON_CALIFORNIA_DREAM)
	return true
end
function s.acon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetLabel()==0 and s.wincheck(tp,e:GetLabelObject())
end
function s.aop(e,tp,eg,ep,ev,re,r,rp)
	if s.wwin(tp,e:GetLabelObject()) then e:SetLabel(1) end
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or not tc:IsLocation(LOCATION_MZONE) then return end
	--向没有使用的主要怪兽区域的最右侧移动
	local z=s.freezone(tp)
	if not z then return end
	Duel.MoveSequence(tc,z)
	if not tc:IsLocation(LOCATION_MZONE) then return end
	--那之后：向那个相邻的怪兽区域移动（自己选左/右）
	local cur=tc:GetSequence()
	local l=(cur-1>=0) and Duel.CheckLocation(tp,LOCATION_MZONE,cur-1)
	local r=(cur+1<=4) and Duel.CheckLocation(tp,LOCATION_MZONE,cur+1)
	if l and r then
		local opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
		if opt==0 then Duel.MoveSequence(tc,cur-1) else Duel.MoveSequence(tc,cur+1) end
	elseif l then
		Duel.MoveSequence(tc,cur-1)
	elseif r then
		Duel.MoveSequence(tc,cur+1)
	end
	if not tc:IsLocation(LOCATION_MZONE) then return end
	--本回合内满足即立即胜利的离场仍适用光环（玩家级，回合结束重置）
	local codes={EVENT_CHAIN_SOLVED,EVENT_CHAIN_END,EVENT_MOVE,EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS,EVENT_FLIP,EVENT_CHANGE_POSITION}
	for i,code in ipairs(codes) do
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(code)
		e2:SetLabelObject(tc)
		e2:SetLabel(0)
		e2:SetCondition(s.acon)
		e2:SetOperation(s.aop)
		e2:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e2,tp)
	end
	--结算完成时立即检查一次
	s.wwin(tp,tc)
end
