-- 蛆之诗
-- ID: 15040057
-- 仪式魔法
local s,id=GetID()
function s.initial_effect(c)
    -- ① 仪式召唤：除外手卡·场上·墓地的怪兽作为素材，从手卡·墓地仪式召唤昆虫族仪式怪兽
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.rittg)
    e1:SetOperation(s.ritop)
    c:RegisterEffect(e1)

    -- ② 墓地存在，自己场上特召光属性怪兽时回到手卡（1回合1次）
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id)
    e2:SetCondition(s.retcon)
    e2:SetTarget(s.rettg)
    e2:SetOperation(s.retop)
    c:RegisterEffect(e2)
end

-- ① 仪式怪兽过滤：手卡·墓地的昆虫族仪式怪兽
function s.ritfilter(c)
    return c:IsType(TYPE_RITUAL) and c:IsType(TYPE_MONSTER) and c:IsRace(RACE_INSECT)
        and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_GRAVE))
end

-- ① 素材过滤：手卡·场上（表侧）·墓地的怪兽
function s.mtfilter(c)
    return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
        and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_GRAVE) or (c:IsLocation(LOCATION_MZONE) and c:IsFaceup()))
end

-- ① 目标检查：只判断仪式怪兽与素材等级
function s.rittg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local rg=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil)
        if #rg==0 then return false end
        local mg=Duel.GetMatchingGroup(s.mtfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
        if #mg==0 then return false end

        local tc=rg:GetFirst()
        while tc do
            local sum=0
            local mt=mg:GetFirst()
            while mt do
                if mt~=tc then
                    sum=sum+mt:GetLevel()
                end
                mt=mg:GetNext()
            end
            if sum>=tc:GetLevel() then
                return true
            end
            tc=rg:GetNext()
        end
        return false
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end

-- ① 操作
function s.ritop(e,tp,eg,ep,ev,re,r,rp)
    -- 选择仪式怪兽
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local rg=Duel.SelectMatchingCard(tp,s.ritfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil)
    local rc=rg:GetFirst()
    if not rc then return end
    local rlv=rc:GetLevel()

    -- 获取素材池并剔除仪式怪兽自身
    local mg=Duel.GetMatchingGroup(s.mtfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
    mg:RemoveCard(rc)

    -- 逐一选择素材，达到等级即停
    local mat=Group.CreateGroup()
    local sum=0
    while sum < rlv do
        local avail=mg:Filter(function(c) return not mat:IsContains(c) end,nil)
        if #avail==0 then return end
        
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
        local tc=avail:Select(tp,1,1,nil):GetFirst()
        if not tc then return end
        
        mat:AddCard(tc)
        sum=sum+tc:GetLevel()
    end
    
    -- 执行仪式召唤手续
    rc:SetMaterial(mat)
    Duel.Remove(mat,POS_FACEUP,REASON_MATERIAL+REASON_RITUAL)
    
    if Duel.SpecialSummon(rc, SUMMON_TYPE_RITUAL, tp, tp, true, false, POS_FACEUP)>0 then
        rc:CompleteProcedure()
    end
end

-- ② 条件：自己场上有光属性怪兽特殊召唤
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(s.chkfilter,1,nil,tp)
end
function s.chkfilter(c,tp)
    return c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsAttribute(ATTRIBUTE_LIGHT)
end

-- ② 目标
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToHand() end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end

-- ② 操作：回到手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
    end
end