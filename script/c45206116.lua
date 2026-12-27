--古朝挽歌·武陵春
local s,id=GetID()

function s.initial_effect(c)
	-- 灵摆怪兽的通用初始化
	aux.EnablePendulumAttribute(c)
	
	-- 【灵摆效果】
	-- ①：自己把场上的怪兽的效果发动的场合才能发动。这张卡特殊召唤。
	local p1=Effect.CreateEffect(c)
	p1:SetDescription(aux.Stringid(id,0)) 
	p1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	p1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	p1:SetCode(EVENT_CHAINING)
	p1:SetRange(LOCATION_PZONE)
	p1:SetCountLimit(1,id) 
	p1:SetProperty(EFFECT_FLAG_DELAY)
	p1:SetCondition(s.pen_spcon)
	p1:SetTarget(s.pen_sptg)
	p1:SetOperation(s.pen_spop)
	c:RegisterEffect(p1)

	-- 【怪兽效果】
	-- ①：这张卡召唤·特殊召唤的场合才能发动。从自己的墓地把1张「古朝挽歌」魔法·陷阱卡加入手卡。
	local m1=Effect.CreateEffect(c)
	m1:SetDescription(aux.Stringid(id,1)) 
	m1:SetCategory(CATEGORY_TOHAND)
	m1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	m1:SetCode(EVENT_SUMMON_SUCCESS)
	m1:SetProperty(EFFECT_FLAG_DELAY)
	m1:SetCountLimit(1,id+100)
	m1:SetTarget(s.thtg)
	m1:SetOperation(s.thop)
	c:RegisterEffect(m1)
	local m1b=m1:Clone()
	m1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(m1b)

	-- ②：自己场上的这张卡以外的卡的效果发动时才能发动。那个效果无效，自己抽1张卡。
	local m2=Effect.CreateEffect(c)
	m2:SetDescription(aux.Stringid(id,2)) 
	m2:SetCategory(CATEGORY_DISABLE+CATEGORY_DRAW)
	m2:SetType(EFFECT_TYPE_QUICK_O)
	m2:SetCode(EVENT_CHAINING)
	m2:SetRange(LOCATION_MZONE)
	m2:SetCountLimit(1,id+200)
	m2:SetCondition(s.negcon)
	m2:SetTarget(s.negtg)
	m2:SetOperation(s.negop)
	c:RegisterEffect(m2)
end

-- ==================== 灵摆效果 ① ====================
function s.hasFreeMainMZone(tp)
	for i=0,4 do
		if not Duel.GetFieldCard(tp,LOCATION_MZONE,i) and Duel.CheckLocation(tp,LOCATION_MZONE,i) then
			return true
		end
	end
	return false
end
function s.pen_spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	-- 自己把「场上的怪兽」的效果发动（手卡/墓地的怪兽效果不算）
	return ep==tp and re:IsActiveType(TYPE_MONSTER) and rc~=c
		and rc:IsOnField()
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and s.hasFreeMainMZone(tp)
end

function s.pen_sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and s.hasFreeMainMZone(tp)
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.pen_spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

-- ==================== 怪兽效果 ① ====================
function s.thfilter(c)
	return c:IsSetCard(0xD57) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ==================== 怪兽效果 ② ====================
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 只要是自己发动的效果即可（不限区域）
	return ep==tp and re:GetHandler()~=c 
		and Duel.IsChainDisablable(ev)
end

function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateEffect(ev) then
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
