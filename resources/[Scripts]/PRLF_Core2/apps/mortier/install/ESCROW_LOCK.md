# Locker le script — Escrow Cfx.re (By Sscript)

Le `fxmanifest.lua` est déjà prêt : après chiffrement, **seul `config/config.lua`
(et le dossier `install/`) restera lisible et modifiable**. Le `client.lua` et le
`server.lua` seront chiffrés.

## Ce que l'escrow protège / ne protège PAS
- ✅ Protégé (chiffré) : `client.lua`, `server.lua` (tout le Lua sauf le config)
- ❌ NON protégé : `html/app.js`, `html/style.css`, `html/index.html`,
  les `.mp3` / `.mp4`, les props `stream/`.
  → L'escrow ne chiffre **que le Lua**. Les fichiers web et les assets restent
  lisibles. C'est une limite du système Cfx, pas un réglage.

## Étapes sur le portail
1. Va sur **https://portal.cfx.re/** et connecte-toi avec ton compte Cfx.re
   (le même que ton forum / ta license serveur).
2. Ouvre la section **Assets** (gestion des ressources escrow).
   - ⚠️ Créer un asset chiffré peut nécessiter un abonnement **Cfx Patreon
     (Element Club)**. Vérifie sur le portail ce que ton compte permet.
3. **Crée un nouvel asset** pour le mortier.
4. Zippe le dossier `Sscript-mortier` **entier** (avec le fxmanifest à la racine
   du zip, pas un dossier parent au-dessus).
5. **Upload** le zip. Le portail le chiffre et te rend une version protégée.
6. **Télécharge** la ressource chiffrée et remplace celle de ton serveur par
   celle-là.
7. `ensure Sscript-mortier` dans ton `server.cfg` (inchangé).

## Après le lock
- Tu modifies les réglages dans `config/config.lua` normalement.
- Pour changer le code (`client.lua` / `server.lua`), tu repars de ta version
  NON chiffrée (garde une copie de sauvegarde !), tu modifies, puis tu ré-uploades
  pour re-chiffrer.
- **Garde toujours une copie non chiffrée** quelque part : le chiffrement n'est
  pas réversible, tu ne récupères pas le code depuis la version lockée.

## Si tu veux AUSSI protéger le app.js (NUI)
L'escrow ne le fait pas. Il faudrait un obfuscateur JS séparé (ex : javascript-obfuscator)
sur `html/app.js`. Dis-le moi si tu veux que je te prépare ça.
