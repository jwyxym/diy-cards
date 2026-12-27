--狩猎者的突袭
local s,id,o=GetID()
function s.initial_effect(c)
	--对方回合从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_QP_ACT_IN_NTPHAND)
	e0:SetCondition(s.ntcon)
	c:RegisterEffect(e0)
	--①：把自己手卡1张「獠狩群集」怪兽给对方展示才能发动。从卡组把1只等级4以下的、和展示的怪兽卡名不同的「獠狩群集」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
	--②：自己场上的6星以上兽族·战士族怪兽被破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(s.rptg)
	e2:SetValue(s.rpval)
	e2:SetOperation(s.rpop)
	c:RegisterEffect(e2)
end
function s.eqfilter(c)
	return c:GetEquipTarget()~=nil and c:IsAbleToRemoveAsCost()
end
function s.ntcon(e)
	local c=e:GetHandler()
	local tp=c:GetControler()
	return c:IsLocation(LOCATION_HAND) and Duel.GetTurnPlayer()~=tp
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
function s.revfilter(c)
	return c:IsSetCard(0x221) and c:IsType(TYPE_MONSTER)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local nt=(c:IsStatus(STATUS_ACT_FROM_HAND) or c:IsLocation(LOCATION_HAND))
		and Duel.GetTurnPlayer()~=tp
	if chk==0 then
		if not Duel.IsExistingMatchingCard(s.revfilter,tp,LOCATION_HAND,0,1,nil) then return false end
		if nt then
			return Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		end
		return true
	end
	if nt then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()<=0 then return end
		Duel.Remove(g,POS_FACEUP,REASON_COST)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local rg=Duel.SelectMatchingCard(tp,s.revfilter,tp,LOCATION_HAND,0,1,1,nil)
	if rg:GetCount()<=0 then return end
	Duel.ConfirmCards(1-tp,rg)
	e:SetLabel(rg:GetFirst():GetCode())
end
function s.spfilter(c,e,tp,code)
	return c:IsSetCard(0x221) and c:IsType(TYPE_MONSTER) and c:GetLevel()<=4
		and c:GetCode()~=code
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local code=e:GetLabel()
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,code)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local code=e:GetLabel()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,code)
		if g:GetCount()>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
	end
	--对方回合从手卡发动的场合，这场决斗中不能把装备魔法卡发动
	if Duel.GetChainInfo(0,CHAININFO_TRIGGERING_LOCATION)==LOCATION_HAND
		and Duel.GetTurnPlayer()~=tp then
		local c=e:GetHandler()
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_ACTIVATE)
		e1:SetTargetRange(1,0)
		e1:SetValue(s.eqlimit)
		Duel.RegisterEffect(e1,tp)
	end
end
--只限制装备魔法「卡」的发动，不影响效果的发动，也不影响把卡当作装备
function s.eqlimit(e,re,rp)
	if not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	local h=re:GetHandler()
	return h~=nil and h:IsType(TYPE_SPELL) and h:IsType(TYPE_EQUIP)
end
function s.rpfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsType(TYPE_MONSTER)
		and c:GetLevel()>=6 and (c:IsRace(RACE_BEAST) or c:IsRace(RACE_WARRIOR))
		and c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
function s.rptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return e:GetHandler():IsAbleToRemove()
			and eg:IsExists(s.rpfilter,1,nil,tp)
	end
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function s.rpval(e,c)
	return s.rpfilter(c,e:GetHandlerPlayer())
end
function s.rpop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
end
