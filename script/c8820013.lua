--永恒的手扎增殖炉
local s,id,o=GetID()
function s.initial_effect(c)
	--卡名记述：「奥西里斯之天空龙」(10000020)、「召雷弹」(100264006)
	aux.AddCodeList(c,10000020,100264006)

	--①：作为这张卡的发动时的效果处理，可以从卡组把1张「奥西里斯之天空龙」或有那个卡名记述的魔法·陷阱卡加入手卡。自己场上有「奥西里斯之天空龙」存在的场合，自己再从卡组抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	--②：1回合1次，丢弃1张手卡才能发动。在对方场上把1只「史莱姆怪兽衍生物」攻击表示特殊召唤。那之后，可以从卡组·墓地把1张「召雷弹」盖放在自己场上。这衍生物被破坏时给与对方1000点伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.tkcost)
	e2:SetTarget(s.tktg)
	e2:SetOperation(s.tkop)
	c:RegisterEffect(e2)

	--③-1：自己场上有「奥西里斯之天空龙」的场合，那些怪兽不会被效果破坏
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetTarget(s.efilter)
	e3:SetValue(1)
	c:RegisterEffect(e3)

	--③-2：自己场上有「奥西里斯之天空龙」的场合，那些怪兽控制权不能变更
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_CHANGE_CONTROL)
	e4:SetRange(LOCATION_SZONE)
	e4:SetTargetRange(LOCATION_MZONE,0)
	e4:SetTarget(s.efilter)
	c:RegisterEffect(e4)

	--③-3：自己场上有「奥西里斯之天空龙」的场合，自己没有手卡数量限制
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_HAND_LIMIT)
	e5:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e5:SetRange(LOCATION_SZONE)
	e5:SetTargetRange(1,0)
	e5:SetCondition(s.con3)
	e5:SetValue(100)
	c:RegisterEffect(e5)

	--③-4：自己场上有「奥西里斯之天空龙」的场合，对方不能把怪兽守备表示特殊召唤
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD)
	e6:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e6:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e6:SetRange(LOCATION_SZONE)
	e6:SetTargetRange(0,1)
	e6:SetCondition(s.con3)
	e6:SetTarget(s.sumlimit)
	c:RegisterEffect(e6)
end

--公共过滤：自己场上的「奥西里斯之天空龙」(10000020)
function s.sliferfilter(c)
	return c:IsFaceup() and c:IsCode(10000020)
end

--①：检索过滤（「奥西里斯之天空龙」或有那个卡名记述的魔法·陷阱卡）
function s.thfilter(c)
	return (c:IsCode(10000020) or (c:IsType(TYPE_SPELL+TYPE_TRAP) and aux.IsCodeListed(c,10000020)))
		and c:IsAbleToHand()
end

--①：Target（因为包含“可以”，即使卡组无检索对象也可发动卡本身）
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK)
end

--①：Operation（发动时的效果处理）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=g:Select(tp,1,1,nil)
		if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 and sg:GetFirst():IsLocation(LOCATION_HAND) then
			Duel.ConfirmCards(1-tp,sg)
			if Duel.IsExistingMatchingCard(s.sliferfilter,tp,LOCATION_MZONE,0,1,nil)
				and Duel.IsPlayerCanDraw(tp,1) then
				Duel.ShuffleDeck(tp)
				Duel.BreakEffect()
				Duel.Draw(tp,1,REASON_EFFECT)
			end
		end
	end
end

--②：Cost（丢弃1张手卡）
function s.tkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end

--②：Target（对方怪兽区空位及攻击表示特召衍生物可行性检测）
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,8820014,0,TYPE_MONSTER+TYPE_NORMAL+TYPE_TOKEN,500,500,1,RACE_AQUA,ATTRIBUTE_WATER,POS_FACEUP_ATTACK,1-tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end

--②：盖放过滤（「召雷弹」100264006）
function s.setfilter(c)
	return c:IsCode(100264006) and c:IsSSetable()
end

--②：Operation（特召衍生物并绑定破坏伤害监听，之后可盖放「召雷弹」）
function s.tkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or Duel.GetLocationCount(1-tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,8820014,0,TYPE_MONSTER+TYPE_NORMAL+TYPE_TOKEN,500,500,1,RACE_AQUA,ATTRIBUTE_WATER,POS_FACEUP_ATTACK,1-tp) then return end
	local token=Duel.CreateToken(tp,8820014)
	if Duel.SpecialSummonStep(token,0,tp,1-tp,false,false,POS_FACEUP_ATTACK) then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_DESTROYED)
		e1:SetLabelObject(token)
		e1:SetCondition(s.damcon)
		e1:SetOperation(s.damop)
		Duel.RegisterEffect(e1,tp)
		Duel.SpecialSummonComplete()
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
			local sg=g:Select(tp,1,1,nil)
			Duel.SSet(tp,sg)
		end
	else
		Duel.SpecialSummonComplete()
	end
end

--②：衍生物被破坏时给与对方1000伤害
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc and eg:IsContains(tc)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	Duel.Damage(1-tp,1000,REASON_EFFECT)
	e:Reset()
end

--③：目标过滤与条件
function s.efilter(e,c)
	return s.sliferfilter(c)
end
function s.con3(e)
	return Duel.IsExistingMatchingCard(s.sliferfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end

--③：禁止对方仅以守备表示进行特殊召唤
function s.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	return sumpos&POS_DEFENSE~=0 and sumpos&POS_ATTACK==0
end