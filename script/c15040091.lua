-- 復仇的怒火
-- ID: 15040091
-- 反击陷阱卡
-- 「循环的扳机 千早爱音」(15040016)
-- 「无休止的噩梦」(15040030)
local s,id=GetID()
function s.initial_effect(c)
    -- 声明记述关系（用于判断场上的记述怪兽）
    aux.AddCodeList(c, 15040030)

    -- 全局监听：「循环的扳机 千早爱音」发动效果的回合打上Flag
    local e_chk=Effect.CreateEffect(c)
    e_chk:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e_chk:SetCode(EVENT_CHAINING)
    e_chk:SetOperation(s.chkop)
    Duel.RegisterEffect(e_chk,0)

    -- ① 自己场上的「循环的扳机 千早爱音」把效果发动过的回合，魔陷效果发动时才能发动。无效并破坏同纵列。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_CHAINING)
    e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
    e1:SetCountLimit(1,id) -- 与②共享1回合1次
    e1:SetCondition(s.negcon)
    e1:SetTarget(s.negtg)
    e1:SetOperation(s.negop)
    c:RegisterEffect(e1)

    -- ② 双方结束阶段，场上有特定怪兽时，这张卡盖放，离场除外。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SSET)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_PHASE+PHASE_END)
    e2:SetRange(LOCATION_GRAVE) -- 在墓地发动
    e2:SetCountLimit(1,id) -- 与①共享1回合1次
    e2:SetCondition(s.setcon)
    e2:SetTarget(s.settg)
    e2:SetOperation(s.setop)
    c:RegisterEffect(e2)
end

-- 全局监听：如果 15040016 发动了效果，记录当前玩家本回合发动过
function s.chkop(e,tp,eg,ep,ev,re,r,rp)
    if re:GetHandler():IsCode(15040016) then
        Duel.RegisterFlagEffect(tp, id+1, RESET_PHASE+PHASE_END, 0, 1)
    end
end

-- ① 条件：对方发动魔陷效果，且本回合自己发动过 15040016 的效果
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    if rp==tp then return false end
    if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return false end
    return Duel.GetFlagEffect(tp, id+1)>0 and Duel.IsChainNegatable(ev)
end

-- ① 目标检查：记录被无效卡的对象，不直接取列号
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    local tc=re:GetHandler()
    e:SetLabelObject(tc)
end

-- 辅助函数：计算卡片的绝对纵列 (0~4)
function s.getcol(c)
    local seq = c:GetSequence()
    local ctrl = c:GetControler()
    if seq < 5 then
        return (ctrl == 0) and seq or (4 - seq)
    elseif seq == 6 then
        return (ctrl == 0) and 0 or 4
    elseif seq == 7 then
        return (ctrl == 0) and 4 or 0
    end
    return -1
end

-- ① 操作：无效并破坏同纵列
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.NegateActivation(ev) then
        local tc = e:GetLabelObject()
        -- 如果被无效的卡在发动时存在于场上（占据纵列）
        if tc and tc:IsLocation(LOCATION_ONFIELD) then
            local col = s.getcol(tc)
            if col ~= -1 then
                -- 遍历全场，找出与这张卡同纵列的其他卡（包含它自身）
                local g=Duel.GetMatchingGroup(function(c) return c:IsLocation(LOCATION_ONFIELD) and s.getcol(c)==col end, tp, LOCATION_ONFIELD, LOCATION_ONFIELD, nil)
                if #g>0 then
                    Duel.BreakEffect()
                    Duel.Destroy(g, REASON_EFFECT)
                end
            end
        end
    end
end

-- ② 条件：场上存在「千早爱音」同调怪兽或「无休止的噩梦」记述怪兽
function s.fieldfilter(c)
    local is_anon_synchro = c:IsSetCard(0xb12) and c:IsType(TYPE_SYNCHRO)
    local is_nightmare_listed = aux.IsCodeListed(c, 15040030)
    return c:IsFaceup() and (is_anon_synchro or is_nightmare_listed)
end
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsExistingMatchingCard(s.fieldfilter, tp, LOCATION_MZONE, 0, 1, nil)
end

-- ② 目标
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end

-- ② 操作：盖放并赋予离场除外
function s.setop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and Duel.SSet(tp,c)~=0 then
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
        e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        e1:SetValue(LOCATION_REMOVED)
        c:RegisterEffect(e1)
    end
end