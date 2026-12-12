-- 霸王宝库·万灵药
-- id: 71000399
-- setcode: 0x3e15

local s, id = GetID()

function s.initial_effect(c)
    -- ①：以自己墓地最多3只12星或12阶怪兽为对象才能发动。
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_TODECK + CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1, id) -- 1回合只能发动1张
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end

-- 目标过滤器：墓地里的 12星 或 12阶 怪兽
function s.filter(c)
    return c:IsType(TYPE_MONSTER) and (c:IsLevel(12) or c:IsRank(12)) and c:IsAbleToDeck()
end

-- 目标选择：最多选 3 只
function s.target(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chk == 0 then
        return Duel.IsExistingTarget(s.filter, tp, LOCATION_GRAVE, 0, 1, nil)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TODECK)
    local g = Duel.SelectTarget(tp, s.filter, tp, LOCATION_GRAVE, 0, 1, 3, nil)
    Duel.SetOperationInfo(0, CATEGORY_TODECK, g, g:GetCount(), 0, 0)
end

-- 效果处理
function s.operation(e, tp, eg, ep, ev, re, r, rp)
    local tg = Duel.GetChainInfo(0, CHAININFO_TARGET_CARDS)
    if not tg then return end
    
    -- 获取当前还合法存在于墓地的对象卡
    local g = tg:Filter(Card.IsRelateToEffect, nil, e)
    if g:GetCount() == 0 then return end

    -- 如果刚好选择了 3 张，则询问是否从这3张里选1张加入手卡
    if g:GetCount() == 3 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 1)) then
            Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
            local sg = g:Select(tp, 1, 1, nil)
            if sg:GetCount() > 0 then
                local tc = sg:GetFirst()
                Duel.SendtoHand(tc, nil, REASON_EFFECT)
                Duel.ConfirmCards(1 - tp, tc)
                -- 将加入手卡的这张从要洗回卡组的组里剔除
                g:RemoveCard(tc)
            end
        end
    end

    -- 把剩下的卡洗回卡组
    if g:GetCount() > 0 then
        Duel.SendtoDeck(g, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    end
end