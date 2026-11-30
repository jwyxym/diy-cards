--龙洄的灾临
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41670000)
	--这张卡也能除外手卡1只炎属性怪兽或者仪式魔法，在盖放的回合发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	c:RegisterEffect(e0)
	--①：以场上1只表侧表示怪兽为对象才能发动。自己回复那只怪兽攻击力的基本分。除外卡发动的场合，可以再将那只怪兽除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_RECOVER+CATEGORY_REMOVE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
	--②：额外卡组有怪兽特殊召唤的场合，将墓地的这张卡除外才能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.spcon)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
--========== 发动追加：除外手卡1只炎属性怪兽或仪式魔法 ==========
function s.cfilter(c)
	if not c:IsAbleToRemove() then return false end
	return (c:IsAttribute(ATTRIBUTE_FIRE) and c:IsType(TYPE_MONSTER))
		or (c:IsType(TYPE_SPELL) and c:IsType(TYPE_RITUAL))
end
--========== ① 回复·除外 ==========
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local force=e:GetHandler():IsStatus(STATUS_SET_TURN)
	if chk==0 then
		--盖放的回合发动时，手卡必须有可除外的卡
		return (not force) or Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil)
	end
	e:SetLabel(0)
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_HAND,0,nil)
	if g:GetCount()==0 then return end
	--盖放的回合发动时必须除外1张；其余场合先确认是否支付追加代价
	if not force and not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local rg=g:Select(tp,1,1,nil)
	if rg:GetCount()>0 and Duel.Remove(rg,POS_FACEUP,REASON_COST)>0 then
		e:SetLabel(1)
	end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	if chk==0 then
		return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local bonus=e:GetLabel()==1
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	local atk=tc:GetAttack()
	if atk>0 then
		Duel.Recover(tp,atk,REASON_EFFECT)
	end
	--除外卡发动的场合：可以再将那只怪兽除外
	if not bonus then return end
	if not tc:IsRelateToEffect(e) or not tc:IsAbleToRemove() then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
end
--========== ② 墓地·特殊召唤 ==========
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.exfilter,1,nil)
end
function s.exfilter(c)
	return c:IsSummonLocation(LOCATION_EXTRA)
end
--这张卡除外是发动cost
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemove() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.mfilter(c,e,tp)
	return c:IsSetCard(0xe9b) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.dfilter(c,atk)
	return c:IsFaceup() and c:GetAttack()<atk
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return e:GetHandler():IsAbleToRemove()
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.mfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local mg=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
	if mg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=mg:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	--对方场上1张魔法·陷阱卡破坏
	local sg=Duel.GetMatchingGroup(nil,tp,0,LOCATION_SZONE,nil)
	if sg:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=sg:Select(tp,1,1,nil)
		Duel.Destroy(dg,REASON_EFFECT)
	end
	--炎属性：再破坏对方攻击力低于那只怪兽的怪兽
	if tc:IsLocation(LOCATION_MZONE) and tc:IsAttribute(ATTRIBUTE_FIRE) then
		local og=Duel.GetMatchingGroup(s.dfilter,tp,0,LOCATION_MZONE,nil,tc:GetAttack())
		if og:GetCount()>0 then
			Duel.Destroy(og,REASON_EFFECT)
		end
	end
end
