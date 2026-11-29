local s,id=GetID()
local SET_TALISMAN=0x9ce1

function s.filter(c)
    return true
end

function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_TO_GRAVE)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCondition(s.thcon)
    e2:SetTarget(s.thtg)
    e2:SetOperation(s.thop)
    c:RegisterEffect(e2)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() end
    if chk==0 then
        return Duel.IsExistingTarget(s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler())
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=Duel.GetFirstTarget()
    if not c:IsRelateToEffect(e) or not tc or not tc:IsRelateToEffect(e) then return end

    -- 包含了魔陷区和灵摆区（P区）
    local is_own_szone = tc:IsControler(tp) and (tc:IsLocation(LOCATION_SZONE) or tc:IsLocation(LOCATION_PZONE))
    
    -- 改用 bit.band 防止报错，并且兼容里侧盖放怪兽的判断
    local is_orig_monster = (bit.band(tc:GetOriginalType(), TYPE_MONSTER) ~= 0)
    local is_monster = tc:IsType(TYPE_MONSTER) or tc:IsType(TYPE_PENDULUM) or is_orig_monster
    local is_talisman = tc:IsSetCard(SET_TALISMAN)
    
    local is_not_abyss = not tc:IsCode(id)

    -- 只有破坏“自己魔陷区/P区的、非天书深渊的卡”时，才设置标记
    if is_own_szone and is_not_abyss then
        Duel.RegisterFlagEffect(tp, id, RESET_PHASE+PHASE_END, 0, 1)
    end

    -- 按照主人的要求：先破坏天书深渊自己
    Duel.Destroy(c, REASON_EFFECT)
    -- 再破坏取对象的卡
    local ct = Duel.Destroy(tc, REASON_EFFECT)

    if ct == 0 then return end

    -- 如果破坏了魔陷区/P区的怪兽卡或护符卡，扣400血
    if is_own_szone and (is_monster or is_talisman) then
        Duel.Damage(1-tp,400,REASON_EFFECT)
    end
end

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
    -- 只要标记在，就能回收
    return Duel.GetFlagEffect(tp,id) > 0
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToHand() end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,c)
    end
    -- 触发后立即清除标记，实现“一次炸卡只能回收1次”
    Duel.ResetFlagEffect(tp, id)
end