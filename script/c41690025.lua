--命契之丝·编织命运的丝线
local s,id,o=GetID()
function s.initial_effect(c)
	--① 丢弃1张手卡，从卡组·墓地将1只「命契之丝」怪兽特殊召唤并装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(3,id+1000)
	e1:SetCost(s.discost)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	--② 这张卡在墓地的场合，将包含这张卡的3张「命契之丝」卡除外
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+2000)
	e2:SetCost(s.rfcost)
	e2:SetTarget(s.rftg)
	e2:SetOperation(s.rfop)
	c:RegisterEffect(e2)
end
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
--控制者视角的纵列：主要怪兽区0~4，EX区5→1、6→3
function s.localcol(tc)
	local seq=tc:GetSequence()
	if seq>=0 and seq<=4 then return seq end
	if seq==5 then return 1 end
	if seq==6 then return 3 end
	return -1
end
--通用：向左侧相邻纵列移动，不能移动则破坏
function s.mvleft(tc)
	local cp=tc:GetControler()
	local seq=s.localcol(tc)-1
	if seq>=0 and seq<=4 and Duel.CheckLocation(cp,LOCATION_MZONE,seq) then
		Duel.MoveSequence(tc,seq)
	else
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
--通用：向右侧相邻纵列移动，不能移动则破坏
function s.mvright(tc)
	local cp=tc:GetControler()
	local seq=s.localcol(tc)+1
	if seq>=0 and seq<=4 and Duel.CheckLocation(cp,LOCATION_MZONE,seq) then
		Duel.MoveSequence(tc,seq)
	else
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
--通用：舞羽①（回到卡组·额外卡组，原持有者从额外卡组将同名卡在额外怪兽区域特殊召唤）
function s.op_wy(tc,tp,e)
	local op=tc:GetOwner()
	local code=tc:GetCode()
	if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
	if not tc:IsLocation(LOCATION_EXTRA) then return end
	local zone=0
	if Duel.CheckLocation(op,LOCATION_MZONE,5) then zone=zone+0x20 end
	if Duel.CheckLocation(op,LOCATION_MZONE,6) then zone=zone+0x40 end
	if zone==0 then return end
	if not Duel.IsExistingMatchingCard(s.emzfilter,op,LOCATION_EXTRA,0,1,nil,e,op,code) then return end
	if not Duel.SelectYesNo(op,aux.Stringid(id,5)) then return end
	Duel.Hint(HINT_SELECTMSG,op,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(op,s.emzfilter,op,LOCATION_EXTRA,0,1,1,nil,e,op,code)
	if g:GetCount()>0 then Duel.SpecialSummon(g,0,op,op,false,false,POS_FACEUP,zone) end
end
function s.emzfilter(c,e,tp,code)
	return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
--应召①：向同一纵列的主要怪兽区域移动，不能移动则回到手卡
function s.mvsame(tc)
	local cp=tc:GetControler()
	local function tohand()
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-cp,tc) end
	end
	if tc:GetSequence()<5 then
		tohand()
		return
	end
	local col=s.localcol(tc)
	if col>=0 and col<=4 and Duel.CheckLocation(cp,LOCATION_MZONE,col) then
		Duel.MoveSequence(tc,col)
	else
		tohand()
	end
end
--让「命契之丝」连接怪兽的①效果适用
function s.lkfilter(c)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_LINK) and c:IsFaceup()
end
function s.copyop(tp,e)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local lk=Duel.SelectMatchingCard(tp,s.lkfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	if not lk then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local tg=Duel.SelectMatchingCard(tp,Card.IsLocation,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,LOCATION_MZONE):GetFirst()
	if not tg then return end
	local cid=lk:GetCode()
	if cid==41690010 then
		s.mvsame(tg)
	elseif cid==41690020 then
		s.mvleft(tg)
	elseif cid==41690030 then
		s.op_wy(tg,tp,e)
	elseif cid==41690040 then
		s.mvright(tg)
	end
end
--授予：双方回合1次，让「命契之丝」连接怪兽的①效果适用
function s.copygrant(tc,ec)
	if tc:GetFlagEffect(id+1000)>0 then return end
	local e=Effect.CreateEffect(tc)
	e:SetDescription(aux.Stringid(id,1))
	e:SetType(EFFECT_TYPE_QUICK_O)
	e:SetCode(EVENT_FREE_CHAIN)
	e:SetRange(LOCATION_MZONE)
	e:SetCountLimit(1)
	e:SetCondition(s.gccon)
	e:SetTarget(s.gctg)
	e:SetOperation(s.gcop)
	e:SetLabelObject(ec)
	e:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e)
	tc:RegisterFlagEffect(id+1000,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,1))
