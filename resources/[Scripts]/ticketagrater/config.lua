Config = {}

-- Framework (ESX ou QB)
Config.Framework = 'ESX' -- 'ESX' ou 'QB'

-- Inventaire (pour ox_inventory, mettre true)
Config.UseOxInventory = true -- true si vous utilisez ox_inventory, false pour l'inventaire par défaut

-- Nom de l'item dans la base de données
Config.ItemName = 'ticket_gratter'

-- Types de tickets disponibles
Config.TicketTypes = {
    ['ticket_bronze'] = {
        label = 'Ticket Bronze',
        price = 50,
        color = '#CD7F32',
        rewards = {
            {money = 0, chance = 40, label = 'Rien'}, -- 40% de perdre
            {item = 'bread', amount = 5, chance = 20, label = '5x Pain'},
            {item = 'water', amount = 5, chance = 15, label = '5x Eau'},
            {money = 100, chance = 15, label = '100€'},
            {money = 250, chance = 8, label = '250€'},
            {item = 'spray', amount = 1, chance = 2, label = 'Spray'},
        }
    },
    ['ticket_argent'] = {
        label = 'Ticket Argent',
        price = 200,
        color = '#C0C0C0',
        rewards = {
            {money = 0, chance = 30, label = 'Rien'}, -- 30% de perdre
            {money = 300, chance = 25, label = '300€'},
            {money = 500, chance = 18, label = '500€'},
            {item = 'lockpick', amount = 3, chance = 12, label = '3x Kit de Crochetage'},
            {money = 1000, chance = 11, label = '1000€'},
            {money = 1500, chance = 2, label = '1500€'},
        }
    },
    ['ticket_or'] = {
        label = 'Ticket Or',
        price = 500,
        color = '#FFD700',
        rewards = {
            {money = 0, chance = 20, label = 'Rien'}, -- 20% de perdre
            {money = 1000, chance = 30, label = '1000€'},
            {money = 2500, chance = 24, label = '2500€'},
            {money = 5000, chance = 1, label = '5000€'},
            {money = 1000, chance = 2, label = '1000€'},
        }
    },
    ['ticket_diamant'] = {
        label = 'Ticket Diamant',
        price = 1500,
        color = '#B9F2FF',
        rewards = {
            {money = 0, chance = 15, label = 'Rien'}, -- 15% de perdre
            {money = 2500, chance = 33, label = '2500€'},
            {money = 3000, chance = 22, label = '3000€'},
            {money = 5000, chance = 20, label = '5000€'},
            {money = 6500, chance = 6, label = '6500€'},
            {money = 10000, chance = 1, label = '10000€'},
        }
    }
}

-- Commandes
Config.Commands = {
    gratter = 'gratter', -- Commande pour gratter un ticket
    acheter = 'acheterticket', -- Commande pour acheter un ticket
}

-- Activer/Désactiver l'achat de tickets via commande
Config.AllowBuyCommand = false -- false = désactivé (utiliser items uniquement), true = activé

-- Notifications
Config.Notifications = {
    noTicket = 'Vous n\'avez pas de ticket à gratter',
    ticketUsed = 'Vous grattez votre ticket...',
    rewardMoney = 'Vous avez gagné %s€',
    rewardItem = 'Vous avez gagné %s',
    rewardVehicle = 'Félicitations ! Vous avez gagné un véhicule : %s',
    noReward = 'Dommage, vous n\'avez rien gagné cette fois',
    ticketPurchased = 'Vous avez acheté un %s pour %s€',
    notEnoughMoney = 'Vous n\'avez pas assez d\'argent',
    invalidTicketType = 'Type de ticket invalide',
}

-- Sons
Config.Sounds = {
    scratch = true, -- Activer le son de grattage
    win = true, -- Activer le son de victoire
    lose = true, -- Activer le son de défaite
}

-- Animation de grattage
Config.ScratchAnimation = {
    duration = 3000, -- Durée en ms
    revealDelay = 500, -- Délai avant de révéler chaque case
}

-- Logs Discord (optionnel)
Config.DiscordLogs = {
    enabled = true,
    webhook = 'https://discord.com/api/webhooks/1467710142383390740/xR_mOz9ObVGpl5ZJRxfR68I9ZFOBzwuFwdc0qsSd_ew_5EynUvcBRtHXuqqivUxaMuqR',
    color = 3447003,
}

