--沙漠巢母
local s,id=GetID()
function s.initial_effect(c)
	-- 注册有「阿莱克丝塔萨」的卡名记述
	aux.AddCodeList(c,44990600)

	-- 这些效果发动的回合，自己不是龙族怪兽不能从额外卡组特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e0:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e0:SetTargetRange(1,0)
	e0:SetCondition(s.splimcon)
	e0:SetTarget(s.splimit)
	c:RegisterEffect(e0)

	-- ① 自己基本分在对方以上：送墓自身，回复2000，记述魔陷加入手卡或送墓
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_RECOVER+CATEGORY_TOHAND+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCountLimit(1,id+100)
	e1:SetCondition(s.rcon)
	e1:SetCost(s.rcost)
	e1:SetTarget(s.rtg)
	e1:SetOperation(s.rop)
	c:RegisterEffect(e1)

	-- ② 被效果送去墓地的场合：回复1000，从卡组把1张记述卡送去墓地
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_RECOVER+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+101)
	e2:SetCondition(s.fcon)
	e2:SetTarget(s.ftg)
	e2:SetOperation(s.fop)
	c:RegisterEffect(e2)

	-- ③ 在墓地存在状态，自己基本分回复的场合：回复1000，这张卡特殊召唤
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,4))
	e3:SetCategory(CATEGORY_RECOVER+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_RECOVER)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+102)
	e3:SetCondition(s.gycon)
	e3:SetTarget(s.gytg)
	e3:SetOperation(s.gyop)
	c:RegisterEffect(e3)
end

-- 卡名记述判定（与 44990600~610 同口径）
function s.listed(c)
	if aux.IsCodeListed then return aux.IsCodeListed(c,44990600) end
	if c.ListsCode then return c:ListsCode(44990600) end
	return c:IsCode(44990600)
end

-- 自肃
function s.splimcon(e)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),id+200)>0
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	if c:IsRace(RACE_DRAGON) then return false end
	if c:IsLocation(LOCATION_EXTRA) then return true end
	return sumtype==SUMMON_TYPE_FUSION or sumtype==SUMMON_TYPE_SYNCHRO
		or sumtype==SUMMON_TYPE_XYZ or sumtype==SUMMON_TYPE_LINK
end

-- ① 条件：自己基本分在对方以上（含相等）
function s.rcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetLP(tp)>=Duel.GetLP(1-tp)
end

-- ① cost：把手卡·场上的这张卡送去墓地，登记发动回合自肃
function s.rcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if c.IsAbleToGraveAsCost then return c:IsAbleToGraveAsCost() end
		return c:IsAbleToGrave()
	end
	Duel.SendtoGrave(c,REASON_COST)
	Duel.RegisterFlagEffect(tp,id+200,RESET_PHASE+PHASE_END,0,1)
end

function s.rfilter_hand(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and s.listed(c) and c:IsAbleToHand()
end
function s.rfilter_grave(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and s.listed(c) and c:IsAbleToGrave()
end
function s.rfilter(c)
	return s.rfilter_hand(c) or s.rfilter_grave(c)
end

function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_DECK,0,1,nil) end
end

function s.rop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Recover(tp,2000,REASON_EFFECT)
	local b1=Duel.IsExistingMatchingCard(s.rfilter_hand,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.rfilter_grave,tp,LOCATION_DECK,0,1,nil)
	if not b1 and not b2 then return end
	local op
	if b1 and b2 then op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b1 then op=0
	else op=1 end
	local f=(op==0) and s.rfilter_hand or s.rfilter_grave
	Duel.Hint(HINT_SELECTMSG,tp,(op==0) and HINTMSG_ATOHAND or HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil)
	if #g==0 then return end
	if op==0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	else
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end

-- ② 被效果送去墓地（含「融合」等卡的效果作为融合素材送去墓地）
function s.fcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsReason(REASON_EFFECT) then return true end
	return r==REASON_FUSION+REASON_MATERIAL
end
function s.tdfilter(c)
	return s.listed(c) and c:IsAbleToGrave()
end
function s.ftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	Duel.RegisterFlagEffect(tp,id+200,RESET_PHASE+PHASE_END,0,1)
end
function s.fop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Recover(tp,1000,REASON_EFFECT)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end

-- ③
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and ev>0
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1000)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	Duel.RegisterFlagEffect(tp,id+200,RESET_PHASE+PHASE_END,0,1)
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Recover(tp,1000,REASON_EFFECT)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
