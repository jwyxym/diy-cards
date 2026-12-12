-- 十二星天·斯科皮乌斯
-- id: 71000351
-- setcode: 0x3e14

local s, id = GetID()
local SET_ZODIAC = 0x3e14

function s.initial_effect(c)
    -- ①：特召逻辑
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE + EFFECT_FLAG_CANNOT_DISABLE)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.spcon)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- ②：攻击宣言降攻防
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_ATTACK_ANNOUNCE)
    e2:SetCondition(s.atkcon)
    e2:SetTarget(s.atktg)
    e2:SetOperation(s.atkop)
    c:RegisterEffect(e2)
end

function s.zfilter(c)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
end

-- ========== ① 特召逻辑 ==========
function s.spcon(e, c)
    if c == nil then return true end
    local tp = c:GetControler()
    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return false end
    if not Duel.IsExistingMatchingCard(s.zfilter, tp, LOCATION_MZONE, 0, 1, nil) then
        return true
    end
    return Duel.CheckReleaseGroup(tp, s.zfilter, 1, nil)
end

function s.sptg(e, tp, eg, ep, ev, re, r, rp, chk, c)
    if chk == 0 then return true end
    local g = Duel.GetReleaseGroup(tp):Filter(s.zfilter, nil)
    if g:GetCount() > 0 then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_RELEASE)
        local sg = g:Select(tp, 1, 1, nil)
        if sg:GetCount() > 0 then
            sg:KeepAlive()
            e:SetLabelObject(sg)
            return true
        end
        return false
    end
    return true
end

function s.spop(e, tp, eg, ep, ev, re, r, rp, c)
    local sg = e:GetLabelObject()
    if sg then
        Duel.Release(sg, REASON_COST)
        sg:DeleteGroup()
    end
    
    local e_restrict = Effect.CreateEffect(c)
    e_restrict:SetType(EFFECT_TYPE_FIELD)
    e_restrict:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e_restrict:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e_restrict:SetTargetRange(1, 0)
    e_restrict:SetTarget(s.splimit)
    e_restrict:SetReset(RESET_PHASE + PHASE_END)
    Duel.RegisterEffect(e_restrict, tp)
end

function s.splimit(e, c, sump, sumtype, sumpos, targetp, se)
    if c:IsLocation(LOCATION_HAND) then
        return not c:IsLevel(12)
    end
    return false
end

-- ========== ② 攻击宣言降攻防 ==========
function s.atkcon(e, tp, eg, ep, ev, re, r, rp)
    local d = Duel.GetAttackTarget()
    -- 必须是对对方怪兽进行攻击宣言
    return d ~= nil and d:GetControler() == 1 - tp and d:IsType(TYPE_MONSTER)
end

function s.atktg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        local d = Duel.GetAttackTarget()
        return d ~= nil -- 只要目标存在即可发动
    end
    local d = Duel.GetAttackTarget()
    Duel.SetTargetCard(d)
end

function s.atkop(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_MZONE) then
        -- 攻击力下降500
        local e1 = Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(-500)
        e1:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
        tc:RegisterEffect(e1)
        
        -- 守备力下降500
        local e2 = Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_UPDATE_DEFENSE)
        e2:SetValue(-500)
        e2:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
        tc:RegisterEffect(e2)
    end
end