end
function s.gccon(e)
	local ec=e:GetLabelObject()
	return ec~=nil and ec:IsLocation(LOCATION_SZONE) and ec:GetEquipTarget()==e:GetHandler()
end
function s.gctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.lkfilter,tp,LOCATION_MZONE,0,1,nil)
			and Duel.IsExistingMatchingCard(Card.IsLocation,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,LOCATION_MZONE)
	end
end
function s.gcop(e,tp,eg,ep,ev,re,r,rp)
	s.copyop(tp,e)
end
--①
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,c) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,c)
end
function s.eqfilter(c,e,tp)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	local fromgrave=tc:IsLocation(LOCATION_GRAVE)
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	if not c:IsRelateToEffect(e) then return end
	Duel.Equip(tp,c,tc,true)
	local el=Effect.CreateEffect(c)
	el:SetType(EFFECT_TYPE_SINGLE)
	el:SetCode(EFFECT_EQUIP_LIMIT)
	el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	el:SetValue(s.eqlimit)
	el:SetLabelObject(tc)
	el:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(el)
	if fromgrave then s.copygrant(tc,c) end
end
--②
function s.rffilter(c)
	return c:IsSetCard(0xe9c) and c:IsAbleToRemoveAsCost()
end
function s.rfcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsAbleToRemoveAsCost()
			and Duel.IsExistingMatchingCard(s.rffilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,2,c)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.rffilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,2,2,c)
	g:AddCard(c)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.gfilter(c)
	return c:IsSetCard(0xe9c) and c:IsType(TYPE_MONSTER)
end
function s.rftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.gfilter,tp,LOCATION_MZONE,0,1,nil) end
end
--授予：双方回合1次，这张卡向自己的主要怪兽区域移动
function s.canmove(tp,c)
	local seq=c:GetSequence()
	for i=0,4 do
		if i~=seq and Duel.CheckLocation(tp,LOCATION_MZONE,i) then return true end
	end
	return false
end
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.canmove(tp,e:GetHandler()) end
end
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_MZONE) then return end
	local cp=c:GetControler()
	if not s.canmove(cp,c) then return end
	local flag=0xff
	for i=0,4 do
		if i~=c:GetSequence() and Duel.CheckLocation(cp,LOCATION_MZONE,i) then
			flag=bit.bxor(flag,bit.lshift(1,i))
		end
	end
	Duel.Hint(HINT_SELECTMSG,cp,HINTMSG_TOZONE)
	local sel=Duel.SelectDisableField(cp,1,LOCATION_MZONE,0,flag)
	if sel==0 then return end
	local v=sel
	local nseq=0
	while v>1 do v=math.floor(v/2); nseq=nseq+1 end
	if nseq>4 then return end
	if not Duel.CheckLocation(cp,LOCATION_MZONE,nseq) then return end
	Duel.MoveSequence(c,nseq)
end
function s.rfop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.gfilter,tp,LOCATION_MZONE,0,nil)
	local tc=g:GetFirst()
	while tc do
		if tc:GetFlagEffect(id+2000)==0 then
			local e1=Effect.CreateEffect(tc)
			e1:SetDescription(aux.Stringid(id,3))
			e1:SetType(EFFECT_TYPE_QUICK_O)
			e1:SetCode(EVENT_FREE_CHAIN)
			e1:SetRange(LOCATION_MZONE)
			e1:SetCountLimit(1)
			e1:SetTarget(s.mvtg)
			e1:SetOperation(s.mvop)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			tc:RegisterFlagEffect(id+2000,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))
		end
		tc=g:GetNext()
	end
end
