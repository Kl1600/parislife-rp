(() => { // portée séparée (évite les conflits avec d'autres scripts JS de la ressource, ex. WaveShield)
// ParislifeRP : PRLF_Core > module vehusage (suivi de l'utilisation des véhicules)
// Réglages : config/server/vehusage.js
// - Chaque fois qu'un joueur prend le volant, on note la date pour ce modèle.
// - Commande console « vehrapport » : liste des modèles pas conduits depuis X jours,
//   avec leurs propriétaires. Rien n'est supprimé automatiquement.
const fs = require('fs');
const path = require('path');
const cfg = global.PRLF_VehUsage;

function joaat(s) {
    s = s.toLowerCase();
    let h = 0;
    for (let i = 0; i < s.length; i++) {
        h = (h + s.charCodeAt(i)) >>> 0;
        h = (h + (h << 10)) >>> 0;
        h = (h ^ (h >>> 6)) >>> 0;
    }
    h = (h + (h << 3)) >>> 0;
    h = (h ^ (h >>> 11)) >>> 0;
    h = (h + (h << 15)) >>> 0;
    return h >>> 0;
}
const u32 = (n) => (Number(n) >>> 0);

function sql(query, params = []) {
    return new Promise((resolve, reject) => {
        try { global.exports.oxmysql.query(query, params, (r) => resolve(r || [])); }
        catch (e) { reject(e); }
    });
}

// ---------- liste des modèles installés ----------
function walk(dir, out) {
    let list;
    try { list = fs.readdirSync(dir, { withFileTypes: true }); } catch (e) { return; }
    for (const ent of list) {
        const p = path.join(dir, ent.name);
        if (ent.isDirectory()) walk(p, out); else out.push(p);
    }
}

function modelesInstalles() {
    const modeles = new Map(); // hash -> { nom, ressource, folder }
    for (const res of cfg.Ressources) {
        const root = GetResourcePath(res);
        if (!root) { console.log(`^3[PRLF_Core:vehicules] Ressource introuvable : ${res}^7`); continue; }
        const files = [];
        walk(root, files);
        for (const f of files) {
            const name = path.basename(f).toLowerCase();
            if (!name.endsWith('.meta') || !name.includes('vehicles')) continue;
            let txt = '';
            try { txt = fs.readFileSync(f, 'utf8'); } catch (e) { continue; }
            const re = /<modelName>\s*([^<\s]+)\s*<\/modelName>/gi;
            let m;
            while ((m = re.exec(txt))) {
                const nom = m[1].toLowerCase();
                const parts = path.relative(root, path.dirname(f)).split(/[\\/]/);
                // dossier du véhicule : data/<Dossier>/... (même nom dans stream/)
                const folder = parts[0] && parts[0].toLowerCase() === 'data' && parts[1] ? parts[1] : null;
                modeles.set(joaat(nom), { nom, ressource: res, folder });
            }
        }
    }
    return modeles;
}

// ---------- base de données ----------
let pret = false;
let debutSuivi = null;

setImmediate(async () => {
    try {
        await sql(`CREATE TABLE IF NOT EXISTS prlf_vehicle_usage (
            model_hash BIGINT UNSIGNED NOT NULL PRIMARY KEY,
            last_used DATETIME NOT NULL,
            uses INT UNSIGNED NOT NULL DEFAULT 0
        )`);
        await sql(`CREATE TABLE IF NOT EXISTS prlf_vehicle_usage_info (
            k VARCHAR(32) NOT NULL PRIMARY KEY,
            v VARCHAR(64) NOT NULL
        )`);
        await sql(`INSERT IGNORE INTO prlf_vehicle_usage_info (k, v) VALUES ('debut_suivi', NOW())`);
        const r = await sql(`SELECT v FROM prlf_vehicle_usage_info WHERE k = 'debut_suivi'`);
        debutSuivi = r[0] ? new Date(r[0].v) : new Date();
        pret = true;
        const n = modelesInstalles().size;
        console.log(`^2[PRLF_Core:vehicules] Suivi actif depuis le ${debutSuivi.toLocaleDateString('fr-FR')} - ${n} modèles surveillés. Commande : vehrapport^7`);
    } catch (e) {
        console.log(`^1[PRLF_Core:vehicules] Erreur base de données : ${e.message}^7`);
    }
});

// anti-spam : un même joueur ne compte qu'une fois par modèle toutes les 10 minutes
const recent = new Map();
onNet('PRLF_Core:vehusage:conduit', (model) => {
    if (!pret) return;
    const src = global.source;
    const hash = u32(model);
    const key = `${src}:${hash}`;
    const now = Date.now();
    if (recent.has(key) && now - recent.get(key) < 600000) return;
    recent.set(key, now);
    sql(`INSERT INTO prlf_vehicle_usage (model_hash, last_used, uses) VALUES (?, NOW(), 1)
         ON DUPLICATE KEY UPDATE last_used = NOW(), uses = uses + 1`, [hash]).catch(() => {});
});
on('playerDropped', () => {
    const src = global.source;
    for (const k of recent.keys()) if (k.startsWith(`${src}:`)) recent.delete(k);
});

// ---------- rapport ----------
// Calcul du rapport (utilisé par la commande console et par TAZE > Analyse > Véhicules)
async function buildReport() {
    const modeles = modelesInstalles();
    const usage = new Map();
    for (const r of await sql(`SELECT model_hash, last_used, uses FROM prlf_vehicle_usage`)) {
        usage.set(u32(r.model_hash), { date: new Date(r.last_used), uses: r.uses });
    }
    const garder = new Set((cfg.AGarder || []).map((s) => s.toLowerCase()));
    const limite = Date.now() - cfg.Jours * 86400000;
    const jamais = [], vieux = [];
    let utilises = 0;
    // modèles rangés dans le même dossier (un dossier peut contenir plusieurs véhicules)
    const parDossier = new Map();
    for (const m of modeles.values()) {
        if (!m.folder) continue;
        const k = m.ressource + '/' + m.folder;
        if (!parDossier.has(k)) parDossier.set(k, []);
        parDossier.get(k).push(m.nom);
    }
    for (const [hash, m] of modeles) {
        if (garder.has(m.nom)) continue;
        const u = usage.get(hash);
        const e = { nom: m.nom, res: m.ressource, folder: m.folder,
                    with: m.folder ? parDossier.get(m.ressource + '/' + m.folder).filter((n) => n !== m.nom) : [] };
        if (!u) jamais.push(e);
        else if (u.date.getTime() < limite) vieux.push({ ...e, date: Math.floor(u.date.getTime() / 1000) });
        else utilises++;
    }
    jamais.sort((a, b) => a.nom.localeCompare(b.nom));
    vieux.sort((a, b) => a.date - b.date);
    const fin = debutSuivi.getTime() + cfg.Jours * 86400000;
    return {
        now: Math.floor(Date.now() / 1000),
        since: Math.floor(debutSuivi.getTime() / 1000),
        days: cfg.Jours,
        total: modeles.size,
        used: utilises,
        waitDays: fin > Date.now() ? Math.ceil((fin - Date.now()) / 86400000) : 0,
        never: jamais,
        old: vieux,
        deleted: listeSupprimes(),
    };
}

// ---------- suppression / restauration d'un véhicule ----------
// Les dossiers stream/<Dossier> et data/<Dossier> sont DÉPLACÉS dans PRLF_Core/data/vehicules_supprimes
// (pas effacés) : on peut les remettre avec « Restaurer ». Effectif au prochain redémarrage.
const MARQUE = '-- [prlf_vehusage supprimé] '; // (même marque qu'avant, pour pouvoir restaurer)
const dossierSupp = () => path.join(GetResourcePath(GetCurrentResourceName()), 'data', 'vehicules_supprimes');

function trouverDossier(base, nom) {
    // nom exact, sinon sans tenir compte des majuscules
    try {
        for (const e of fs.readdirSync(base, { withFileTypes: true })) {
            if (e.isDirectory() && e.name === nom) return path.join(base, e.name);
        }
        for (const e of fs.readdirSync(base, { withFileTypes: true })) {
            if (e.isDirectory() && e.name.toLowerCase() === nom.toLowerCase()) return path.join(base, e.name);
        }
    } catch (e) {}
    return null;
}

function deplacer(src, dst) {
    fs.mkdirSync(path.dirname(dst), { recursive: true });
    try { fs.renameSync(src, dst); }
    catch (e) { // fichier utilisé ou autre disque : copie puis suppression
        fs.cpSync(src, dst, { recursive: true });
        fs.rmSync(src, { recursive: true, force: true });
    }
}

function manifestDe(root) {
    for (const n of ['fxmanifest.lua', '__resource.lua']) {
        const p = path.join(root, n);
        if (fs.existsSync(p)) return p;
    }
    return null;
}

// met en commentaire (ou réactive) les lignes du manifest qui pointent vers ce dossier
function manifestLignes(root, folder, commenter) {
    const mf = manifestDe(root);
    if (!mf) return 0;
    const txt = fs.readFileSync(mf, 'utf8');
    const esc = folder.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const re = new RegExp(`['"](?:\\./)?(?:data|stream)[\\\\/]${esc}[\\\\/'"]`, 'i');
    let n = 0;
    const out = txt.split(/\r?\n/).map((line) => {
        if (commenter && !line.startsWith(MARQUE) && re.test(line)) { n++; return MARQUE + line; }
        if (!commenter && line.startsWith(MARQUE) && re.test(line)) { n++; return line.slice(MARQUE.length); }
        return line;
    });
    if (n) fs.writeFileSync(mf, out.join(txt.includes('\r\n') ? '\r\n' : '\n'), 'utf8');
    return n;
}

function listeSupprimes() {
    const out = [];
    try {
        for (const e of fs.readdirSync(dossierSupp(), { withFileTypes: true })) {
            if (!e.isDirectory()) continue;
            try { out.push(JSON.parse(fs.readFileSync(path.join(dossierSupp(), e.name, 'info.json'), 'utf8'))); } catch (err) {}
        }
    } catch (e) {}
    return out.sort((a, b) => b.at - a.at);
}

function supprimerVehicule(res, folder, staff) {
    if (!cfg.Ressources.includes(res)) return { error: 'Ressource non surveillée.' };
    if (typeof folder !== 'string' || !/^[\w\-. ]+$/.test(folder) || folder === '.' || folder === '..') return { error: 'Nom de dossier invalide.' };
    const root = GetResourcePath(res);
    if (!root) return { error: `Ressource ${res} introuvable.` };
    // le dossier doit bien correspondre à des véhicules installés
    const models = [...modelesInstalles().values()].filter((m) => m.ressource === res && m.folder && m.folder.toLowerCase() === folder.toLowerCase()).map((m) => m.nom);
    if (!models.length) return { error: 'Aucun véhicule trouvé dans ce dossier.' };
    const dData = trouverDossier(path.join(root, 'data'), folder);
    const dStream = trouverDossier(path.join(root, 'stream'), folder);
    const id = `${Date.now()}_${folder}`;
    const dest = path.join(dossierSupp(), id);
    try {
        if (dData) deplacer(dData, path.join(dest, 'data'));
        if (dStream) deplacer(dStream, path.join(dest, 'stream'));
        const lignes = manifestLignes(root, folder, true);
        const info = { id, res, folder, models, at: Math.floor(Date.now() / 1000), by: staff || 'console',
                       data: !!dData, stream: !!dStream, dataName: dData ? path.basename(dData) : null,
                       streamName: dStream ? path.basename(dStream) : null, lignes };
        fs.mkdirSync(dest, { recursive: true });
        fs.writeFileSync(path.join(dest, 'info.json'), JSON.stringify(info, null, 2), 'utf8');
        console.log(`^3[PRLF_Core:vehicules] ${info.by} a supprimé ${folder} (${models.join(', ')}) de ${res}. Effectif au prochain redémarrage.^7`);
        if (cache) {
            const k = (e) => !(e.res === res && e.folder && e.folder.toLowerCase() === folder.toLowerCase());
            cache.never = cache.never.filter(k); cache.old = cache.old.filter(k);
            cache.total -= models.length; cache.deleted = listeSupprimes();
        }
        return { ok: true, models, stream: !!dStream, data: !!dData };
    } catch (e) {
        console.log(`^1[PRLF_Core:vehicules] Suppression de ${folder} impossible : ${e.message}^7`);
        return { error: e.message };
    }
}

function restaurerVehicule(id, staff) {
    if (typeof id !== 'string' || !/^[\w\-. ]+$/.test(id)) return { error: 'Identifiant invalide.' };
    const src = path.join(dossierSupp(), id);
    let info;
    try { info = JSON.parse(fs.readFileSync(path.join(src, 'info.json'), 'utf8')); } catch (e) { return { error: 'Sauvegarde introuvable.' }; }
    const root = GetResourcePath(info.res);
    if (!root) return { error: `Ressource ${info.res} introuvable.` };
    const tData = path.join(root, 'data', info.dataName || info.folder);
    const tStream = path.join(root, 'stream', info.streamName || info.folder);
    if ((info.data && fs.existsSync(tData)) || (info.stream && fs.existsSync(tStream))) return { error: 'Un dossier du même nom existe déjà dans la ressource.' };
    try {
        if (info.data) deplacer(path.join(src, 'data'), tData);
        if (info.stream) deplacer(path.join(src, 'stream'), tStream);
        manifestLignes(root, info.folder, false);
        fs.rmSync(src, { recursive: true, force: true });
        console.log(`^2[PRLF_Core:vehicules] ${staff || 'console'} a restauré ${info.folder} (${info.models.join(', ')}). Effectif au prochain redémarrage.^7`);
        if (cache) cache.deleted = listeSupprimes();
        refreshCache();
        return { ok: true, models: info.models };
    } catch (e) {
        console.log(`^1[PRLF_Core:vehicules] Restauration de ${info.folder} impossible : ${e.message}^7`);
        return { error: e.message };
    }
}

global.exports('VehUsageDelete', (res, folder, staff) => supprimerVehicule(res, folder, staff));
global.exports('VehUsageRestore', (id, staff) => restaurerVehicule(id, staff));

let cache = null;
async function refreshCache() {
    if (!pret) return;
    try { cache = await buildReport(); } catch (e) { console.log(`^1[PRLF_Core:vehicules] Rapport : ${e.message}^7`); }
}
setInterval(refreshCache, 5 * 60000);           // mis à jour toutes les 5 minutes
setTimeout(refreshCache, 5000);
// Export lu par PRLF_Core (TAZE) : renvoie le dernier rapport calculé
global.exports('VehUsageReport', () => { refreshCache(); return cache || { loading: true }; });

RegisterCommand('vehrapport', async (source) => {
    if (source !== 0) return; // console uniquement
    if (!pret) return console.log('^1[PRLF_Core:vehicules] Pas encore prêt (base de données).^7');
    const r = await buildReport();
    cache = r;
    const fmt = (t) => new Date(t * 1000).toLocaleDateString('fr-FR');
    const L = [];
    L.push(`=== Rapport véhicules - ${fmt(r.now)} ===`);
    L.push(`Suivi depuis le ${fmt(r.since)} - ${r.total} modèles installés (${cfg.Ressources.join(', ')})`);
    if (r.waitDays) L.push(`ATTENTION : le suivi a moins de ${r.days} jours. Attends encore ${r.waitDays} jour(s) avant de supprimer quoi que ce soit.`);
    L.push('');
    L.push(`--- JAMAIS conduits depuis le début du suivi : ${r.never.length} ---`);
    for (const l of r.never) L.push(l.nom);
    L.push('');
    L.push(`--- Pas conduits depuis plus de ${r.days} jours : ${r.old.length} ---`);
    for (const l of r.old) L.push(`${l.nom.padEnd(24)} dernière utilisation : ${fmt(l.date)}`);
    const txt = L.join('\n');
    console.log(L.slice(0, 3).join('\n'));
    console.log(`Jamais conduits : ${r.never.length} | Plus de ${r.days} jours : ${r.old.length}`);
    try {
        fs.writeFileSync(path.join(GetResourcePath(GetCurrentResourceName()), 'data', 'rapport_vehicules.txt'), '﻿' + txt, 'utf8');
        console.log('Rapport complet : PRLF_Core/data/rapport_vehicules.txt (aussi dans TAZE > Analyse > Véhicules)');
    } catch (e) { console.log('Impossible d\'écrire le rapport : ' + e.message); }
}, true);

})();
