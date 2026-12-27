# Quête de bienvenue (intégrée à PRLF_Arrivee)

Après la vidéo d'intro, la quête accompagne le nouveau joueur pendant ~30 min.
Fichiers : `config_quete.lua`, `client_quete.lua`, `server_quete.lua`, `html/quete.css`, `html/quete.js`.

## Installation
- Remplace ton dossier `PRLF_Arrivee` par celui-ci.
- Si tu avais installé `PRLF_Quete` à part : supprime le dossier et la ligne `ensure PRLF_Quete`.
  La table `prlf_quete` est réutilisée telle quelle (rien n'est perdu).
- Désactiver la quête : `QueteConfig.Enabled = false` dans `config_quete.lua` (l'ancienne bulle « Location de véhicules » revient).

## Ce que la quête détecte
- Location : le véhicule loué apparaît (PRLF_Core, module location)
- Téléphone : l'objet `phone` dans l'inventaire
- Code / permis : licences `dmv` et `drive` (addons/driveschool, table user_licenses)
- Pôle Emploi : le joueur a le métier `garbage` ou `livreur`
- Salaire : argent gagné (liquide + banque) depuis le début de l'étape

## Lieux (config_quete.lua, section LIEUX)
Loueur, auto-école et Pôle Emploi sont déjà remplis (repris de PRLF_Core et de l'auto-école).
`LTD` est facultatif : un LTD pour le GPS de l'étape téléphone (`/quetepos` sur place).

## Webhook Discord (facultatif)
`server_quete.lua`, ligne `local WEBHOOK = ""`.

## Commandes
| Commande | Qui | Rôle |
|---|---|---|
| `K` ou `/quete` | joueur | afficher / cacher le panneau |
| `/passerquete` | joueur | abandonner (à taper 2 fois) |
| `/quetepos` | tous | affiche la position actuelle |
| `/resetquete [id]` | staff | relance la quête d'un joueur |
| `/quetestats` | staff / console | nombre de joueurs par étape |

```
add_ace group.admin command.resetquete allow
add_ace group.admin command.quetestats allow
```

## Valider une étape depuis un autre script (serveur)
```lua
exports.PRLF_Arrivee:CompleteStep(source, "permis")
```
