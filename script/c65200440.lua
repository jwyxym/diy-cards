--小巧捕食者
local s,id=GetID()
local COUNTER_EARTH=0xa34
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 融合素材：融合怪兽·「拉拉安瑟姆」怪兽1只＋恶魔族·暗属性怪兽1只
	aux.AddFusionProcMix(c,true,true,s.mat1,s.mat2)
	--① 特殊召唤：降低攻守，给表侧魔法放置指示物
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE+CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id*10+1)
	e1:SetTarget(s.atktg)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	--② 攻守合计4000以上：对方不能选择其他怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.tglimit)
	e2:SetValue(aux.imval1)
	e2:SetCondition(s.sumcon)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetTarget(s.tglimit)
	e3:SetValue(aux.tgoval)
	e3:SetCondition(s.sumcon)
	c:RegisterEffect(e3)
end
function s.mat1(c,fc,sub,mg,sg)
	if not c:IsType(TYPE_FUSION) then return false end
	return c:IsSetCard(0x34a) or c:IsSetCard(0x33a)
		or c:GetOriginalCode()==65200405 or c:GetOriginalCode()==65200410
end
function s.mat2(c,fc,sub,mg,sg)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK)
end
-- ①
function s.ctfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and s.ctfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.ctfilter,tp,LOCATION_SZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.ctfilter,tp,LOCATION_SZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
	local n=math.min(math.floor(c:GetAttack()/1000),math.floor(c:GetDefense()/1000))
	if n<=0 then return end
	local opts={}
	for i=1,n do opts[#opts+1]=i end
	local unpack=table.unpack or unpack
	local k=Duel.AnnounceNumber(tp,unpack(opts))
	if not k or k<1 then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(-1000*k)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		tc:AddCounter(COUNTER_EARTH,k*2)
	end
end
-- ②
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetAttack()+c:GetDefense()>=4000
end
function s.tglimit(e,c)
	return c:IsFaceup() and c~=e:GetHandler()
end
