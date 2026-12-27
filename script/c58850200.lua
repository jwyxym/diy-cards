local s,id=GetID()
local id_inf = 58850000
local id_rabbit = 58850200

function s.initial_effect(c)
    aux.AddCodeList(c, id_inf, id_rabbit)

    -- 卡片本身的发动条件（补齐target/op，防止老引擎空壳报错）
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    e0:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) return true end)
    e0:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) end)
    c:RegisterEffect(e0)

    -- 盖放的回合也能直接发动
    local eset=Effect.CreateEffect(c)
    eset:SetType(EFFECT_TYPE_SINGLE)
    eset:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
    eset:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    c:RegisterEffect(eset)

    -- ①：1回合1次，1速起动效果，主要阶段除外记述怪兽，发动后挂念动力·幻想魔自肃
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ②：1回合1次，有怪兽从除外状态特召时，解放念动力/幻想魔怪兽仪式召唤
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.con2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)

    -- ③：1回合1次，被除外的场合，表侧表示放置到场上
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_REMOVE)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCountLimit(1)
    e3:SetTarget(s.tg3)
    e3:SetOperation(s.op3)
    c:RegisterEffect(e3)
end

function s.splimit(e,c)
    return not (c:IsRace(RACE_PSYCHO) or c:IsRace(RACE_ILLUSION))
end
function s.reglimit(e,tp)
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
    e1:SetTargetRange(1,0)
    e1:SetTarget(s.splimit)
    e1:SetReset(RESET_PHASE+PHASE_END)
    Duel.RegisterEffect(e1,tp)
end

function s.rmfilter1(c)
    return c:IsType(TYPE_MONSTER) and (aux.IsCodeListed(c, id_rabbit) or c:IsCode(id_rabbit)) and c:IsAbleToRemove()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.rmfilter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
    -- 发动后念动力·幻想魔族自肃
    s.reglimit(e,tp)
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(function(c)
        return c:IsPreviousLocation(LOCATION_REMOVED)
    end,1,nil)
end
function s.ritfilter(c,e,tp)
    return c:IsType(TYPE_RITUAL) and (c:IsRace(RACE_PSYCHO) or c:IsRace(RACE_ILLUSION))
        and (c:IsLocation(LOCATION_GRAVE) or c:IsLocation(LOCATION_REMOVED))
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function s.matfilter(c)
    return (c:IsRace(RACE_PSYCHO) or c:IsRace(RACE_ILLUSION)) and c:GetLevel()>0
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.ritfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local tg=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
    if #tg==0 then return end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local rc=tg:Select(tp,1,1,nil):GetFirst()
    if not rc then return end

    local lv=rc:GetLevel()
    local mg=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
    mg:RemoveCard(rc)
    if mg:GetSum(Card.GetLevel)<lv then return end

    local sg=Group.CreateGroup()
    local sum=0
    while sum<lv do
        local fg=mg:Filter(function(c) return c:GetLevel()>0 end,nil)
        if #fg==0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
        local sel=fg:Select(tp,1,1,nil):GetFirst()
        if not sel then return end
        sg:AddCard(sel)
        mg:RemoveCard(sel)
        sum=sum+sel:GetLevel()
    end

    local gh=sg:Filter(Card.IsLocation,nil,LOCATION_HAND+LOCATION_MZONE)
    local gy=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
    if #gh>0 then Duel.Release(gh,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL) end
    if #gy>0 then Duel.Remove(gy,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL) end

    if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
        rc:CompleteProcedure()
    end
end

function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
    Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
end
function s.op3(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
        Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
    end
end