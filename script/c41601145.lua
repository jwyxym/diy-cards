--棠姊乐戏的花庭
local s,id,o=GetID()
local SET_TANGZI=0xe94
function s.initial_effect(c)
	--①：这张卡发动时的效果处理：检索「棠姊」，那之后可以丢1张手卡特召衍生物
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.actop)
	c:RegisterEffect(e1)
	--②：对方的魔法·陷阱卡发动的效果的处理时，可以让那个效果变成「对方场上的卡全部破坏」
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.chcon)
	e2:SetOperation(s.chop)
	c:RegisterEffect(e2)
	--③：「棠姊」怪兽的战斗对自己发生的战斗伤害变为0
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCode(EVENT_PRE_BATTLE_DAMAGE)
	e3:SetCondition(s.damcon)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
	--③：「棠姊」卡的②效果适用给与对方900伤害
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCode(EVENT_CUSTOM+41601145)
	e4:SetCondition(s.burncon)
	e4:SetOperation(s.burnop)
	c:RegisterEffect(e4)
end
--①
function s.thfilter(c)
	return c:IsSetCard(SET_TANGZI) and c:IsAbleToHand()
end
function s.actop(e,tp,eg,ep,ev,re,r,rp)
	--从卡组把1张「棠姊」加入手卡
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local tg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if tg:GetCount()>0 then
			Duel.SendtoHand(tg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,tg)
		end
	end
	--那之后：可以丢弃1张手卡，在自己场上把1只「棠姊衍生物」特殊召唤
	if not Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local hg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil)
	if hg:GetCount()==0 then return end
	if Duel.SendtoGrave(hg,REASON_EFFECT+REASON_DISCARD)==0 then return end
	Duel.BreakEffect()
	local tok=Duel.CreateToken(tp,41601150)
	if not tok then return end
	Duel.SpecialSummon(tok,0,tp,tp,false,false,POS_FACEUP)
end
--②
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re then return false end
	if not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return false end
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return loc~=nil and (loc&LOCATION_ONFIELD)~=0
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	Duel.ChangeTargetCard(ev,Group.CreateGroup())
	--以场地控制者为基准，这里的「对方」就是场地控制者自身
	local p=e:GetHandler():GetControler()
	Duel.ChangeChainOperation(ev,function(ce,ctp,ceg,cep,cev,cre,crp)
		local dg=Duel.GetMatchingGroup(aux.TRUE,p,LOCATION_ONFIELD,0,nil)
		if dg:GetCount()>0 then
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end)
end
--③ 战斗伤害为0
function s.tzmon(c,tp)
	return c and c:IsControler(tp) and c:IsFaceup() and c:IsSetCard(SET_TANGZI) and c:IsType(TYPE_MONSTER)
end
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	if ep~=tp or ev<=0 then return false end
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	return s.tzmon(a,tp) or s.tzmon(d,tp)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	Duel.ChangeBattleDamage(tp,0)
end
--③ ②效果适用：给与对方900伤害
function s.burncon(e,tp,eg,ep,ev,re,r,rp)
	return rp==tp
end
function s.burnop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Damage(1-tp,900,REASON_EFFECT)
end
