-- 冰雪型 冰凉兽
local s,id=GetID()
local SET_ICE_SNOW = 0xb96 -- 「冰雪型」

function s.initial_effect(c)
	-- ①：展示额外卡组1只「冰雪型」怪兽，自身特招并可变更场上最多3只怪兽的等级（通常为启动效果）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.igcon)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	-- ①：对方场上有从额外卡组特殊召唤的怪兽存在的场合，变为诱发即时效果（对方回合也能发动）
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e2:SetCondition(s.qkcon)
	c:RegisterEffect(e2)

	-- ②：持有这张卡作为超量素材的怪兽攻击力·守备力上升1000
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_XMATERIAL)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(1000)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)

	-- ②：不会被从额外卡组特殊召唤的怪兽战斗破坏
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_XMATERIAL)
	e5:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e5:SetValue(s.indval)
	c:RegisterEffect(e5)
end

-- 效果①：条件判定
function s.quickcheck(tp)
	return Duel.IsExistingMatchingCard(Card.IsSummonLocation,tp,0,LOCATION_MZONE,1,nil,LOCATION_EXTRA)
end
function s.igcon(e,tp,eg,ep,ev,re,r,rp)
	return not s.quickcheck(tp)
end
function s.qkcon(e,tp,eg,ep,ev,re,r,rp)
	return s.quickcheck(tp)
end

-- 效果①：Cost（确认额外卡组1只「冰雪型」怪兽）与Target
function s.cfilter(c)
	return c:IsSetCard(SET_ICE_SNOW) and not c:IsPublic()
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_EXTRA,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	Duel.ConfirmCards(1-tp,g)
	local tc=g:GetFirst()
	e:SetLabel(tc:GetRank())
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

-- 效果①：特殊召唤及后续改变等级
function s.lvfilter(c,rk)
	return c:IsFaceup() and c:IsLevelAbove(1) and not c:IsLevel(rk)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		local rk=e:GetLabel()
		if rk>0 and Duel.IsExistingMatchingCard(s.lvfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,rk)
			and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
			local g=Duel.SelectMatchingCard(tp,s.lvfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,3,nil,rk)
			if #g>0 then
				Duel.HintSelection(g)
				local tc=g:GetFirst()
				while tc do
					local e1=Effect.CreateEffect(c)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_CHANGE_LEVEL)
					e1:SetValue(rk)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e1)
					tc=g:GetNext()
				end
			end
		end
	end
end

-- 效果②：战斗抗性判定
function s.indval(e,c)
	return c and c:IsSummonLocation(LOCATION_EXTRA)
end