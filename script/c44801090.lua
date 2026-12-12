-- 黑龙的追求
local s,id,o=GetID()
local CODE_ROOT=44801010

function s.initial_effect(c)
	aux.AddCodeList(c,CODE_ROOT)
	-- ① 对方场上特召蛋糕衍生物，检索，条件满足可破坏+回复
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DESTROY+CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
	-- ② 墓地存在，蛋糕衍生物离场时回到手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.rhcon)
	e2:SetTarget(s.rhtg)
	e2:SetOperation(s.rhop)
	c:RegisterEffect(e2)
end

function s.thfilter(c)
	return c:IsType(TYPE_MONSTER) and aux.IsCodeListed(c,CODE_ROOT) and c:IsAbleToHand()
end
function s.bigfilter(c)
	if not c:IsFaceup() or not c:IsRace(RACE_DRAGON) or not c:IsAttribute(ATTRIBUTE_DARK) then return false end
	if c:IsType(TYPE_SYNCHRO) then return c:GetLevel()==8 end
	if c:IsType(TYPE_XYZ) then return c:GetRank()==8 end
	if c:IsType(TYPE_LINK) then return c:GetLink()==3 end
	return c:GetLevel()==8
end
function s.exlimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not (c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,1-tp,LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 then
		local tok=Duel.CreateToken(tp,44801180)
		if tok then
			Duel.SpecialSummon(tok,0,tp,1-tp,false,false,POS_FACEUP)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tok:RegisterEffect(e1)
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tok:RegisterEffect(e2)
		end
	end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
	if Duel.IsExistingMatchingCard(s.bigfilter,tp,LOCATION_MZONE,0,1,nil) then
		Duel.BreakEffect()
		local og=Duel.GetMatchingGroup(nil,tp,0,LOCATION_MZONE,nil)
		if og:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local sg=og:Select(tp,1,1,nil)
			if sg:GetCount()>0 then
				Duel.Destroy(sg,REASON_EFFECT)
			end
			Duel.BreakEffect()
			Duel.Recover(tp,2000,REASON_EFFECT)
		end
	end
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e3:SetTargetRange(1,0)
	e3:SetTarget(s.exlimit)
	e3:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e3,tp)
end

function s.lvfilter(c)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsCode(44801180)
end
function s.rhcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.lvfilter,1,nil)
end
function s.rhtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end
function s.rhop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsAbleToHand() then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	end
end
