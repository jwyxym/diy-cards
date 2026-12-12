--科技属 袭击俄尔托斯
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。从卡组把1只光属性以外的「科技属」怪兽加入手卡
-- ②：把自己场上的这张卡作为「科技属」同调怪兽的同调素材的场合，可以把这张卡当作调整使用。
-- ③：这张卡作为「科技属」同调怪兽的同调素材送去墓地的场合才能发动。
--     选这张卡以外的自己墓地1只「科技属」怪兽加入手卡。
--
-- ② 照官方 EFFECT_TUNER(369)：同调召唤时可以当作调整（对照 EFFECT_NONTUNER 244）
--    条件性写法参考 c67441879.s.tunerval / c6901008.tnval
-- ③ 照官方 c93751476：EVENT_BE_MATERIAL + r==REASON_SYNCHRO + GetReasonCard():IsSetCard(...)
local s,id,o=GetID()
local SET_TG=0x27   -- 「科技属」

function s.initial_effect(c)
	-- ①：召唤·特殊召唤的场合，从卡组把1只光属性以外的「科技属」怪兽加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)

	-- ②：把自己场上的这张卡作为「科技属」同调怪兽的同调素材的场合，可以当作调整使用
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_TUNER)
	e3:SetValue(s.tunerval)
	c:RegisterEffect(e3)

	-- ③：作为「科技属」同调怪兽的同调素材送去墓地的场合，墓地1只「科技属」怪兽加入手卡
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_BE_MATERIAL)
	e4:SetCountLimit(1,id+10000)
	e4:SetCondition(s.matcon)
	e4:SetTarget(s.retg)
	e4:SetOperation(s.retop)
	c:RegisterEffect(e4)
end

-- ===== ① =====
-- 光属性以外的「科技属」怪兽
function s.thfilter(c)
	return c:IsSetCard(SET_TG) and c:IsType(TYPE_MONSTER)
		and not c:IsAttribute(ATTRIBUTE_LIGHT)
		and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ===== ② =====
-- 只在「作为「科技属」同调怪兽的同调素材」时当作调整使用
-- sc 是同调召唤出的怪兽，判断它是「科技属」同调怪兽
function s.tunerval(e,sc)
	if not sc then return false end
	return sc:IsSetCard(SET_TG) and sc:IsType(TYPE_SYNCHRO)
end

-- ===== ③ =====
-- 作为「科技属」同调怪兽的同调素材送去墓地
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) or r~=REASON_SYNCHRO then return false end
	local rc=c:GetReasonCard()
	return rc and rc:IsSetCard(SET_TG) and rc:IsType(TYPE_SYNCHRO)
end
-- 这张卡以外的自己墓地「科技属」怪兽
function s.refilter(c)
	return c:IsSetCard(SET_TG) and c:IsType(TYPE_MONSTER)
		and not c:IsCode(id)
		and c:IsAbleToHand()
end
function s.retg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.refilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.refilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
