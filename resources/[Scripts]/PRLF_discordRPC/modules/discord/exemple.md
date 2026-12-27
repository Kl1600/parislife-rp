# Documentation & Exemples pour `Discord.sendLog`

La fonction `Discord.sendLog` a été améliorée pour supporter de multiples formats d'envoi vers un Webhook Discord.

## 1. Méthode Classique (Ancien format - Rétrocompatible)
Cette méthode est conservée pour la compatibilité avec vos anciens scripts.
**Syntaxe :** `Discord.sendLog(webhook, titre, message, couleur, footer, icone)`

```lua
local webhook = Config.Webhooks.jobs
local color = 0x1A6FBF

Discord.sendLog(
    webhook, 
    "💼 Changement de Métier", 
    "Le joueur **Ryze** a été promu Lieutenant.", 
    color, 
    "ParisLife RP • Logs Emplois", 
    "https://lien-vers-icone.png"
)
```

## 2. Méthode "Message Simple" (Nouveau)
Idéal si vous voulez envoyer une simple phrase ou un texte brut dans un embed prédéfini, sans forcément avoir de titre au-dessus.
**Syntaxe :** `Discord.sendLog(webhook, message_texte, nil, couleur, footer, icone)`

```lua
local webhook = Config.Webhooks.system

-- Envoi d'un message simple avec la couleur par défaut (rouge)
Discord.sendLog(webhook, "✅ Le serveur vient de redémarrer avec succès.")

-- Envoi d'un message simple avec une couleur personnalisée (vert = 0x00FF00)
-- Notez le 'nil' pour ignorer l'ancien paramètre message
Discord.sendLog(webhook, "✅ Le serveur vient de redémarrer avec succès.", nil, 0x00FF00)
```

## 3. Méthode "Embed Personnalisé" (Avancé)
Si vous voulez avoir le contrôle total sur l'embed (ajouter des colonnes/champs, une image, etc.) en fournissant directement un objet (`table` Lua).
**Syntaxe :** `Discord.sendLog(webhook, table)`

```lua
local webhook = Config.Webhooks.admin

local customEmbed = {
    title = "🚨 Alerte Admin",
    description = "Un joueur est suspecté de triche.",
    color = 16711680, -- ou 0xFF0000
    fields = {
        { name = "Joueur", value = "Ryze", inline = true },
        { name = "ID", value = "15", inline = true },
        { name = "Raison", value = "Speedhack détecté", inline = false }
    },
    thumbnail = {
        url = "https://lien-image.png"
    }
}

Discord.sendLog(webhook, customEmbed)
```

## 4. Méthode "Payload Complet" (Expert)
Permet de modifier l'apparence du Bot Discord lui-même sur ce message précis (son nom, son avatar, le texte au dessus de l'embed) ou d'envoyer plusieurs embeds d'un coup.

```lua
local webhook = Config.Webhooks.system

local customPayload = {
    username = "ParisLife Anti-Cheat",
    avatar_url = "https://lien-avatar-anticheat.png",
    content = "@here Une action immédiate est requise !", -- Message (mention) en dehors de l'embed
    embeds = {
        {
            title = "Alerte 1",
            description = "Détails de l'alerte 1",
            color = 16711680
        },
        {
            title = "Alerte 2",
            description = "Détails de l'alerte 2",
            color = 16753920
        }
    }
}

Discord.sendLog(webhook, customPayload)
```
