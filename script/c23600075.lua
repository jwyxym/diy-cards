--日蚀之主 埃拉
local s,id,o=GetID()
local SET_ECLIPSE=0xd92 --「天蚀」字段

function s.initial_effect(c)
	--超量召唤手续：昆虫族9星怪兽×3以上
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_INSECT),9,3,nil,nil,99)

	--①-1：这张卡不会成为对方的攻击对象
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
	e1:SetValue(aux.imval1)
	c:RegisterEffect(e1)
	--①-2：这张卡不会成为对方的效果的对象
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)

	--②：这张卡有昆虫族超量怪兽在作为超量素材的场合，得到以下效果。
	--    ●只要这张卡在怪兽区域存在，自己场上的昆虫族超量怪兽不会被战斗·效果破坏，
	--      攻击力·守备力上升自己场上的昆虫族怪兽数量×900。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetCondition(s.matcon)
	e3:SetTarget(s.inxtg)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EFFECT_UPDATE_ATTACK)
	e5:SetValue(s.atkval)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e6)

	--③：自己·对方回合，把这张卡1个超量素材取除才能发动。
	--    从自己的卡组·墓地把1张「天蚀」卡加入手卡。
	--    那之后，可以把自己的墓地·除外状态的1只昆虫族超量怪兽在这张卡下面重叠作为超量素材。
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(id,0))
	e7:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e7:SetType(EFFECT_TYPE_QUICK_O)
	e7:SetCode(EVENT_FREE_CHAIN)
	e7:SetRange(LOCATION_MZONE)
	e7:SetHintTiming(0,TIMING_SUMMON+TIMING_SPSUMMON+TIMING_MAIN_END+TIMING_END_PHASE)
	e7:SetCountLimit(1,id)
	e7:SetCost(s.thcost)
	e7:SetTarget(s.thtg)
	e7:SetOperation(s.thop)
	c:RegisterEffect(e7)
end

--②：判断超量素材中是否存在昆虫族超量怪兽
function s.matfilter(c)
	return c:IsRace(RACE_INSECT) and c:IsType(TYPE_XYZ)
end

function s.matcon(e)
	return e:GetHandler():GetOverlayGroup():IsExists(s.matfilter,1,nil)
end

--②：受保护与加成的己方昆虫族超量怪兽过滤
function s.inxtg(e,c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT) and c:IsType(TYPE_XYZ)
end

--②：统计己方场上表侧表示的昆虫族怪兽数量×900
function s.infilter(c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT)
end

function s.atkval(e,c)
	return Duel.GetMatchingGroupCount(s.infilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,nil)*900
end

--③：Cost（取除这张卡的1个超量素材）
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end

--③：检索·回收过滤（「天蚀」卡，包含怪兽·魔法·陷阱）
function s.thfilter(c)
	return c:IsSetCard(SET_ECLIPSE) and c:IsAbleToHand()
end

--③：追加叠放过滤（自己墓地·表侧除外的昆虫族超量怪兽）
function s.ovfilter(c,e)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsRace(RACE_INSECT) and c:IsType(TYPE_XYZ)
		and c:IsCanOverlay() and not c:IsImmuneToEffect(e)
end

--③：Target
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
end

--③：Operation（加入手卡，那之后可选将墓地·表侧除外的昆虫族超量怪兽叠放至本卡下方）
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,g)
		local c=e:GetHandler()
		if c:IsRelateToEffect(e) and c:IsType(TYPE_XYZ) and c:IsFaceup() then
			local og=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.ovfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e)
			if #og>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
				Duel.BreakEffect()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
				local sg=og:Select(tp,1,1,nil)
				Duel.HintSelection(sg)
				Duel.Overlay(c,sg)
			end
		end
	end
end