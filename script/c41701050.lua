-- 伏畜之斩服·豫秧
local s,id,o=GetID()
local SET_FUCHIKU=0xe9e

function s.initial_effect(c)
	-- ① 展示手卡的这张卡和1只「伏畜」怪兽特殊召唤并复制③
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ② 对方魔法卡效果发动时无效并除外
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
	-- ③ 对方怪兽攻击力下降1200
	s.reg_e3(c)
end

-- ③
function s.reg_e3(c)
	if c:GetFlagEffect(id+o*100+500)~=0 then return end
	c:RegisterFlagEffect(id+o*100+500,RESET_EVENT+RESETS_STANDARD,0,1)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,4))
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetValue(-1200)
	c:RegisterEffect(e3)
end

-- ①
function s.costfilter(c)
	return c:IsSetCard(SET_FUCHIKU) and c:IsType(TYPE_MONSTER)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,c)
	local tc=g:GetFirst()
	if not tc then return end
	Duel.ConfirmCards(1-tp,Group.FromCards(c,tc))
	e:SetLabelObject(tc)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local oc=e:GetLabelObject()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local canself=c:IsLocation(LOCATION_HAND) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local canother=oc and oc:IsLocation(LOCATION_HAND) and oc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	if not canself and not canother then return end
	local opt
	if canself and canother then
		opt=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif canself then
		opt=0
	else
		opt=1
	end
	local sc,gc
	if opt==0 then
		sc=c
		gc=oc
	else
		sc=oc
		gc=c
	end
	if not sc or Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	if sc==c then
		local code=gc and gc:GetCode() or 0
		if code~=0 and _G.FUCHIKU_E3 and _G.FUCHIKU_E3[code] then
			_G.FUCHIKU_E3[code](c)
		end
	else
		s.reg_e3(sc)
	end
end

-- ②
function s.atk0(c)
	return c:IsFaceup() and c:GetAttack()==0
end
function s.fcfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_FUCHIKU)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsActiveType(TYPE_SPELL) then return false end
	return Duel.IsExistingMatchingCard(s.atk0,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		and Duel.IsExistingMatchingCard(s.fcfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsChainDisablable(ev) end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,nil,1,1-tp,1)
	local rc=re:GetHandler()
	if rc then Duel.SetOperationInfo(0,CATEGORY_REMOVE,rc,1,0,0) end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.NegateEffect(ev) then return end
	local rc=re:GetHandler()
	if rc and rc:IsRelateToEffect(re) then
		Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
	end
end

if not _G.FUCHIKU_E3 then _G.FUCHIKU_E3={} end
_G.FUCHIKU_E3[id]=s.reg_e3
