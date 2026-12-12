-- 十二星天·薇尔可
-- id: 71000326
-- setcode: 0x3e14

local s, id = GetID()
local SET_ZODIAC = 0x3e14

function s.initial_effect(c)
    -- ①：自己场上有12星或12阶怪兽存在的场合，这张卡可以不用解放作召唤。用这个方法召唤成功的场合，直到回合结束时自己不是12星怪兽不能从手卡特殊召唤。
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0)) -- 【核心修复】加上这行，就不会显示问号了
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_SUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE + EFFECT_FLAG_UNCOPYABLE)
    e1:SetCondition(s.sumcon)
    e1:SetOperation(s.sumop)
    c:RegisterEffect(e1)

    -- ②：以自己场上1张卡为对象才能发动。那张卡在这个回合不会被效果破坏。这个效果在对方回合也能发动。
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1, id)
    e2:SetTarget(s.protg)
    e2:SetOperation(s.proop)
    c:RegisterEffect(e2)
end

function s.cfilter(c)
    return c:IsFaceup() and (c:IsLevel(12) or c:IsRank(12))
end

-- ① 无解放通召条件与操作
function s.sumcon(e, c)
    if c == nil then return true end
    local tp = c:GetControler()
    return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
        and Duel.IsExistingMatchingCard(s.cfilter, tp, LOCATION_MZONE, 0, 1, nil)
end

function s.sumop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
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

-- ② 赋予不被效果破坏
function s.protg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chk == 0 then
        return Duel.IsExistingTarget(nil, tp, LOCATION_ONFIELD, 0, 1, nil)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
    Duel.SelectTarget(tp, nil, tp, LOCATION_ONFIELD, 0, 1, 1, nil)
end

function s.proop(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        local e1 = Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
        e1:SetRange(LOCATION_ONFIELD)
        e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
        e1:SetValue(1)
        e1:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
        tc:RegisterEffect(e1)
    end
end