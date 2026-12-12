--莉歐莉絲之蟲惑魔
function c51066001.initial_effect(c)
	--①：堆墓「洞」/「落穴」通常陷阱自召 + 額外自鎖
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51066001,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,51066001)
	e1:SetCost(c51066001.spcost)
	e1:SetTarget(c51066001.sptg)
	e1:SetOperation(c51066001.spop)
	c:RegisterEffect(e1)

	--②：不受「洞」/「落穴」通常陷阱效果影響
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetValue(c51066001.efilter)
	c:RegisterEffect(e2)

	--③：發動「洞」/「落穴」通常陷阱時，回收墓地陷阱並抽卡
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(51066001,1))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,51066001+100)
	e3:SetCondition(c51066001.drcon)
	e3:SetTarget(c51066001.drtg)
	e3:SetOperation(c51066001.drop)
	c:RegisterEffect(e3)
end

c51066001.listed_series={0x89,0x4c} -- 洞, 落穴

--================【①效果邏輯】================
-- 修正：通常陷阱在 YGOPro 的標準判定為 c:GetType()==TYPE_TRAP
function c51066001.costfilter(c)
	return (c:IsSetCard(0x89) or c:IsSetCard(0x4c)) and c:GetType()==TYPE_TRAP and c:IsAbleToGraveAsCost()
end

function c51066001.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c51066001.costfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,c51066001.costfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end

function c51066001.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function c51066001.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	
	-- 效果發動後立即套用額外自鎖（非昆蟲/植物族不可從額外特召）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e1:SetDescription(aux.Stringid(51066001,2))
	e1:SetTargetRange(1,0)
	e1:SetTarget(c51066001.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)

	-- 特殊召喚此卡
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

function c51066001.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_INSECT+RACE_PLANT)
end

--================【②效果邏輯】================
function c51066001.efilter(e,te)
	local c=te:GetHandler()
	return te:GetActiveType()==TYPE_TRAP and (c:IsSetCard(0x89) or c:IsSetCard(0x4c))
end

--================【③效果邏輯】================
function c51066001.drcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) 
		and re:GetActiveType()==TYPE_TRAP 
		and (rc:IsSetCard(0x89) or rc:IsSetCard(0x4c))
end

function c51066001.tdfilter(c)
	return c:GetType()==TYPE_TRAP and c:IsAbleToDeck()
end

function c51066001.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		and Duel.IsExistingMatchingCard(c51066001.tdfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function c51066001.drop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,c51066001.tdfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 then
		local og=Duel.GetOperatedGroup()
		if og:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then
			Duel.BreakEffect()
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end