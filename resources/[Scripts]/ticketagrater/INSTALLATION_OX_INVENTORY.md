# 📦 Installation pour OX Inventory

## ⚠️ Important

Si vous utilisez **ox_inventory** au lieu de l'inventaire ESX/QBCore par défaut, suivez ces instructions supplémentaires.

---

## 🔧 Étape 1: Ajouter les Items dans ox_inventory

### 📁 Fichier: `ox_inventory/data/items.lua`

Ajoutez ces lignes dans le fichier `items.lua` :

```lua
['ticket_bronze'] = {
    label = 'Ticket Bronze',
    weight = 100,
    stack = true,
    close = true,
    description = 'Un ticket à gratter de niveau Bronze. Tentez votre chance pour gagner des récompenses !',
    client = {
        image = 'ticket_bronze.png',
    }
},

['ticket_argent'] = {
    label = 'Ticket Argent',
    weight = 100,
    stack = true,
    close = true,
    description = 'Un ticket à gratter de niveau Argent. De meilleures récompenses vous attendent !',
    client = {
        image = 'ticket_argent.png',
    }
},

['ticket_or'] = {
    label = 'Ticket Or',
    weight = 100,
    stack = true,
    close = true,
    description = 'Un ticket à gratter de niveau Or. Gros gains possibles !',
    client = {
        image = 'ticket_or.png',
    }
},

['ticket_diamant'] = {
    label = 'Ticket Diamant',
    weight = 100,
    stack = true,
    close = true,
    description = 'Un ticket à gratter de niveau Diamant. Le jackpot vous attend !',
    client = {
        image = 'ticket_diamant.png',
    }
},
```

---

## 🎨 Étape 2: Ajouter les Images (Optionnel mais recommandé)

### 📁 Dossier: `ox_inventory/web/images/`

Créez ou ajoutez des images PNG (512x512 recommandé) :
- `ticket_bronze.png`
- `ticket_argent.png`
- `ticket_or.png`
- `ticket_diamant.png`

**Si vous n'avez pas d'images**, le système fonctionnera quand même, mais sans icônes visuelles.

---

## 🔄 Étape 3: Redémarrer les Ressources

```bash
restart ox_inventory
restart ticketagrater
```

Ou redémarrez complètement le serveur.

---

## ✅ Étape 4: Vérification

### Test en jeu:

```
/acheterticket bronze
```

Si vous voyez l'erreur "Item data is undefined", c'est que l'item n'est pas correctement ajouté dans `ox_inventory/data/items.lua`.

---

## 🐛 Dépannage

### ❌ Erreur: "Item data for ticket_diamant is undefined"

**Cause:** L'item n'existe pas dans ox_inventory

**Solution:**
1. Vérifiez que vous avez bien ajouté les items dans `ox_inventory/data/items.lua`
2. Vérifiez la syntaxe (virgules, crochets, etc.)
3. Redémarrez ox_inventory: `/restart ox_inventory`
4. Testez à nouveau

### ❌ Les images ne s'affichent pas

**Solution:**
1. Vérifiez que les images sont dans `ox_inventory/web/images/`
2. Vérifiez que les noms correspondent exactement
3. Les images doivent être en format PNG
4. Redémarrez ox_inventory

### ❌ Les tickets ne s'utilisent pas

**Solution:**
1. Vérifiez que `close = true` est bien présent dans items.lua
2. Vérifiez que le script ticketagrater est bien démarré
3. Consultez les logs serveur pour les erreurs

---

## 📋 Exemple Complet

Voici un exemple complet de ce que vous devriez avoir dans `items.lua` :

```lua
return {
    -- ... autres items ...
    
    ['ticket_bronze'] = {
        label = 'Ticket Bronze',
        weight = 100,
        stack = true,
        close = true,
        description = 'Un ticket à gratter de niveau Bronze',
        client = {
            image = 'ticket_bronze.png',
        }
    },

    ['ticket_argent'] = {
        label = 'Ticket Argent',
        weight = 100,
        stack = true,
        close = true,
        description = 'Un ticket à gratter de niveau Argent',
        client = {
            image = 'ticket_argent.png',
        }
    },

    ['ticket_or'] = {
        label = 'Ticket Or',
        weight = 100,
        stack = true,
        close = true,
        description = 'Un ticket à gratter de niveau Or',
        client = {
            image = 'ticket_or.png',
        }
    },

    ['ticket_diamant'] = {
        label = 'Ticket Diamant',
        weight = 100,
        stack = true,
        close = true,
        description = 'Un ticket à gratter de niveau Diamant',
        client = {
            image = 'ticket_diamant.png',
        }
    },
    
    -- ... autres items ...
}
```

**⚠️ N'oubliez pas les virgules entre les items !**

---

## 🎯 Configuration du Script

Dans `config.lua`, configurez ces deux paramètres:

```lua
Config.Framework = 'ESX' -- ou 'QB' selon votre framework
Config.UseOxInventory = true -- IMPORTANT: Mettre true pour ox_inventory
```

**⚠️ IMPORTANT:** Les deux paramètres sont nécessaires car ox_inventory fonctionne avec ESX ou QBCore comme base.

---

## 📞 Support

Si le problème persiste:
1. Vérifiez les logs serveur (F8)
2. Vérifiez les logs console serveur
3. Consultez TROUBLESHOOTING.md
4. Assurez-vous que ox_inventory est à jour

---

**Bon jeu ! 🎮**

