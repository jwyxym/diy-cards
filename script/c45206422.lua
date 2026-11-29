--鬼域侠客-岚刹
local s,id=GetID()

function s.initial_effect(c)
	-- ①：自己场上的怪兽从场上离开的场合才能发动。手卡把这张卡召唤。
	-- 1. 被战斗破坏的情况
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.bdcon)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)

	-- 2. 其它情况从场上离开（效破、解放、弹手等）
	local e1b=Effect.CreateEffect(c)
	e1b:SetDescription(aux.Stringid(id,0))
	e1b:SetCategory(CATEGORY_SUMMON)
	e1b:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e1b:SetCode(EVENT_LEAVE_FIELD)
	e1b:SetRange(LOCATION_HAND)
	e1b:SetProperty(EFFECT_FLAG_DELAY)
	e1b:SetCountLimit(1,id) -- 和上面共用1回合1次
	e1b:SetCondition(s.lfcon)
	e1b:SetTarget(s.sumtg)
	e1b:SetOperation(s.sumop)
	c:RegisterEffect(e1b)

	-- ②：这张卡召唤的场合，以对方场上1张卡为对象才能发动。那张卡返回手卡，自己抽1张卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	-- 加上 DELAY，变成不会卡时点的“场合”效果
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY) 
	e2:SetCountLimit(1,id+100) -- 使用 +100 计数
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end

-- 战破时的过滤：原本控制者是自己
function s.bdfilter(c,tp)
	return c:IsPreviousControler(tp)
end
function s.bdcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.bdfilter,1,nil,tp)
end

-- 其它离场时的过滤：原本在怪兽区，控制者是自己
function s.lffilter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:GetPreviousControler()==tp
end
function s.lfcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.lffilter,1,nil,tp)
end

-- 召唤检查（包含满场解放额外区的判定）
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if not c:IsRelateToEffect(e) or not c:IsSummonable(true,nil) then return false end
		-- 如果有空位，直接可以召
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then return true end
		-- 如果满场，检查额外怪兽区是否为空，且场上是否有可以解放的怪兽
		if Duel.CheckLocation(tp,LOCATION_MZONE,5) or Duel.CheckLocation(tp,LOCATION_MZONE,6) then
			return Duel.CheckReleaseGroup(tp, nil, 1, c)
		end
		return false
	end
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,c,1,0,0)
end

-- 执行召唤
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsSummonable(true,nil) then return end

	-- 满场处理：解放一只怪兽腾出主区
	if Duel.GetLocationCount(tp,LOCATION_MZONE)==0 then
		if Duel.CheckReleaseGroup(tp, nil, 1, c) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
			local g=Duel.SelectReleaseGroup(tp,nil,1,1,c)
			if g:GetCount()>0 then
				Duel.Release(g,REASON_EFFECT)
			end
		end
	end

	-- 无视次数进行通常召唤
	Duel.Summon(tp,c,true,nil)
end

-- ②：返回手卡并抽卡
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsAbleToHand()
	end
	if chk==0 then
		return Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 then
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end