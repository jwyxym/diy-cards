-- id: 23200130
-- 卡名：诺亚 神域
-- 类型：魔法 / 场地 (或者永续)

local s,id=GetID()

function s.initial_effect(c)
    -- 允许发动
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「诺亚<神>」怪兽不能被作为效果对象。
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET) -- 改为“不能成为对象”
    e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    -- 如果是场地魔法，请加上 LOCATION_FZONE；如果是通常魔陷区，保持原样即可
    e1:SetRange(LOCATION_SZONE+LOCATION_FZONE) 
    e1:SetTargetRange(LOCATION_MZONE,0)
    e1:SetTarget(s.tgtfilter)
    e1:SetValue(aux.tgoval) -- 只防对方取对象
    c:RegisterEffect(e1)

    -- ②：自己怪兽区域表侧表示的「诺亚」怪兽从场上离开的场合发动。从卡组把1只「诺亚」怪兽加入手卡。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_LEAVE_FIELD)
    e2:SetRange(LOCATION_SZONE+LOCATION_FZONE)
    e2:SetProperty(EFFECT_FLAG_DELAY) -- 删掉了 DAMAGE_STEP，因为检索一般不在伤判发
    e2:SetCountLimit(1,id)
    e2:SetCondition(s.thcon)
    e2:SetTarget(s.thtg)
    e2:SetOperation(s.thop)
    c:RegisterEffect(e2)
    
    -- ② 补丁：防止作为素材、解放时因为丢失表示形式而不触发
    local e3=e2:Clone() e3:SetCode(EVENT_BE_MATERIAL) c:RegisterEffect(e3)
    local e4=e2:Clone() e4:SetCode(EVENT_RELEASE) c:RegisterEffect(e4)
    local e5=e2:Clone() e5:SetCode(EVENT_TO_GRAVE) c:RegisterEffect(e5)
end

-- ① 目标限制：自己场上表侧表示的「诺亚<神>」(0x1232)
function s.tgtfilter(e,c)
    return c:IsFaceup() and c:IsSetCard(0x1232) and c:IsType(TYPE_MONSTER)
end

-- ② 离场判定：去掉了 IsPreviousPosition 的依赖
function s.leavefilter(c, tp)
    return c:IsPreviousLocation(LOCATION_MZONE) 
        and c:IsPreviousControler(tp) 
        and c:IsPreviousSetCard(0x232) -- 只认诺亚字段
end

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(s.leavefilter,1,nil,tp)
end

-- ② 检索过滤
function s.thfilter(c)
    return (c:IsSetCard(0x232) or c:IsSetCard(0x1232)) 
        and c:IsType(TYPE_MONSTER) 
        and c:IsAbleToHand()
end

-- ② 目标判定
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

-- ② 处理
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end