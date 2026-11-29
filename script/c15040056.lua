-- 曾被称作“千早爱音”的容器
-- ID: 15040056
-- 「蛆之诗」(15040057) 相关
-- 「千早爱音」字段：0xb12
local s,id=GetID()
function s.initial_effect(c)
    -- 增加卡名记述声明（使其视作有「蛆之诗」记述，能被相关效果检索/识别）
    aux.AddCodeList(c,15040057)

    -- ① 召唤·特殊召唤成功时，从卡组送墓1张「蛆之诗」作为cost，检索1只不死族以外的记述怪兽
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
    local e2=e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)

    -- ② 这个回合有仪式怪兽送去墓地的场合，结束阶段发动，这张卡回到手卡
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_TOHAND)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_PHASE+PHASE_END)
    e3:SetRange(LOCATION_GRAVE)
    e3:SetCountLimit(1,id+1000)
    e3:SetCondition(s.retcon)
    e3:SetTarget(s.rettg)
    e3:SetOperation(s.retop)
    c:RegisterEffect(e3)

    -- ③ 作为仪式素材被送去墓地的场合，赋予那只昆虫族仪式怪兽效果
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
    e4:SetCode(EVENT_BE_MATERIAL)
    e4:SetCondition(s.bmcon)
    e4:SetOperation(s.bmop)
    c:RegisterEffect(e4)

    -- 全局监听仪式怪兽送墓
    if not s.global_check then
        s.global_check=true
        local ge1=Effect.CreateEffect(c)
        ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
        ge1:SetCode(EVENT_TO_GRAVE)
        ge1:SetOperation(s.checkop)
        Duel.RegisterEffect(ge1,0)
    end
end

-- ③ 作为仪式素材的条件：被用于仪式召唤且召唤的是昆虫族怪兽
function s.bmcon(e,tp,eg,ep,ev,re,r,rp)
    local rc=e:GetHandler():GetReasonCard()
    return r==REASON_RITUAL and rc and rc:IsRace(RACE_INSECT)
end

-- ③ 赋予效果的操作
function s.bmop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local rc=c:GetReasonCard()
    if not rc then return end

    -- ① 卡名在场上也当作「曾被称为“千早爱音”的容器」使用
    local e1=Effect.CreateEffect(rc)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_ADD_CODE)
    e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    e1:SetValue(15040056)
    e1:SetReset(RESET_EVENT+RESETS_STANDARD)
    rc:RegisterEffect(e1,true)

    -- ② 1回合1次，除外状态1张「千早爱音」卡回到墓地，检索记述「蛆之诗」的卡
    local e2=Effect.CreateEffect(rc)
    e2:SetDescription(aux.Stringid(15040056, 2))
    e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SEARCH+CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCountLimit(1)
    e2:SetTarget(s.gtg)
    e2:SetOperation(s.gop)
    rc:RegisterEffect(e2,true)
end

-- 监听全局
function s.chkfilter(c)
    return c:IsType(TYPE_RITUAL) and c:IsLocation(LOCATION_GRAVE)
end
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
    if eg:IsExists(s.chkfilter,1,nil) then
        Duel.RegisterFlagEffect(0,id,RESET_PHASE+PHASE_END,0,1)
        Duel.RegisterFlagEffect(1,id,RESET_PHASE+PHASE_END,0,1)
    end
end

-- ① cost：从卡组把1张「蛆之诗」送去墓地
function s.costfilter(c)
    return c:IsCode(15040057) and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil)
    Duel.SendtoGrave(g,REASON_COST)
end

-- ① 检索对象：不死族以外的、有「蛆之诗」记述的怪兽
function s.thfilter(c)
    return aux.IsCodeListed(c,15040057) and c:IsType(TYPE_MONSTER) 
        and not c:IsRace(RACE_ZOMBIE) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end

-- ① 操作：加入手卡
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end

-- ② 条件：本回合有仪式怪兽送去墓地
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetFlagEffect(tp,id)>0
end

-- ② 目标
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToHand() end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end

-- ② 操作：加入手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
    end
end

-- ③ 获得效果：目标检查
function s.gtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and chkc:IsSetCard(0xb12) and chkc:IsAbleToGrave() end
    if chk==0 then return Duel.IsExistingTarget(function(c) return c:IsSetCard(0xb12) and c:IsAbleToGrave() end,tp,LOCATION_REMOVED,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectTarget(tp,function(c) return c:IsSetCard(0xb12) and c:IsAbleToGrave() end,tp,LOCATION_REMOVED,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

-- ③ 获得效果：操作处理
function s.gop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.SendtoGrave(tc,REASON_EFFECT)
        local g=Duel.GetMatchingGroup(function(c) return aux.IsCodeListed(c,15040057) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,nil)
        if #g>0 then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
            local sg=g:Select(tp,1,1,nil)
            if #sg>0 then
                Duel.SendtoHand(sg,nil,REASON_EFFECT)
                Duel.ConfirmCards(1-tp,sg)
            end
        end
    end
end