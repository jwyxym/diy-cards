-- 杰作
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,s.lfilter,1,1)
	-- ①：用「伟大之作」作为连接素材连接召唤的这张卡，卡名只在场上当作「伟大之作」使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e0:SetCode(EFFECT_CHANGE_CODE)
	e0:SetRange(LOCATION_MZONE)
	e0:SetReset(RESET_EVENT+RESETS_STANDARD)
	e0:SetCondition(s.namecon)
	e0:SetValue(41652000)
	c:RegisterEffect(e0)
	-- ②：这张卡连接召唤的场合发动
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.thcon)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
end
function s.lfilter(c)
	return c:IsRace(RACE_PSYCHO) or c:IsRace(RACE_ILLUSION) or c:IsRace(RACE_SPELLCASTER)
end
function s.iswz(c)
	return c:IsCode(41652000)
end
function s.namecon(e)
	local c=e:GetHandler()
	local mg=c:GetMaterial()
	return c:IsSummonType(SUMMON_TYPE_LINK) and mg~=nil and mg:IsExists(s.iswz,1,nil)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function s.thfilter(c)
	if not c:IsType(TYPE_MONSTER) or not aux.IsCodeOrListed(c,41652000) then return false end
	if not c:IsAbleToHand() then return false end
	if c:IsLocation(LOCATION_GRAVE) then return true end
	return c:IsFaceup()
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个回合，自己不能把怪兽特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	-- 那之后，可以把自己墓地·除外状态·额外卡组（表侧）最多2张有「伟大之作」或那个卡名记述的怪兽加入手卡
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED+LOCATION_EXTRA,0,nil)
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED+LOCATION_EXTRA,0,1,math.min(2,g:GetCount()),nil)
		if sg:GetCount()>0 then
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg)
		end
	end
end
