-- 伏畜之降龙
local s,id,o=GetID()
local SET_FUCHIKU=0xe9e

function s.initial_effect(c)
	-- 特殊召唤限制：1回合只能有1次特殊召唤
	c:SetSPSummonOnce(id)
	-- 连接召唤：包含「伏畜」怪兽的怪兽2只以上
	aux.AddLinkProcedure(c,nil,2,3,s.lgf)
	c:EnableReviveLimit()
	-- 连接召唤的场合，对方场上攻击力0的怪兽也能作为连接素材
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e0:SetCode(EFFECT_EXTRA_LINK_MATERIAL)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetTargetRange(0,LOCATION_MZONE)
	e0:SetValue(s.exmat)
	c:RegisterEffect(e0)
	-- 记录：以对方怪兽作为连接素材出场的回合，这张卡不能把效果发动
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetOperation(s.regop)
	c:RegisterEffect(e4)
	-- ① 所连接区的怪兽攻击力变为0，这张卡上升那些怪兽的原本攻击力
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SET_ATTACK_FINAL)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(s.zatktg)
	e1:SetValue(0)
	c:RegisterEffect(e1)
	local e1b=Effect.CreateEffect(c)
	e1b:SetType(EFFECT_TYPE_SINGLE)
	e1b:SetCode(EFFECT_UPDATE_ATTACK)
	e1b:SetRange(LOCATION_MZONE)
	e1b:SetValue(s.gainatk)
	c:RegisterEffect(e1b)
	-- ② 双方回合1次：破坏场上1只攻击力0的怪兽，自己抽1张
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.dcon)
	e2:SetTarget(s.dtg)
	e2:SetOperation(s.dop)
	c:RegisterEffect(e2)
	-- ③ 被送去墓地的原持有者是对方的攻击力0怪兽不去墓地而除外
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_ONFIELD+LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE,
		LOCATION_ONFIELD+LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE)
	e3:SetTarget(s.rmtg)
	e3:SetValue(LOCATION_REMOVED)
	c:RegisterEffect(e3)
end

--========== 连接素材 ==========
function s.lgf(sg,lc,tp)
	return sg:IsExists(s.ffilter,1,nil)
end
function s.ffilter(c)
	return c:IsSetCard(SET_FUCHIKU) and c:IsType(TYPE_MONSTER)
end
-- 追加素材：对方场上攻击力0的怪兽
function s.exmat(e,lc,mg,c,tp)
	if e:GetHandler()~=lc then return false,nil end
	return c:IsAttack(0),true
end
-- 用对方怪兽作为连接素材出场时记录
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsSummonType(SUMMON_TYPE_LINK) then return end
	local mg=c:GetMaterial()
	if not mg then return end
	local tc=mg:GetFirst()
	while tc do
		if tc:GetPreviousControler()==1-tp then
			c:RegisterFlagEffect(id,RESET_PHASE+PHASE_END,0,1)
			return
		end
		tc=mg:GetNext()
	end
end

--========== ① 所连接区 ==========
--注意：效果 target 过滤是 (e,c)，GetMatchingGroup 过滤是 (c,arg)，不能共用一个函数
function s.lzfilter(c,e)
	if not c:IsFaceup() then return false end
	local h=e:GetHandler()
	if c==h then return false end
	local zone=h:GetLinkedZone(c:GetControler())
	return bit.band(zone,bit.lshift(1,c:GetSequence()))~=0
end
function s.zatktg(e,c)
	return s.lzfilter(c,e)
end
function s.gainatk(e,c)
	local g=Duel.GetMatchingGroup(s.lzfilter,e:GetHandlerPlayer(),LOCATION_MZONE,LOCATION_MZONE,nil,e)
	local atk=0
	local tc=g:GetFirst()
	while tc do
		atk=atk+tc:GetBaseAttack()
		tc=g:GetNext()
	end
	return atk
end

--========== ② ==========
function s.zfilter(c)
	return c:IsFaceup() and c:GetAttack()==0
end
function s.dcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)==0
end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.zfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	local g=Duel.GetMatchingGroup(s.zfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.dop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.zfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local sg=g:Select(tp,1,1,nil)
		if sg:GetCount()>0 then Duel.Destroy(sg,REASON_EFFECT) end
	end
	Duel.Draw(tp,1,REASON_EFFECT)
end

--========== ③ ==========
function s.rmtg(e,c)
	if not c:IsType(TYPE_MONSTER) then return false end
	if c:GetOwner()~=1-e:GetHandlerPlayer() then return false end
	if c:IsLocation(LOCATION_ONFIELD) and not c:IsFaceup() then return false end
	return c:GetAttack()==0
end
