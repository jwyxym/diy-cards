--凛音の理
local s,id,o=GetID()
--给人观看的怪兽：属性 -> 卡号
local rcode={}
local ATTS={ATTRIBUTE_FIRE,ATTRIBUTE_WATER,ATTRIBUTE_WIND,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK}
function s.initial_effect(c)
	--发动时：这个回合自己不是「TOGENASHI TOGEARI」怪兽不能特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetTarget(s.actarget)
	e0:SetOperation(s.acoperation)
	c:RegisterEffect(e0)
	--①一速：宣言「ガールズバンドクライ」，各属性1只给人观看并从卡组加入怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	--②自己没有手卡数量限制
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_HAND_LIMIT)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(1,0)
	e2:SetValue(100)
	c:RegisterEffect(e2)
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
function s.counterfilter(c)
	return c:IsSetCard(0xb15) and c:IsType(TYPE_MONSTER)
end
local chosen={}
function s.attfilter(c,att)
	return c:IsType(TYPE_MONSTER) and bit.band(c:GetAttribute(),att)~=0 and not chosen[c:GetCode()]
end
--手卡是否有炎·水·风·光·暗各1只
function s.hasattr(tp)
	local mg=Duel.GetMatchingGroup(nil,tp,LOCATION_HAND,0,nil)
	for _,att in ipairs(ATTS) do
		local found=false
		local tc=mg:GetFirst()
		while tc do
			if tc:IsType(TYPE_MONSTER) and bit.band(tc:GetAttribute(),att)~=0 then
				found=true
				break
			end
			tc=mg:GetNext()
		end
		if not found then return false end
	end
	return true
end
--发动时的誓约检查
function s.actarget(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not (c:IsSetCard(0xb15) and c:IsType(TYPE_MONSTER))
end
function s.acoperation(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.hasattr(tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
--和给人观看的怪兽属性相同、卡名不同的「TOGENASHI TOGEARI」怪兽
function s.thfilter(c)
	if not c:IsSetCard(0xb15) or not c:IsType(TYPE_MONSTER) or not c:IsAbleToHand() then return false end
	local code=rcode[c:GetAttribute()]
	return code~=nil and code~=c:GetCode()
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	if not s.hasattr(tp) then return end
	rcode={}
	chosen={}
	local sg=Group.CreateGroup()
	for _,att in ipairs(ATTS) do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local g=Duel.SelectMatchingCard(tp,s.attfilter,tp,LOCATION_HAND,0,1,1,nil,att)
		local rc=g:GetFirst()
		if not rc then return end
		chosen[rc:GetCode()]=true
		rcode[att]=rc:GetCode()
		sg:AddCard(rc)
	end
	Duel.ConfirmCards(1-tp,sg)
	Duel.ShuffleHand(tp)
	local cand=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	if cand:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,5,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
