-----------------------------------------------------------------------------------------------------------------------------------------
-- GIVEBANK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GiveBank(Passport, Amount)
    local Source = vRP.Source(parseInt(Passport))
    if parseInt(Amount) > 0 then
        vRP.Query("characters/addBank", { Passport = parseInt(Passport), amount = parseInt(Amount) })
        if CreativeBank then
            exports.bank:AddTransactions(Passport, "entry", parseInt(Amount))
        end
        if Characters[Source] then
            Characters[Source].bank = Characters[Source].bank + parseInt(Amount)
            TriggerClientEvent("itensNotify", Source, { "-","dollars",parseFormat(Amount),"Dólares" })
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEBANK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemoveBank(Passport, Amount)
    local Source = vRP.Source(parseInt(Passport))
    if parseInt(Amount) > 0 then
        vRP.Query("characters/remBank", { Passport = parseInt(Passport), amount = parseInt(Amount) })
        if CreativeBank then
            exports.bank:AddTransactions(Passport, "exit", parseInt(Amount))
        end
        if Characters[Source] then
            Characters[Source].bank = Characters[Source].bank - parseInt(Amount)
            if 0 > Characters[Source].bank then
                Characters[Source].bank = 0
            end
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETBANK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetBank(source)
    if Characters[source] then
        return Characters[source].bank
    end
    return 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETFINE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetFine(source)
    if Characters[source] then
        return Characters[source].fines
    end
    return 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GIVEFINE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GiveFine(Passport, Amount)
    local Source = vRP.Source(Passport)
    if parseInt(Amount) > 0 then
        vRP.Query("characters/addFines", { id = Passport, fines = parseInt(Amount) })
        if Characters[Source] then
            Characters[Source].fines = Characters[Source].fines + parseInt(Amount)
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEFINE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemoveFine(Passport, Amount)
    local Source = vRP.Source   (parseInt(Passport))
    if parseInt(Amount) > 0 then
        vRP.Query("characters/removeFines", { id = parseInt(Passport), fines = parseInt(Amount) })
        if Characters[Source] then
            Characters[Source].fines = Characters[Source].fines - parseInt(Amount)
            if 0 > Characters[Source].fines then
                Characters[Source].fines = 0
            end
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PAYMENTGEMS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.PaymentGems(Passport, Amount)
    local Source = vRP.Source   (parseInt(Passport))
    if parseInt(Amount) > 0 and Characters[Source] and parseInt(Amount) <= vRP.UserGemstone(Characters[Source].license) then
        vRP.Query("accounts/RemoveGems", { license = Characters[Source].license, gems = parseInt(Amount) })
        TriggerClientEvent("hud:RemoveGems", Source, (parseInt(Amount)))
        return true
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PAYMENTBANK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.PaymentBank(Passport, Amount, IgnoreLimit)
    local Source = vRP.Source(parseInt(Passport))
    if parseInt(Amount) > 0 and Characters[Source] then
        if CreativeBank and not IgnoreLimit then
            if not (Characters[Source].spending + parseInt(Amount) <= Characters[Source].cardlimit) then
                TriggerClientEvent("Notify", Source, "amarelo", "Limite insuficiente no cartão.", 10000)
                return false
            end
            if parseInt(Amount) <= Characters[Source].bank then
                vRP.UpgradeSpending(parseInt(Passport), parseInt(Amount))
                vRP.RemoveBank(parseInt(Passport), parseInt(Amount), Source)
                TriggerClientEvent("itensNotify", Source, { "-","dollars",parseFormat(amount),"Dólares" })
                return true
            end
        elseif parseInt(Amount) <= Characters[Source].bank then
            vRP.RemoveBank(parseInt(Passport), parseInt(Amount), (Source))
            TriggerClientEvent("itensNotify", Source, { "-","dollars",parseFormat(amount),"Dólares" })
            return true
        end
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PAYMENTFULL
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.PaymentFull(Passport, Amount, IgnoreLimit)
    local UserId = parseInt(Passport)
    local Source = vRP.Source(UserId)
    if parseInt(Amount) > 0 then
        if CreativeBank then
            local item = vRP.InventoryItemAmount(UserId, "creditcard")[1]
            if vRP.InventoryItemAmount(UserId, "creditcard")[2] >= 1 then
                if vRP.Query("dependents/Check", { Passport = UserId, Dependent = splitString(item, "-")[2] })[1] then
                    if not vRP.Identity(splitString(item, "-")[2]) then
                        return false
                    end
                    if not IgnoreLimit then
                        if not (vRP.Identity(splitString(item, "-")[2]).spending + parseInt(Amount) <= vRP.Identity(splitString(item, "-")[2]).cardlimit) then
                            TriggerClientEvent("Notify", Source, "amarelo", "Limite insuficiente no cartão.", 10000)
                            return false
                        end
                        if parseInt(Amount) <= vRP.Identity(splitString(item, "-")[2]).bank then
                            vRP.UpgradeSpending(splitString(item, "-")[2], parseInt(Amount))
                            vRP.RemoveBank(splitString(item, "-")[2], parseInt(Amount), Source)
                            TriggerClientEvent("itensNotify", Source, {"-","dollars",parseFormat(amount),"Dólares" })
                            return true
                        end
                    elseif parseInt(Amount) <= vRP.Identity(splitString(item, "-")[2]).bank then
                        vRP.RemoveBank(splitString(item, "-")[2], parseInt(Amount), Source)
                        TriggerClientEvent("itensNotify", Source, { "-","dollars",parseFormat(amount),"Dólares" })
                        return true
                    end
                else
                    TriggerClientEvent("Notify", Source, "amarelo", "Cartão bloqueado.", 5000)
                    vRP.RemoveItem(UserId, item, 1, false)
                end
            end
        elseif vRP.TakeItem(UserId, "dollars", parseInt(Amount), true) then
            return true
        else
            return vRP.PaymentBank(UserId, parseInt(Amount))
        end
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- WITHDRAWCASH
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.WithdrawCash(Passport, Amount)
    local Source = vRP.Source(parseInt(Passport))
    if parseInt(Amount) > 0 and Characters[Source] and parseInt(Amount) <= Characters[Source].bank then
        vRP.GenerateItem(parseInt(Passport), "dollars", parseInt(Amount), true)
        vRP.RemoveBank(parseInt(Passport), parseInt(Amount), (Source))
        return true
    end
    return false
end
