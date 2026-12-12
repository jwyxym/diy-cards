--巴别隆市长·埃尔塔罗
local s,id=GetID()

function s.initial_effect(c)
	--① 召唤·特殊召唤的场合：展示卡组·额外卡组的1只「安纳提玛」怪兽，检索记述卡，种族变化，同种族特召限制
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id*10+1)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	--② 自己场上有2张以上「安纳提玛」怪兽，包含把怪兽特殊召唤的效果发动时：解放1只「安纳提玛」怪兽，那个效果无效
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id*10+2)
	e3:SetCondition(s.discon)
	e3:SetCost(s.discost)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- 卡文是「展示」，不是加入手卡：额外卡组的融合怪兽不能被 IsAbleToHand 过滤掉
-- 兜底显式卡号：万一服务器卡表里 setcode/类型位没导对，也要能认出本家的「安纳提玛」怪兽
local ANTIMA={65200400,65200405,65200410}
function s.thfilter(c)
	if c:IsSetCard(0x33a) and c:IsType(TYPE_MONSTER) then return true end
	for _,code in ipairs(ANTIMA) do
		if c:IsCode(code) then return true end
	end
	return false
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil)
	if #g==0 then return end
	local tc=g:GetFirst()
	Duel.ConfirmCards(1-tp,g)
	local race=tc:GetRace()
	local code=tc:GetCode()
	-- 检索记述卡
	local sg=Duel.GetMatchingGroup(function(c) return aux.IsCodeListed(c,code) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,nil)
	if #sg>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local hg=sg:Select(tp,1,1,nil)
		Duel.SendtoHand(hg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,hg)
	end
	-- 这张卡的种族变化
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_RACE)
		e1:SetValue(race)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
	-- 这个回合只能特召同种族怪兽
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(function(e,c) return c:IsRace(race)==false end)
	e2:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e2,tp)
end
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	if not (re:IsHasCategory(CATEGORY_SPECIAL_SUMMON)
		or re:IsHasCategory(CATEGORY_FUSION_SUMMON)) then return false end
	return Duel.GetMatchingGroupCount(function(c) return c:IsSetCard(0x33a) and c:IsFaceup() end,tp,LOCATION_MZONE,0,nil)>=2
end
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckReleaseGroup(tp,function(c) return c:IsSetCard(0x33a) end,1,nil) end
	local g=Duel.SelectReleaseGroup(tp,function(c) return c:IsSetCard(0x33a) end,1,1,nil)
	Duel.Release(g,REASON_COST)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end
