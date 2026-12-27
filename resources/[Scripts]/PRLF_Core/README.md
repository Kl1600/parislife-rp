# PRLF_Core — ParislifeRP

Regroupe en une seule ressource :

| Module        | Ancienne ressource          | Config                   |
|---------------|-----------------------------|--------------------------|
| `garage`      | PRLF_Garage                 | `config/garage.lua`      |
| `location`    | PRLF_Loc                    | `config/location.lua`    |
| `event`       | event                       | `config/event.lua`       |
| `peage`       | peage                       | `config/peage.lua`       |
| `ltd`         | PRLF_LTD                    | `config/ltd.lua`         |
| `ammu`        | ryze_ammu                   | `config/ammu.lua`        |
| `farm`        | ryze_farm                   | `config/farm.lua`        |
| `pole`        | esx_pole                    | `config/pole.lua`        |
| `barber`      | esx_barber                  | `config/barber.lua`      |
| `lits`        | PRLF_Lits                   | `config/lits.lua` (+ `data/lits_beds.json`, `data/lits_models.json`) |
| `tattoo`      | esx_tattoo                  | `config/tattoo.lua` (+ `data/tattoos.json`) |
| `boutique`    | BoutiqueV4                  | `config/boutique.lua` (+ `config/boutique_logs.lua` pour les webhooks) |

## Installation

1. **Retire les anciennes ressources** de ton `server.cfg` (et de ton dossier resources) :
   `PRLF_Garage`, `PRLF_Loc`, `event`, `peage`,
   `PRLF_LTD`, `ryze_ammu`, `ryze_farm`, `BoutiqueV4`, `esx_pole`, `esx_barber`, `esx_tattoo`, `PRLF_Lits`.
   Si elles tournent en même temps que le core, les événements serveur seront traités deux fois.
2. **Ammunation** : copie le fichier `data.json` actuel de ton serveur (`ryze_ammu/data.json`)
   dans `PRLF_Core/data/ammu.json` **au moment de la migration** : il contient les achats
   et limites en cours des joueurs.
3. Ajoute `ensure PRLF_Core` **après** `es_extended`, `oxmysql`, `ox_lib`, `ox_inventory`, `dNotif`,
   `vConcessjob`, `vMecanoBuilder`, `ryze_vip`, `lb-tablet` et `interact-sound`.
4. Redémarre le serveur et vide le cache FiveM.

Au démarrage, la console serveur affiche les modules actifs (vert) / inactifs (rouge)
et prévient si une ressource nécessaire à un module n'est pas lancée.

## Activer / désactiver un module

Dans `config/_core.lua` :

```lua
PRLF_Core.Modules = {
    garage      = true,
    location    = true,
    event       = true,
    peage       = true,
}
```

## Ce qui a changé par rapport aux scripts séparés

- Chaque module a sa propre table de config pour éviter les conflits :
  `ConfigGarage`, `ConfigLoc`, `ConfigEvent`, `ConfigPeage`
  (LTD, ammunation et farm gardent `Config`, voir plus bas).
- Une seule interface web (`html/`) : chaque module a son propre prompt « E »,
  ils ne se cachent plus les uns les autres.
- RageUI V2 n'est chargé qu'une fois (`libs/RageUI`) pour le garage, le LTD, l'ammunation et le farm.
  Le garage a été adapté à RageUI V2.
- LTD, ammunation et farm tournent chacun dans un environnement isolé : ils gardent
  leur `Config` habituel (`Config.General`, `Config.rLTD`...) sans conflit entre eux.
- L'armurerie (`ammu`) utilise un menu NUI en verre fumé (`html/`, partie « ARMURERIE ») à la place de RageUI.
- La boutique s'affiche dans un cadre de l'interface du core (`html/boutique/`), son design et son fonctionnement sont inchangés.
- `sql/ltd.sql` : table du LTD, pour référence (déjà importée si le LTD tournait avant).
- Les noms d'événements réseau, commandes (`/testautoevent`, `/forcerpeage`, touche N du péage…)
  et exports externes sont inchangés.
