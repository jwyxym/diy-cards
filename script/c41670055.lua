--龙洄之暮落·莉莉丝
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41670000)
	aux.AddXyzProcedure(c,nil,11,2)
	--这张卡也能在丢弃1张仪式魔法卡，在自己场上的「龙洄」怪兽上面重叠来超量召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.xyzcon)
	e0:SetTarget(s.xyztg)
	e0:SetOperation(s.xyzop)
	c:RegisterEffect(e0)
	--①：这张卡超量召唤的场合，从卡组把1张「龙洄」卡加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--②：双方回合，去1个超量素材，从手卡把1只「龙洄」仪式怪兽当作仪式召唤特殊召唤，那之后自己场上2张卡除外
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.detcost)
	e2:SetTarget(s.rittg)
	e2:SetOperation(s.ritop)
	c:RegisterEffect(e2)
	--③：这张卡从场上离开的场合，除外手卡1张仪式魔法卡，复制其仪式召唤效果
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.lvcon)
	e3:SetCost(s.lvcost)
	e3:SetTarget(s.lvtg)
	e3:SetOperation(s.lvop)
	c:RegisterEffect(e3)
end
--========== 超量召唤规则 ==========
function s.matfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe9b) and c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_TOKEN)
end
function s.disfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsType(TYPE_RITUAL) and c:IsDiscardable()
end
function s.xyzcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		and Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil)
end
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	if chk==0 then return true end
	if Duel.GetLocationCountFromEx(tp,tp,nil,c)<=0 then return false end
	local mg=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil)
	if mg:GetCount()==0 then return false end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local mc=mg:Select(tp,1,1,nil):GetFirst()
	if not mc then return false end
	local dg=Duel.GetMatchingGroup(s.disfilter,tp,LOCATION_HAND,0,nil)
	if dg:GetCount()==0 then return false end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local dc=dg:Select(tp,1,1,nil):GetFirst()
	if not dc then return false end
	local g=Group.FromCards(mc,dc)
	g:KeepAlive()
	e:SetLabelObject(g)
	return true
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	local mc=g:Filter(Card.IsLocation,nil,LOCATION_MZONE):GetFirst()
	local dc=g:Filter(Card.IsLocation,nil,LOCATION_HAND):GetFirst()
	if dc then Duel.SendtoGrave(dc,REASON_DISCARD+REASON_COST) end
	if mc and mc:IsLocation(LOCATION_MZONE) then
		local mg=Group.FromCards(mc)
		c:SetMaterial(mg)
		Duel.Overlay(c,mg)
	end
	g:DeleteGroup()
end
--========== ① 去素材·检索 ==========
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_XYZ)
		or (c:IsSummonType(SUMMON_TYPE_SPECIAL) and c:GetMaterialCount()>0)
end
function s.thfilter(c)
	return c:IsSetCard(0xe9b) and c:IsAbleToHand()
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
		Duel.ShuffleDeck(tp)
	end
end
--========== ② 去素材仪式召唤 + 自场2卡除外 ==========
function s.detcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.ritfilter(c)
	return c:IsSetCard(0xe9b) and c:IsType(TYPE_RITUAL) and c:IsType(TYPE_MONSTER)
end
function s.ritspfilter(c,e,tp)
	return s.ritfilter(c) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function s.rittg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.ritfilter,tp,LOCATION_HAND,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_ONFIELD)
end
function s.ritop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(s.ritspfilter,tp,LOCATION_HAND,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,true,true,POS_FACEUP)==0 then return end
	tc:CompleteProcedure()
	--那之后：自己场上2张卡除外
	local rg=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,0)
	if rg:GetCount()==0 then return end
	local sg=rg
	if rg:GetCount()>2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		sg=rg:Select(tp,2,2,nil)
	end
	if sg:GetCount()>0 then
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end
--========== ③ 复制仪式魔法的仪式召唤 ==========
function s.rdfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsType(TYPE_RITUAL) and c:IsAbleToRemove()
		and c:CheckActivateEffect(true,true,false)~=nil
end
-- 该仪式魔法复制过来后，其发动时的效果在当前局面下能否适用
function s.rvfilter(c,e,tp,eg,ep,ev,re,r,rp)
	if not s.rdfilter(c) then return false end
	local te=c:CheckActivateEffect(true,true,false)
	if not te then return false end
	local tg=te:GetTarget()
	if tg and not tg(e,tp,eg,ep,ev,re,r,rp,0) then return false end
	return true
end
function s.lvcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_MZONE)
end
-- 除外手卡的仪式魔法是发动cost，选择与除外放在 target 里（官方复制写法：chk==0 时还拿不到 te）
function s.lvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	return true
end
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.rvfilter,tp,LOCATION_HAND,0,1,nil,e,tp,eg,ep,ev,re,r,rp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.rvfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp,eg,ep,ev,re,r,rp)
	local tc=g:GetFirst()
	if not tc then return end
	local te=tc:CheckActivateEffect(true,true,false)
	if not te then return end
	e:SetLabelObject(te)
	e:SetProperty(bit.bor(e:GetProperty(),te:GetProperty()))
	Duel.Remove(g,POS_FACEUP,REASON_COST)
	local tg=te:GetTarget()
	if tg then tg(e,tp,eg,ep,ev,re,r,rp,1) end
	Duel.ClearOperationInfo(0)
end
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
end

