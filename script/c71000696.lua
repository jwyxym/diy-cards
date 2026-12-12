-- 十二时辰·永恒与永远之时
-- id: 71000696
-- setcode: 0x3e16

local s, id = GetID()
local SET_ZODIAC = 0x3e16

function s.initial_effect(c)
    -- 本回合「十二时辰」怪兽回到卡组的数量统计
    if not s.global_check then
        s.global_check = true
        local ge1 = Effect.GlobalEffect()
        ge1:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_CONTINUOUS)
        ge1:SetCode(EVENT_TO_DECK)
        ge1:SetOperation(s.countop)
        Duel.RegisterEffect(ge1, 0)
    end

    -- 让这张卡能正常发动
    local e0 = Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- 这个回合有「十二时辰」怪兽回到卡组时，可以从手卡发动
    local eh = Effect.CreateEffect(c)
    eh:SetType(EFFECT_TYPE_SINGLE)
    eh:SetCode(EFFECT_TRAP_ACT_IN_HAND)
    eh:SetCondition(s.handcon)
    c:RegisterEffect(eh)

    -- ① 本回合回到卡组的数量决定效果
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_QUICK_O)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.con1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 其它「十二时辰」魔陷：不被取对象、不被效果破坏
    -- 兼容不同内核传参（可能是 (卡) / (效果, 卡) / nil），且不依赖 IsFaceup
    local function ascard(x)
        if x == nil then return nil end
        local t = type(x)
        if t ~= "userdata" and t ~= "table" then return nil end
        local ok = pcall(function() return x:IsCode(0) end)
        if ok then return x end
        return nil
    end

    local function protfilter(a, b)
        local tc = ascard(a) or ascard(b)
        if not tc then return false end
        return tc:IsSetCard(0x3e16)
            and tc:IsType(TYPE_SPELL + TYPE_TRAP)
            and not tc:IsCode(71000696)
    end

    local e2 = Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
    e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    e2:SetRange(LOCATION_SZONE)
    e2:SetTargetRange(LOCATION_SZONE, 0)
    e2:SetTarget(protfilter)
    e2:SetValue(s.tgoval)
    c:RegisterEffect(e2)

    local e3 = Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    e3:SetRange(LOCATION_SZONE)
    e3:SetTargetRange(LOCATION_SZONE, 0)
    e3:SetTarget(protfilter)
    e3:SetValue(s.indesval)
    c:RegisterEffect(e3)

    -- ③ 作为送去墓地·除外的代替，这张卡回到卡组
    local r1 = Effect.CreateEffect(c)
    r1:SetType(EFFECT_TYPE_SINGLE)
    r1:SetCode(EFFECT_TO_GRAVE_REDIRECT)
    r1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    r1:SetValue(LOCATION_DECK)
    c:RegisterEffect(r1)

    local r2 = Effect.CreateEffect(c)
    r2:SetType(EFFECT_TYPE_SINGLE)
    r2:SetCode(EFFECT_REMOVE_REDIRECT)
    r2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    r2:SetValue(LOCATION_DECK)
    c:RegisterEffect(r2)

    -- 回到卡组后洗切
    local e_sh = Effect.CreateEffect(c)
    e_sh:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_CONTINUOUS)
    e_sh:SetCode(EVENT_TO_DECK)
    e_sh:SetOperation(s.shuffleop)
    c:RegisterEffect(e_sh)
end

-- ========== 统计 ==========
function s.countop(e, tp, eg, ep, ev, re, r, rp)
    local c = eg:GetFirst()
    while c do
        if c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
            and c:IsPreviousLocation(LOCATION_MZONE) then
            Duel.RegisterFlagEffect(c:GetControler(), id, RESET_PHASE + PHASE_END, 0, 1)
        end
        c = eg:GetNext()
    end
end

function s.handcon(e, tp)
    return Duel.GetFlagEffect(tp, id) > 0
end

-- ========== ① ==========
function s.con1(e, tp, eg, ep, ev, re, r, rp)
    return Duel.GetFlagEffect(tp, id) > 0
end

function s.stfilter(c)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_CONTINUOUS)
        and (c:IsType(TYPE_SPELL) or c:IsType(TYPE_TRAP)) and not c:IsCode(id)
end

function s.spfilter(c, e, tp)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
        and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end

function s.tg1(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetFlagEffect(tp, id) > 0
    end
end

function s.op1(e, tp, eg, ep, ev, re, r, rp)
    local n = Duel.GetFlagEffect(tp, id)
    if n < 1 then return end

    -- ●1只：从卡组选1张「十二时辰」永续魔陷表侧放置
    if Duel.GetLocationCount(tp, LOCATION_SZONE) > 0
        and Duel.IsExistingMatchingCard(s.stfilter, tp, LOCATION_DECK, 0, 1, nil) then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TOFIELD)
        local g = Duel.SelectMatchingCard(tp, s.stfilter, tp, LOCATION_DECK, 0, 1, 1, nil)
        if #g > 0 then
            Duel.MoveToField(g:GetFirst(), tp, tp, LOCATION_SZONE, POS_FACEUP, true)
        end
    end

    -- ●2只：从卡组把1只「十二时辰」怪兽特殊召唤
    if n >= 2 and Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
        and Duel.IsExistingMatchingCard(s.spfilter, tp, LOCATION_DECK, 0, 1, nil, e, tp) then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
        local g = Duel.SelectMatchingCard(tp, s.spfilter, tp, LOCATION_DECK, 0, 1, 1, nil, e, tp)
        if #g > 0 then
            Duel.SpecialSummon(g, 0, tp, tp, false, false, POS_FACEUP)
        end
    end

    -- ●3只以上：自己场上「十二时辰」怪兽攻守上升1200
    if n >= 3 then
        Duel.BreakEffect()
        local mg = Duel.GetMatchingGroup(s.zmon, tp, LOCATION_MZONE, 0, nil)
        local tc = mg:GetFirst()
        while tc do
            local e1 = Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_UPDATE_ATTACK)
            e1:SetValue(1200)
            e1:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
            tc:RegisterEffect(e1)
            local e2 = Effect.CreateEffect(e:GetHandler())
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_UPDATE_DEFENSE)
            e2:SetValue(1200)
            e2:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
            tc:RegisterEffect(e2)
            tc = mg:GetNext()
        end
    end
end

function s.zmon(c)
    return c:IsFaceup() and c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
end

-- ========== ② ==========
-- 只挡对方的效果
function s.tgoval(e, re, rp)
    if not e or not e.GetHandler then return false end
    local c = e:GetHandler()
    if not c or rp == nil then return false end
    return rp ~= c:GetControler()
end

function s.indesval(e, re)
    if not e or not e.GetHandler or not re then return false end
    local c = e:GetHandler()
    local rc = re:GetHandler()
    if not c or not rc then return false end
    return rc:GetControler() ~= c:GetControler()
end

-- ========== 洗切 ==========
function s.shuffleop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    if not c then return end
    local p = c:GetControler()
    if p == 0 or p == 1 then
        Duel.ShuffleDeck(p)
    end
end
