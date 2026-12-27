-- 伟大之作
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41652000)
	aux.EnablePendulumAttribute(c)
	-- ①：自己·对方不能用永续魔法·永续陷阱的效果从手卡把等级8的怪兽特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_PZONE)
	e1:SetTargetRange(1,1)
	e1:SetTarget(s.splimit)
	c:RegisterEffect(e1)
	-- ②：对方不能对应「伟大之作」的效果把效果发动
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_PZONE)
	e2:SetOperation(s.chainop)
	c:RegisterEffect(e2)
	-- ②：有「伟大之作」卡名记述的卡的效果及其发动不会被无效
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_INACTIVATE)
	e3:SetRange(LOCATION_PZONE)
	e3:SetValue(s.effectfilter)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_DISEFFECT)
	e4:SetRange(LOCATION_PZONE)
	e4:SetValue(s.effectfilter)
	c:RegisterEffect(e4)
	-- 同调召唤「赫尔墨斯之鸟」时，可以把此卡当作调整使用
	local eT=Effect.CreateEffect(c)
	eT:SetType(EFFECT_TYPE_SINGLE)
	eT:SetCode(EFFECT_TUNER)
	eT:SetValue(s.tunerval)
	c:RegisterEffect(eT)
end
function s.tunerval(e,sc)
	return sc and sc:IsCode(41652032) and e:GetHandler():IsControler(sc:GetControler())
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	if not se or not c:IsLocation(LOCATION_HAND) or not c:IsLevel(8) then return false end
	local sc=se:GetHandler()
	if not sc then return false end
	return sc:IsType(TYPE_CONTINUOUS) and sc:IsType(TYPE_SPELL+TYPE_TRAP)
end
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	local hc=re:GetHandler()
	if hc and ep==tp and hc:IsCode(41652000) then
		Duel.SetChainLimit(s.chainlm)
	end
end
function s.chainlm(e,rp,tp)
	return tp==rp
end
function s.effectfilter(e,ct)
	local te=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT)
	if not te then return false end
	local hc=te:GetHandler()
	return hc and aux.IsCodeOrListed(hc,41652000)
end
