--地下偶像炎上警报！！
local s,id,o=GetID()
function s.initial_effect(c)
	--卡的发动（永续陷阱发动时的空处理）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--①：自己·对方的回合，从以下效果选择1个发动（2速自由时点）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOFIELD)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.cl_target)
	e1:SetOperation(s.cl_operation)
	c:RegisterEffect(e1)
	--②：这张卡在墓地存在，自己场上有「地下偶像」怪兽卡表侧表示存在的场合才能发动（2速自由时点）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.gycon)
	e2:SetOperation(s.gyop)
	c:RegisterEffect(e2)
end
--共用
function s.cl_st(c)
	return c:IsSetCard(0xa05) and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
--非场地魔法·陷阱卡（盖放到魔法与陷阱区域）
function s.cl_nf(c)
	return s.cl_st(c) and not c:IsType(TYPE_FIELD)
end
--场地魔法卡（盖放到场地区域）
function s.cl_fd(c)
	return s.cl_st(c) and c:IsType(TYPE_FIELD)
end
function s.cl_rtfilter(c)
	return c:IsSetCard(0xa05) and c:GetOriginalType()&TYPE_RITUAL~=0
end
--①「自己场上存在「地下偶像」怪兽」：文本是“怪兽”，只看怪兽区、按当前类型
function s.idol(c)
	return c:IsFaceup() and c:IsSetCard(0xa05) and c:IsType(TYPE_MONSTER)
end
--②「自己场上有「地下偶像」怪兽卡」：文本是“怪兽卡”，看原本种类（可含魔陷区里被改类型的怪兽卡）
function s.idolcard(c)
	return c:IsFaceup() and c:IsSetCard(0xa05) and c:GetOriginalType()&TYPE_MONSTER~=0
end
--盖放回合可发动的许可条件：
--许可效果以“被盖放的那张卡”为持有卡，故 e:GetHandler() 就是那张卡。
--自己场上存在「地下偶像」怪兽时许可成立，否则许可不成立，回到普通规则（盖放的回合不能发动）。
--本卡不做任何额外禁发，因此不影响「白银城的狂时钟」「处刑人－摩休罗」等其他加速效果。
function s.setcon(e)
	local tc=e:GetHandler()
	local tp=tc:GetControler()
	return Duel.IsExistingMatchingCard(s.idol,tp,LOCATION_MZONE,0,1,nil)
end
--王家长眠之谷：涉及墓地卡的效果不适用，此时只能从卡组选
function s.cl_nv(tp)
	return Duel.IsPlayerAffectedByEffect(tp,EFFECT_NECRO_VALLEY)
end
function s.cl_loc(tp)
	return LOCATION_DECK+(s.cl_nv(tp) and 0 or LOCATION_GRAVE)
end
--场地区域是否为空（Duel.GetLocationCount 对场地区不适用）
function s.cl_fzempty(tp)
	return Duel.GetFieldGroupCount(tp,LOCATION_FZONE,0)==0
end
--①
function s.cl_target(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=s.cl_loc(tp)
	local sc=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
	local fc=s.cl_fzempty(tp)
	local b1=(sc and Duel.IsExistingMatchingCard(s.cl_nf,tp,loc,0,1,nil))
		or (fc and Duel.IsExistingMatchingCard(s.cl_fd,tp,loc,0,1,nil))
	local b2=sc and Duel.IsExistingMatchingCard(s.cl_rtfilter,tp,loc,0,1,nil)
	if chk==0 then return b1 or b2 end
	--发动时选择分支：两个分支都能选时才询问
	if b1 and b2 then
		e:SetLabel(Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2)))
	else
		e:SetLabel(b1 and 0 or 1)
	end
end
--真正把这1张卡盖放：魔陷区必须走 Duel.SSet，
--它才会写入“本回合盖放”（STATUS_SET_TURN）状态，陷阱／速攻才会受“盖放回合不能发动”约束，
--也才会触发“卡被盖放”事件。MoveToField 不写这个状态。
function s.doset(tp,tc)
	if tc:IsType(TYPE_FIELD) then
		--场地魔法必须放到场地区域；MoveToField 不写盖放状态，这里补上
		local ok=Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEDOWN,false)
		if ok then tc:SetStatus(STATUS_SET_TURN,true) end
		return ok
	else
		return Duel.SSet(tp,tc)~=0
	end
end
function s.cl_operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local loc=s.cl_loc(tp)
	if e:GetLabel()==0 then
		--从卡组·墓地盖放1张「地下偶像」魔法·陷阱卡（场地魔法盖放到场地区域）
		local g=Duel.GetMatchingGroup(s.cl_st,tp,loc,0,nil)
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then
			g=g:Filter(s.cl_fd,nil)
		end
		if not s.cl_fzempty(tp) then
			g=g:Filter(s.cl_nf,nil)
		end
		if g:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if not tc then return end
		if s.doset(tp,tc) then
			--盖放回合可发动的许可：效果挂在被盖放的卡上（持有卡＝tc），
			--条件为“自己场上存在「地下偶像」怪兽”；许可不成立时回到普通规则
			if tc:IsType(TYPE_QUICKPLAY) or tc:IsType(TYPE_TRAP) then
				local e1=Effect.CreateEffect(tc)
				e1:SetDescription(aux.Stringid(id,4))
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_CLIENT_HINT)
				if tc:IsType(TYPE_QUICKPLAY) then
					e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
				else
					e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
				end
				e1:SetCondition(s.setcon)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				tc:RegisterEffect(e1)
			end
		end
	else
		--从卡组·墓地把1只「地下偶像」仪式怪兽当作永续陷阱卡放置
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local g=Duel.SelectMatchingCard(tp,s.cl_rtfilter,tp,loc,0,1,1,nil)
		local tc=g:GetFirst()
		if not tc then return end
		if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
			local e1=Effect.CreateEffect(c)
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
			tc:RegisterEffect(e1)
		end
	end
end
--②
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	if s.cl_nv(tp) then return false end
	return Duel.IsExistingMatchingCard(s.idolcard,tp,LOCATION_MZONE+LOCATION_SZONE,0,1,nil)
end
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
end