// ParislifeRP : 22.5 -> « 22 h 30 »
function fmtH(x) { x = Number(x) || 0; const h = Math.floor(x), m = Math.round((x - h) * 60); return m ? `${h} h ${String(m).padStart(2, '0')}` : `${h} h`; }
// =====================================================================
//  Dashboard staff (module « staffdash » du PRLF_Core) — données wolf-admin
// =====================================================================
function resourceName() {
    if (typeof GetParentResourceName === 'function') return GetParentResourceName();
    try { return window.parent.GetParentResourceName(); } catch (e) { return 'PRLF_Core'; }
}
const RES = resourceName();
const $ = (id) => document.getElementById(id);
const post = (name, body = {}) => fetch(`https://${RES}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(body),
}).then((r) => r.json()).catch(() => null);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

const S = { data: null, page: 'overview', rank: 'all', search: '', rankBy: 'reports', rankDir: 'desc', member: null,
    teamSort: null, teamAsc: false, inactiveSort: 'oldest', refJob: null, belowObj: false };
const TITLES = { overview: "Vue d'ensemble", team: 'Équipe', ranking: 'Classement', inactive: 'Inactivité', referents: 'Référents', myrefs: 'Métiers référents', players: 'Joueurs', online: 'Joueurs connectés', analysis: 'Analyse', member: 'Fiche membre' };

/* ---------- formats ---------- */
const hours = (min) => { min = Math.round(min || 0); const h = Math.floor(min / 60); return h ? `${h} h ${String(min % 60).padStart(2, '0')}` : `${min} min`; };
const secs = (s) => { if (s == null) return '—'; s = Math.round(s); return s < 60 ? `${s} s` : `${Math.floor(s / 60)} min ${String(s % 60).padStart(2, '0')}`; };
function ago(ts) {
    if (!ts || !S.data) return 'Jamais';
    const d = Math.max(0, S.data.now - ts);
    if (d < 60) return "À l'instant";
    if (d < 3600) return `Il y a ${Math.floor(d / 60)} min`;
    if (d < 86400) return `Il y a ${Math.floor(d / 3600)} h`;
    const days = Math.floor(d / 86400);
    return days === 1 ? 'Hier' : `Il y a ${days} jours`;
}
const daysSince = (ts) => (ts && S.data ? Math.floor((S.data.now - ts) / 86400) : 9999);
const sanctions = (m) => m.jails || 0; // ParislifeRP : jails seulement (les bans passent par txAdmin)
const initials = (n) => String(n || '?').trim().slice(0, 2);
const rankStyle = (group) => (S.data && S.data.rankStyles && S.data.rankStyles[group]) || null;
// badge du rang : lettres (M, GM, GS...) sur la couleur du rang, nom complet au survol
const rankPill = (m) => {
    const st = rankStyle(m.group);
    return st ? `<span class="rank-pill coded" style="background:${esc(st.color)}" title="${esc(m.rank)}">${esc(st.code)}</span>`
              : `<span class="rank-pill">${esc(m.rank)}</span>`;
};
// pseudo Discord à côté du nom
const dname = (m) => (m && m.discordName ? `<em class="dname">${esc(m.discordName)}</em>` : '');
const avatarStyle = (m) => { const st = rankStyle(m.group); return st ? ` style="background:${esc(st.color)}"` : ''; };
// photo Discord du membre (initiales si pas de photo ou si l'image ne charge pas)
const avatarInner = (m) => (m.avatar
    ? `<img src="${esc(m.avatar)}" alt="" onerror="this.replaceWith(document.createTextNode('${esc(initials(m.name)).replace(/'/g, '')}'))">`
    : esc(initials(m.name)));
const onlinePill = (m) => (m.online ? '<span class="online">En ligne</span>' : '');
const stars = (m) => (m.ratingAvg ? `${m.ratingAvg.toFixed(1)} ★ <small>(${m.ratingCount})</small>` : '—');

/* ---------- navigation ---------- */
function goto(page) {
    S.page = page;
    document.querySelectorAll('#sideList button').forEach((b) => b.classList.toggle('active', b.dataset.page === page
        || (page === 'member' && b.dataset.page === 'team') || (page === 'online' && b.dataset.page === 'players')));
    // même page pour : Mes métiers (référents) et Joueurs connectés (joueurs)
    const pageId = page === 'myrefs' ? 'referents' : page === 'online' ? 'players' : page;
    document.querySelectorAll('.page').forEach((p) => p.classList.toggle('hidden', p.id !== `page-${pageId}`));
    $('pageTitle').textContent = TITLES[page] || '';
}

/* ---------- objectifs de la semaine / absences ---------- */
const pct = (v, max) => (max > 0 ? Math.max(0, Math.min(100, Math.round((v / max) * 100))) : 100);
function objState(m) {
    if (!m.objective) return null;
    const h = pct((m.week && m.week.playMin) || 0, m.objective.hours * 60);
    const r = pct((m.week && m.week.reports) || 0, m.objective.reports);
    return { h, r, total: Math.round((h + r) / 2), ok: h >= 100 && r >= 100 };
}
const barCls = (p) => (p >= 100 ? 'ok' : p >= 50 ? 'mid' : '');
function objMini(m) {
    if (m.absence) return '<span class="obj-absent">Absent</span>';
    const o = objState(m);
    if (!o) return '<span class="dim">—</span>';
    if (o.ok) return '<span class="obj-done">✓ Atteint</span>';
    return `<div class="obj-mini"><span>${o.total} %</span><div class="obj-bar ${barCls(o.total)}"><span style="width:${o.total}%"></span></div></div>`;
}
const belowObjective = (m) => { const o = objState(m); return !!o && !o.ok && !m.absence; };
const absPill = (m) => (m.absence ? `<span class="abs-pill" title="${esc(m.absence.reason)}">Absent jusqu'au ${new Date(m.absence.finish * 1000).toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' })}</span>` : '');

/* ---------- vue d'ensemble ---------- */
function kpi(label, value, sub, cls = '') {
    return `<div class="kpi ${cls}"><small>${label}</small><b>${value}</b>${sub ? `<i>${sub}</i>` : ''}</div>`;
}
function renderOverview() {
    const d = S.data, M = d.members;
    const online = M.filter((m) => m.online);
    const reports = M.reduce((a, m) => a + m.reports, 0);
    const closed = M.reduce((a, m) => a + m.closed, 0);
    const sanc = M.reduce((a, m) => a + sanctions(m), 0);
    const play = M.reduce((a, m) => a + m.playMin, 0);
    const resp = M.filter((m) => m.avgResponse != null && m.reports > 0);
    const avgResp = resp.length ? resp.reduce((a, m) => a + m.avgResponse * m.reports, 0) / resp.reduce((a, m) => a + m.reports, 0) : null;
    const rated = M.filter((m) => m.ratingCount > 0);
    const avgRating = rated.length ? rated.reduce((a, m) => a + m.ratingAvg * m.ratingCount, 0) / rated.reduce((a, m) => a + m.ratingCount, 0) : null;

    $('kpis').innerHTML =
        kpi('Joueurs connectés', (d.playersOnline || 0).toLocaleString('fr-FR'), 'sur le serveur en ce moment', 'good') +
        kpi('Staff en ligne', `${online.length} / ${M.length}`, `${d.reportsWaiting} report(s) en attente, ${d.reportsInProgress} en cours`, online.length ? 'good' : 'warn') +
        kpi('Reports pris en charge', reports, `${closed} clôturé(s)`) +
        kpi('Temps de réponse moyen', secs(avgResp), 'entre le report et la prise en charge', avgResp != null && avgResp > 300 ? 'warn' : '') +
        kpi('Jails', sanc, 'mises en prison');

    // connectés par métier et par cité / groupe (remplace l'ancien bloc « Effectif »)
    loadOnlineJobs();
    $('onlineCount').textContent = online.length;
    $('onlineList').innerHTML = online.length ? online.sort((a, b) => b.rankOrder - a.rankOrder).map((m) => `
        <div class="row click" data-member="${esc(m.identifier)}">
            <div class="ico avatar"${avatarStyle(m)}>${avatarInner(m)}</div>
            <div class="main-txt"><b>${esc(m.name)}${dname(m)}${rankPill(m)}</b><small>${m.rpName ? esc(m.rpName) + ' · ' : ''}ID ${m.serverId ?? '?'}</small></div>
        </div>`).join('') : '<div class="empty">Aucun membre du staff en ligne.</div>';

    renderChart();
}

// Vue d'ensemble : joueurs en ligne par métier et par cité / groupe (jobs 2)
let OVJOBS_HTML = '';
async function loadOnlineJobs() {
    if (OVJOBS_HTML) { $('ovJobs').innerHTML = OVJOBS_HTML; fitChips(); } // dernier affichage, sans clignotement
    const d = await post('staffdash_jobsOverview');
    if (!d || !d.jobs) return;
    // TOUS les métiers / cités / groupes, même sans personne connecté (grisés), les plus peuplés d'abord
    const chips = (list, empty) => {
        const all = (list || []).slice().sort((a, b) => b.online - a.online || String(a.label).localeCompare(b.label));
        return all.map((j) => `<span class="ov-chip${j.online ? '' : ' zero'}" title="${esc(j.label)} : ${j.online} en ligne / ${j.players} joueur(s)${j.duty ? ' · ' + j.duty + ' en service' : ''}">
                <b>${j.online}</b><span class="lbl">${esc(j.label)}</span></span>`).join('')
            || `<span class="ov-none">${empty}</span>`;
    };
    const illegal = (d.jobs2 || []).filter((j) => /cit[ée]|groupe|gang|orga|ill[ée]gal|favela|gitan/i.test(j.label + ' ' + j.name));
    const totJobs = d.jobs.reduce((n, j) => n + j.online, 0);
    const totIll = illegal.reduce((n, j) => n + j.online, 0);
    OVJOBS_HTML = `
        <div class="ov-line"><span class="ov-title" title="${totJobs} joueur(s) connecté(s) en métier">Métiers <b>${d.jobs.filter((j) => j.online > 0).length} / ${d.jobs.length}</b></span><div class="ov-chips">${chips(d.jobs, 'Aucun métier')}</div></div>
        ${d.jobs2 ? `<div class="ov-line"><span class="ov-title" title="${totIll} membre(s) connecté(s)">Cités / Groupes <b>${illegal.filter((j) => j.online > 0).length} / ${illegal.length}</b></span><div class="ov-chips ill">${chips(illegal, 'Aucune cité ni aucun groupe')}</div></div>` : ''}`;
    if (S.page === 'overview') { $('ovJobs').innerHTML = OVJOBS_HTML; fitChips(); }
}

// une seule ligne, sans défilement : on garde les badges qui tiennent (les plus peuplés en premier)
// et le reste est regroupé dans « + N autres » (liste complète au survol)
function fitChips() {
    return; // plusieurs lignes : tous les métiers et cités / groupes sont affichés
    document.querySelectorAll('#ovJobs .ov-chips').forEach((row) => {
        row.querySelectorAll('.ov-more').forEach((m) => m.remove());
        const chips = [...row.querySelectorAll('.ov-chip')];
        if (row.scrollWidth <= row.clientWidth + 1) return;
        const more = document.createElement('span');
        more.className = 'ov-more';
        row.appendChild(more);
        const hidden = [];
        while (row.scrollWidth > row.clientWidth + 1 && chips.length > 1) {
            const c = chips.pop();
            hidden.unshift(c.getAttribute('title') || c.textContent);
            c.remove();
            more.textContent = `+ ${hidden.length} autre${hidden.length > 1 ? 's' : ''}`;
            more.setAttribute('title', hidden.join('\n'));
        }
    });
}
window.addEventListener('resize', () => { if (S.page === 'overview' && OVJOBS_HTML) { $('ovJobs').innerHTML = OVJOBS_HTML; fitChips(); } });

function renderChart() {
    const d = S.data, n = Math.min(d.days, 30);
    const pad = (x) => String(x).padStart(2, '0');
    const days = [];
    for (let k = n - 1; k >= 0; k--) {
        const t = new Date((d.now - k * 86400) * 1000);
        const key = `${t.getFullYear()}-${pad(t.getMonth() + 1)}-${pad(t.getDate())}`;
        const v = d.daily[key] || {};
        days.push({ t, r: v.reports || 0, s: v.sanctions || 0 });
    }
    const raw = Math.max(1, ...days.map((x) => Math.max(x.r, x.s)));
    const max = Math.ceil(raw / 5) * 5 || 5;
    const steps = [1, 0.8, 0.6, 0.4, 0.2, 0];
    const label = (x) => (n <= 7 ? ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'][x.t.getDay()] + ' ' : '') + x.t.getDate();
    $('chart').innerHTML = `
        <div class="ch-axis">${steps.map((st) => `<span>${Math.round(max * st)}</span>`).join('')}</div>
        <div class="ch-plot">
            <div class="ch-grid">${steps.map(() => '<span></span>').join('')}</div>
            <div class="ch-bars">${days.map((x) => `
                <div class="ch-day" data-tip="${label(x).trim()} : ${x.r} report(s), ${x.s} jail(s)">
                    <div class="ch-bar in" style="height:${(x.r / max) * 100}%" data-v="${x.r} report(s)"></div>
                    <div class="ch-bar out" style="height:${(x.s / max) * 100}%" data-v="${x.s} jail(s)"></div>
                </div>`).join('')}
            </div>
            <div class="ch-labels">${days.map((x, i) => `<span>${n > 14 && i % 3 ? '' : label(x)}</span>`).join('')}</div>
        </div>`;
    $('chartInfo').textContent = d.days === 1 ? "Aujourd'hui" : `${n} derniers jours`;
}

/* ---------- équipe ---------- */
function renderRankFilter() {
    const ranks = [{ name: 'all', label: 'Tous' }, ...S.data.ranks];
    // nombre de membres par rang (et en ligne)
    const count = (name) => S.data.members.filter((m) => name === 'all' || m.group === name).length;
    const onlineCount = (name) => S.data.members.filter((m) => (name === 'all' || m.group === name) && m.online).length;
    $('rankFilter').innerHTML = ranks.map((r) => {
        const st = rankStyle(r.name);
        const dot = st ? `<i class="rank-dot" style="background:${esc(st.color)}">${esc(st.code)}</i>` : '';
        const on = onlineCount(r.name);
        return `<button data-r="${esc(r.name)}" class="${S.rank === r.name ? 'active' : ''}" title="${on} en ligne">${dot}${esc(r.label)}<b class="rank-count">${count(r.name)}</b></button>`;
    }).join('');
}
function memberRow(m) {
    const inactive = !m.online && !m.absence && daysSince(m.lastConnection) >= (S.data.inactiveDays || 7);
    return `<div class="row click" data-member="${esc(m.identifier)}">
        <div class="ico avatar"${avatarStyle(m)}>${avatarInner(m)}</div>
        <div class="main-txt"><b>${esc(m.name)}${dname(m)}${rankPill(m)}${onlinePill(m)}${absPill(m)}</b><small>${m.rpName ? esc(m.rpName) : 'Membre depuis ' + (m.firstConnection ? new Date(m.firstConnection * 1000).toLocaleDateString('fr-FR') : '—')}</small></div>
        <div class="num ${inactive ? 'inactive-tag' : ''}">${m.online ? 'En ligne' : ago(m.lastConnection)}</div>
        <div class="num">${hours(m.playMin)}</div>
        <div class="num">${m.reports}</div>
        <div class="num ${m.avgResponse == null ? 'dim' : ''}">${secs(m.avgResponse)}</div>
        <div class="num">${sanctions(m)}</div>
        <div class="num ${m.ratingAvg ? '' : 'dim'}">${stars(m)}</div>
        <div class="num">${objMini(m)}</div>
    </div>`;
}
function renderTeam() {
    const q = S.search.toLowerCase();
    const list = S.data.members
        .filter((m) => S.rank === 'all' || m.group === S.rank)
        .filter((m) => !S.belowObj || belowObjective(m))
        .filter((m) => !q || [m.name, m.rpName, m.rank, m.discordName].some((t) => String(t || '').toLowerCase().includes(q)))
        .sort((a, b) => (b.online - a.online) || (b.rankOrder - a.rankOrder) || (b.reports - a.reports));
    if (S.teamSort) {
        const val = {
            name: (m) => String(m.name || '').toLowerCase(),
            last: (m) => (m.online ? S.data.now : (m.lastConnection || 0)),
            play: (m) => m.playMin || 0,
            reports: (m) => m.reports || 0,
            resp: (m) => (m.avgResponse == null ? Infinity : m.avgResponse),
            sanctions: (m) => sanctions(m),
            rating: (m) => m.ratingAvg || 0,
            objective: (m) => (m.absence ? 200 : (objState(m) ? (objState(m).ok ? 100 : objState(m).total) : -1)),
        }[S.teamSort];
        list.sort((a, b) => {
            const x = val(a), y = val(b);
            const c = typeof x === 'string' ? x.localeCompare(y) : x - y;
            return S.teamAsc ? c : -c;
        });
    }
    document.querySelectorAll('#teamCols button').forEach((b) => {
        b.classList.toggle('sorted', b.dataset.sort === S.teamSort);
        b.classList.toggle('asc', b.dataset.sort === S.teamSort && S.teamAsc);
    });
    $('teamList').innerHTML = list.length ? list.map(memberRow).join('') : '<div class="empty">Aucun membre.</div>';
}

/* ---------- classement ---------- */
function renderRanking() {
    const key = S.rankBy;
    const val = (m) => (key === 'sanctions' ? sanctions(m) : (m[key] || 0));
    const list = S.data.members.slice().sort((a, b) => (S.rankDir === 'asc' ? val(a) - val(b) : val(b) - val(a)));
    $('rankDir').textContent = S.rankDir === 'asc' ? 'Croissant ↑' : 'Décroissant ↓';
    const medal = ['gold', 'silver', 'bronze'];
    const show = (m) => (key === 'playMin' ? hours(m.playMin) : key === 'ratingAvg' ? stars(m) : key === 'sanctions' ? `${sanctions(m)} jail(s)` : `${m.reports} report(s)`);
    $('rankList').innerHTML = list.map((m, i) => `
        <div class="row click" data-member="${esc(m.identifier)}">
            <div class="ico ${S.rankDir === 'desc' && val(m) > 0 && i < 3 ? medal[i] : ''}">${i + 1}</div>
            <div class="ico avatar"${avatarStyle(m)}>${avatarInner(m)}</div>
            <div class="main-txt"><b>${esc(m.name)}${dname(m)}${rankPill(m)}${onlinePill(m)}</b><small>${m.reports} report(s), ${hours(m.playMin)} de jeu</small></div>
            <div class="amount">${show(m)}</div>
        </div>`).join('') || '<div class="empty">Aucun membre.</div>';
}

/* ---------- inactivité ---------- */
function renderInactive() {
    const lim = S.data.inactiveDays || 7;
    $('inactiveHint').textContent = `Membres sans connexion depuis ${lim} jours ou plus.`;
    const sorters = {
        oldest: (a, b) => (a.lastConnection || 0) - (b.lastConnection || 0),
        recent: (a, b) => (b.lastConnection || 0) - (a.lastConnection || 0),
        rank: (a, b) => (b.rankOrder - a.rankOrder) || ((a.lastConnection || 0) - (b.lastConnection || 0)),
        name: (a, b) => String(a.name || '').localeCompare(String(b.name || '')),
    };
    const list = S.data.members.filter((m) => !m.online && !m.absence && daysSince(m.lastConnection) >= lim)
        .sort(sorters[S.inactiveSort] || sorters.oldest);
    document.querySelectorAll('#inactiveSort button').forEach((b) => b.classList.toggle('active', b.dataset.s === S.inactiveSort));
    $('bInactive').classList.toggle('hidden', !list.length);
    $('bInactive').textContent = list.length;
    $('inactiveList').innerHTML = list.length ? list.map((m) => `
        <div class="row click" data-member="${esc(m.identifier)}">
            <div class="ico avatar out">${avatarInner(m)}</div>
            <div class="main-txt"><b>${esc(m.name)}${dname(m)}${rankPill(m)}</b><small>Dernière connexion : ${m.lastConnection ? new Date(m.lastConnection * 1000).toLocaleString('fr-FR') : 'jamais'}</small></div>
            <div class="amount neg">${ago(m.lastConnection)}</div>
        </div>`).join('') : '<div class="empty">Aucun membre inactif. 👍</div>';

    // membres en absence déclarée : jamais comptés comme inactifs
    const absent = S.data.members.filter((m) => m.absence).sort((a, b) => a.absence.finish - b.absence.finish);
    $('absentTitle').textContent = absent.length ? `En absence déclarée (${absent.length})` : '';
    $('absentList').innerHTML = absent.map((m) => `
        <div class="row click" data-member="${esc(m.identifier)}">
            <div class="ico avatar"${avatarStyle(m)}>${avatarInner(m)}</div>
            <div class="main-txt"><b>${esc(m.name)}${dname(m)}${rankPill(m)}</b><small>${esc(m.absence.reason)}</small></div>
            <div class="amount" style="color:#f0b04a">Jusqu'au ${new Date(m.absence.finish * 1000).toLocaleDateString('fr-FR')}</div>
        </div>`).join('');
}

/* ---------- fiche membre ---------- */
const EV = {
    report_taken: (e) => `Report pris en charge${e.target_name ? ' : ' + esc(e.target_name) : ''}`,
    report_closed: (e) => `Report clôturé${e.target_name ? ' : ' + esc(e.target_name) : ''}`,
    jail: (e) => `Jail${e.target_name ? ' : ' + esc(e.target_name) : ''}`,
    kick: (e) => `Kick${e.target_name ? ' : ' + esc(e.target_name) : ''}`,
    ban: (e) => `Ban${e.target_name ? ' : ' + esc(e.target_name) : ''}`,
    warn: (e) => `Avertissement${e.target_name ? ' : ' + esc(e.target_name) : ''}`,
    rank_change: (e) => `Changement de rang${e.target_name ? ' : ' + esc(e.target_name) : ''}`,
};
async function openMember(id) {
    const m = S.data.members.find((x) => x.identifier === id);
    if (!m) return;
    S.member = m;
    $('mAvatar').innerHTML = avatarInner(m);
    $('mAvatar').style.background = (rankStyle(m.group) || {}).color || '';
    $('mName').innerHTML = `${esc(m.name)}${rankPill(m)}${onlinePill(m)}${dname(m)}`;
    $('mSub').textContent = `${m.rpName ? m.rpName + ' · ' : ''}Dernière connexion : ${m.online ? 'en ligne' : ago(m.lastConnection)} · Membre depuis ${m.firstConnection ? new Date(m.firstConnection * 1000).toLocaleDateString('fr-FR') : '—'}`;
    const refJobs = R().assignments.filter((a) => a.identifier === m.identifier).map((a) => jobByKey(a.job_key)).filter(Boolean);
    if (refJobs.length) $('mSub').textContent += ` · Référent : ${refJobs.map((j) => j.label).join(', ')}`;
    $('mKpis').innerHTML =
        kpi('Temps de jeu', hours(m.playMin), `sur ${S.data.days === 1 ? "aujourd'hui" : S.data.days + ' jours'}`) +
        kpi('Reports pris en charge', m.reports, `${m.closed} clôturé(s)`) +
        kpi('Temps de réponse moyen', secs(m.avgResponse), '', m.avgResponse > 300 ? 'warn' : '') +
        kpi('Jails', sanctions(m), 'mises en prison') +
        kpi('Note des joueurs', m.ratingAvg ? `${m.ratingAvg.toFixed(1)} ★` : '—', `${m.ratingCount} avis`);
    renderManage(m);
    renderObjective(m);
    renderAbsences(m);
    $('mHistory').innerHTML = '<div class="empty">Chargement…</div>';
    ['rpName', 'rpJob', 'rpJob2', 'rpBank'].forEach((k) => ($(k).textContent = '…'));
    goto('member');
    loadMemberInfo(m);
    const rows = await post('staffdash_history', { identifier: id });
    $('mHistory').innerHTML = Array.isArray(rows) && rows.length ? rows.map((e) => `
        <div class="row">
            <div class="ico ev-ico ${esc(e.type)}"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/></svg></div>
            <div class="main-txt"><b>${(EV[e.type] || (() => esc(e.type)))(e)}</b><small>${e.detail ? (['jail', 'kick', 'ban', 'warn'].includes(e.type) ? 'Raison : ' : '') + esc(e.detail) : ''}${e.type === 'report_taken' && e.duration_s != null ? ` · réponse en ${secs(e.duration_s)}` : ''}</small></div>
            <div class="num dim">${new Date(e.ts * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })}</div>
        </div>`).join('') : '<div class="empty">Aucune action enregistrée pour le moment.</div>';
}

/* ---------- infos RP de la fiche (identité, métiers, banque) ---------- */
function since(job) {
    if (!job || !job.since || !S.data) return '&nbsp;';
    const d = new Date(job.since * 1000).toLocaleDateString('fr-FR');
    const days = Math.max(0, Math.floor((S.data.now - job.since) / 86400));
    const dur = days === 0 ? "aujourd'hui" : days === 1 ? '1 jour' : `${days} jours`;
    // ancienneté exacte seulement si le changement a été vu par le serveur
    return job.exact ? `Depuis le ${d} (${dur})` : `Au moins depuis le ${d} (${dur})`;
}
const jobText = (j) => (j && j.label ? esc(j.label) : 'Aucun');
const jobSub = (j) => (j && j.label ? `${j.grade ? esc(j.grade) + '<br>' : ''}${since(j)}` : '&nbsp;');
async function loadMemberInfo(m) {
    const info = await post('staffdash_member', { identifier: m.identifier });
    if (!S.member || S.member.identifier !== m.identifier) return; // fiche changée entre temps
    if (!info || typeof info !== 'object') return;
    const rp = [info.firstname, info.lastname].filter(Boolean).join(' ');
    $('rpName').textContent = rp || 'Inconnu';
    $('rpSub').textContent = m.name || '';
    $('rpJob').innerHTML = jobText(info.job);
    $('rpJobSince').innerHTML = jobSub(info.job);
    $('rpJob2').innerHTML = jobText(info.job2);
    $('rpJob2Since').innerHTML = jobSub(info.job2);
    $('rpBank').textContent = `${Math.round(Number(info.bank) || 0).toLocaleString('fr-FR')} €`;
    $('rpBankSub').textContent = m.online ? 'En direct' : 'Dernière sauvegarde';
    $('rpBank').closest('.kpi').classList.add('sd-money');
}

/* ---------- fiche : objectif et absences ---------- */
function renderObjective(m) {
    const w = S.data.week;
    $('mObjWeek').textContent = w ? `du ${new Date(w.start * 1000).toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' })} au ${new Date((w.finish - 1) * 1000).toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' })}` : '';
    if (!m.objective) { $('mObjBody').innerHTML = '<div class="empty">Pas d\'objectif pour ce rang.</div>'; return; }
    const o = objState(m);
    const line = (label, value, max, p) => `<div class="obj-line"><div class="top"><span>${label}</span><b>${value} / ${max}</b></div>
        <div class="obj-bar ${barCls(p)}"><span style="width:${p}%"></span></div></div>`;
    $('mObjBody').innerHTML =
        line('Présence en jeu', hours(m.week.playMin), `${m.objective.hours} h`, o.h) +
        line('Reports pris en charge', m.week.reports, m.objective.reports, o.r) +
        (m.absence ? '<div class="obj-absent">En absence déclarée : objectif non exigé.</div>' : (o.ok ? '<div class="obj-done">✓ Objectif atteint</div>' : ''));
}

function renderAbsences(m) {
    const list = m.absences || [];
    const fmt = (t) => new Date(t * 1000).toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit', year: 'numeric' });
    $('mAbsList').innerHTML = list.length ? list.map((a) => `
        <div class="abs-row${m.absence && m.absence.id === a.id ? ' now' : ''}">
            <b>${fmt(a.start)} → ${fmt(a.finish)}</b><small>${esc(a.reason)}${a.by ? ' · par ' + esc(a.by) : ''}</small>
            ${S.data.canManage ? `<button class="btn small-red" data-absdel="${a.id}">Supprimer</button>` : ''}
        </div>`).join('') : '<div class="empty">Aucune absence en cours ou à venir.</div>';
    $('mAbsForm').style.display = S.data.canManage ? '' : 'none';
    ['absStart', 'absEnd', 'absReason'].forEach((k) => ($(k).value = ''));
}

async function reloadKeepMember() {
    const id = S.member && S.member.identifier;
    const data = await post('staffdash_period', { days: S.data.days });
    if (data && data.members) { S.data = data; renderAll(); if (id) openMember(id); }
}

/* ---------- gestion du rang (Gérant Staffs / Fonda) ---------- */
function renderManage(m) {
    const box = $('mManage');
    box.classList.toggle('hidden', !S.data.canManage);
    if (!S.data.canManage) return;
    // liaison Discord (photo + rôles), possible même pour son propre compte
    $('mDiscordId').textContent = m.discordId ? m.discordId : 'Non lié (le membre doit se connecter, ou colle son identifiant)';
    $('mDiscordInput').value = '';
    $('mManageBtns').style.display = m.canEdit ? '' : 'none';
    if (!m.canEdit) return;
    const ranks = S.data.ranks.filter((r) => (S.data.assignable || []).includes(r.name) && r.name !== m.group);
    const btn = (r) => {
        const st = rankStyle(r.name);
        const dot = st ? `<i class="rank-dot" style="background:${esc(st.color)}">${esc(st.code)}</i>` : '';
        const up = r.order > m.rankOrder;
        return `<button class="btn blue" data-setrank="${esc(r.name)}">${dot}${up ? 'Promouvoir' : 'Rétrograder'} ${esc(r.label)}</button>`;
    };
    $('mManageBtns').innerHTML = ranks.map(btn).join('') +
        '<button class="btn remove" data-setrank="user">Retirer du staff</button>';
}

$('mDiscordBtn').addEventListener('click', async () => {
    const m = S.member;
    const id = $('mDiscordInput').value.replace(/\D/g, '');
    if (!m || id.length < 17) return;
    $('mDiscordBtn').disabled = true;
    const res = await post('staffdash_linkDiscord', { identifier: m.identifier, discordId: id });
    $('mDiscordBtn').disabled = false;
    if (res && res.ok) {
        const data = await post('staffdash_period', { days: S.data.days });
        if (data && data.members) { S.data = data; renderAll(); openMember(m.identifier); }
    }
});

let modalAction = null;
function confirmBox(title, desc, onOk) {
    modalAction = onOk;
    $('mTitle').textContent = title;
    $('mDesc').textContent = desc;
    $('modal').classList.remove('hidden');
}
$('mCancel').addEventListener('click', () => { modalAction = null; $('modal').classList.add('hidden'); });
$('mOk').addEventListener('click', () => { const a = modalAction; modalAction = null; $('modal').classList.add('hidden'); if (a) a(); });

function askSetRank(group) {
    const m = S.member;
    if (!m) return;
    const r = S.data.ranks.find((x) => x.name === group);
    const title = group === 'user' ? 'Retirer du staff' : `Nouveau rang : ${r ? r.label : group}`;
    const desc = group === 'user'
        ? `${m.name} repassera joueur en jeu et perdra tous ses rôles staff sur Discord. Confirmer ?`
        : `${m.name} passera ${r ? r.label : group} en jeu et sur Discord. Confirmer ?`;
    confirmBox(title, desc, async () => {
        document.querySelectorAll('[data-setrank]').forEach((b) => (b.disabled = true));
        const res = await post('staffdash_setRank', { identifier: m.identifier, group });
        const data = await post('staffdash_period', { days: S.data.days });
        if (data && data.members) {
            S.data = data;
            renderAll();
            if (data.members.some((x) => x.identifier === m.identifier)) openMember(m.identifier); else goto('team');
        }
        if (!(res && res.ok)) document.querySelectorAll('[data-setrank]').forEach((b) => (b.disabled = false));
    });
}

/* ---------- Référents ---------- */
const R = () => (S.data && S.data.referents) || { categories: [], assignments: [], remontees: [], myJobs: [], types: [] };
const memberById = (id) => (S.data.members || []).find((m) => m.identifier === id);
const jobByKey = (k) => { for (const c of R().categories) for (const j of c.jobs || []) if (j.key === k) return j; return null; };
const typeInfo = (k) => (R().types || []).find((t) => t.key === k) || { label: k, color: '#5a5f69' };
const refsOf = (k) => R().assignments.filter((a) => a.job_key === k);
const openOf = (k) => R().remontees.filter((r) => r.job_key === k && r.status !== 'done').length;
function face(id, name) {
    const m = memberById(id);
    const st = m && rankStyle(m.group);
    const bg = st ? ` style="background:${esc(st.color)}"` : '';
    const n = (m && m.name) || name || '?';
    return `<span${bg} title="${esc(n)}">${m && m.avatar ? `<img src="${esc(m.avatar)}" alt="" onerror="this.remove()">` : esc(initials(n))}</span>`;
}

function refChip(id, name) {
    const m = memberById(id) || { name, group: null };
    const st = m.group && rankStyle(m.group);
    const av = m.avatar ? `<img src="${esc(m.avatar)}" alt="" onerror="this.remove()">` : esc(initials(m.name || name));
    return `<span class="ref-chip${m.online ? ' on' : ''}" title="${m.online ? 'En ligne' : ''}">
        <span class="av"${st ? ` style="background:${esc(st.color)}"` : ''}>${av}</span>${esc(m.name || name)}${m.group ? rankPill(m) : ''}</span>`;
}

// Liste des métiers et de leurs référents (vue principale de l'onglet)
function renderReferents() {
    const r = R(), mine = new Set(r.myJobs || []);
    const full = S.data.mode === 'full' && S.page !== 'myrefs'; // « Mes métiers référents » = seulement les miens
    $('refRule').textContent = `Vous ne pouvez être référent que de ${r.maxPerMember || 2} métiers maximum.`
        + (r.categories.some((c) => c.countsAsOne) ? ' La Force de l\u2019ordre compte pour 1 métier.' : '');
    const q = String(S.refSearch || '').toLowerCase();
    let html = '';
    for (const cat of r.categories) {
        const jobs = (cat.jobs || []).filter((j) => full || mine.has(j.key)).filter((j) => {
            if (!q) return true;
            if (j.label.toLowerCase().includes(q)) return true;
            return refsOf(j.key).some((a) => {
                const m = memberById(a.identifier);
                return [a.name, m && m.name, m && m.discordName].some((t) => String(t || '').toLowerCase().includes(q));
            });
        });
        if (!jobs.length) continue;
        html += `<div class="ref-cat-title">${esc(cat.label)}${cat.countsAsOne ? '<small>(compte pour 1 métier)</small>' : ''}</div>`;
        html += jobs.map((j) => {
            const refs = refsOf(j.key), open = openOf(j.key);
            return `<div class="ref-row" data-refjob="${esc(j.key)}">
                <span class="emo">${esc(j.emoji || '')}</span><span class="lbl">${esc(j.label)}</span>
                ${refs.length ? `<span class="chips">${refs.map((a) => refChip(a.identifier, a.name)).join('')}</span>` : '<span class="none">Aucun référent</span>'}
                ${open ? `<span class="open-count" title="Remontées ouvertes">${open}</span>` : ''}
                <span class="go">›</span>
            </div>`;
        }).join('');
    }
    const mineView = S.page === 'myrefs' || S.data.mode !== 'full';
    $('refSearch').style.display = mineView ? 'none' : '';
    if (mineView) {
        // une fiche complète par métier : stats, référents, remontées et formulaire
        const keys = (r.myJobs || []).filter((k) => jobByKey(k));
        $('refCats').innerHTML = keys.length
            ? keys.map((k) => `<div class="box ref-mine">${refDetailHTML(k)}</div>`).join('')
            : '<div class="empty">Vous n\'êtes référent d\'aucun métier pour le moment.</div>';
        keys.forEach(loadJobStats);
    } else
    $('refCats').innerHTML = html || (S.page === 'myrefs' || S.data.mode !== 'full'
        ? '<div class="empty">Vous n\'êtes référent d\'aucun métier pour le moment.</div>' : '<div class="empty">Aucun métier.</div>');

    // badge : remontées ouvertes sur mes métiers
    const myOpen = r.remontees.filter((x) => x.status !== 'done' && mine.has(x.job_key)).length;
    $('bMyRemontees').classList.toggle('hidden', !myOpen);
    $('bMyRemontees').textContent = myOpen;

    const totalOpen = r.remontees.filter((x) => x.status !== 'done').length;
    $('bRemontees').classList.toggle('hidden', !totalOpen);
    $('bRemontees').textContent = totalOpen;

    // liste ou détail d'un métier
    const detail = !!S.refJob && !mineView;
    $('refListView').classList.toggle('hidden', detail);
    $('refDetailView').classList.toggle('hidden', !detail);
    if (detail) renderRefDetail();
}

function renderRefDetail() {
    const k = S.refJob;
    if (!k || !jobByKey(k)) { $('refDetail').innerHTML = '<div class="empty">Choisis un métier pour voir ses référents et ses remontées.</div>'; return; }
    $('refDetail').innerHTML = refDetailHTML(k);
    loadJobStats(k);
}

const candidatesFor = (k) => {
    const taken = new Set(refsOf(k).map((a) => a.identifier));
    return (S.data.members || []).filter((m) => !taken.has(m.identifier))
        .sort((a, b) => (b.rankOrder - a.rankOrder) || String(a.name).localeCompare(String(b.name)));
};

// fiche complète d'un métier (stats, référents, remontées) ; k sert à rendre les champs uniques
function refDetailHTML(k) {
    const job = jobByKey(k), r = R();
    const refs = refsOf(k);
    const canPost = r.canAssign || (r.myJobs || []).includes(k);
    const people = refs.length ? refs.map((a) => {
        const m = memberById(a.identifier) || { name: a.name, group: null };
        return `<div class="row">
            <div class="ico avatar"${avatarStyle(m)}>${avatarInner(m)}</div>
            <div class="main-txt"><b>${esc(m.name || a.name)}${dname(m)}${m.group ? rankPill(m) : ''}${onlinePill(m)}</b><small>Référent depuis le ${new Date(a.created_at * 1000).toLocaleDateString('fr-FR')}</small></div>
            ${r.canAssign ? `<div class="row-btns"><button class="btn small-red" data-refremove="${esc(a.identifier)}" data-job="${esc(k)}">Retirer</button></div>` : ''}
        </div>`;
    }).join('') : '<div class="empty">Aucun référent pour ce métier.</div>';

    let add = '';
    if (r.canAssign) {
        add = `<div class="ref-picker">
            <input class="input ref-pick-search" data-job="${esc(k)}" placeholder="Ajouter un référent : rechercher un membre…">
            <div class="ref-pick-list scroll hidden" id="refPickList-${esc(k)}"></div>
        </div>`;
    }

    const list = r.remontees.filter((x) => x.job_key === k);
    const rms = list.length ? list.map((x) => {
        const t = typeInfo(x.type);
        return `<div class="rm${x.status === 'done' ? ' done' : ''}">
            <div class="rm-top"><span class="rm-type" style="background:${esc(t.color)}">${esc(t.label)}</span>
                <span>${esc(x.author_name)} · ${new Date(x.created_at * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })}</span>
                ${r.canAssign ? `<button class="btn ${x.status === 'done' ? 'blue' : 'green'}" data-rmstatus="${x.id}" data-to="${x.status === 'done' ? 'open' : 'done'}">${x.status === 'done' ? 'Rouvrir' : 'Marquer traitée'}</button>` : ''}</div>
            <div class="rm-text">${esc(x.text)}</div>
            ${x.status === 'done' && x.handled_by ? `<div class="rm-done">Traitée par ${esc(x.handled_by)}${x.handled_at ? ' le ' + new Date(x.handled_at * 1000).toLocaleDateString('fr-FR') : ''}</div>` : ''}
        </div>`;
    }).join('') : '<div class="empty">Aucune remontée pour ce métier.</div>';

    const form = canPost ? `<div class="ref-form">
        <textarea id="rmText-${esc(k)}" maxlength="1500" placeholder="Décris la situation : problème rencontré, suggestion, information utile pour la direction…"></textarea>
        <div class="row2"><select id="rmType-${esc(k)}">${(r.types || []).map((t) => `<option value="${esc(t.key)}">${esc(t.label)}</option>`).join('')}</select>
        <button class="btn blue" data-rmsend="${esc(k)}">Envoyer la remontée</button></div>
    </div>` : '';

    // Discord du métier : salon + rôle mentionné lors des appels « on a besoin de vous »
    const dc = (r.discords || {})[k] || {};
    const discord = (canPost && r.jobDiscord) ? `<div class="ref-section">Discord du métier</div>
        <div class="ref-form job-discord">
            <div class="hint">Quand on appelle les membres de ce métier (bouton « 📩 Appeler les absents » ou appel automatique),
                un message mentionnant le rôle part aussi sur le Discord du métier. Sur ce Discord : Paramètres du salon > Intégrations > Webhooks > Nouveau webhook > Copier l\u2019URL.</div>
            <div class="row2">
                <input class="input" id="dcUrl-${esc(k)}" placeholder="${dc.has_webhook ? 'Webhook enregistré ✔ (colle une nouvelle URL pour le changer)' : 'URL du webhook (https://discord.com/api/webhooks/…)'}">
                <input class="input" id="dcRole-${esc(k)}" style="max-width:30%" placeholder="ID du rôle à mentionner" value="${esc(dc.role_id || '')}">
            </div>
            <div class="row2">
                <button class="btn blue" data-dcsave="${esc(k)}">Enregistrer</button>
                ${dc.has_webhook ? `<button class="btn green" data-dctest="${esc(k)}">Envoyer un test</button><button class="btn small-red" data-dcremove="${esc(k)}">Retirer</button>` : ''}
                <small class="hint" style="margin-left:auto">${dc.updated_by ? `Modifié par ${esc(dc.updated_by)} le ${new Date(dc.updated_at * 1000).toLocaleDateString('fr-FR')}` : 'Pas encore relié'}</small>
            </div>
        </div>` : '';

    const open = list.filter((x) => x.status !== 'done').length;
    return `
        <div class="ref-head"><span class="emo">${esc(job.emoji || '')}</span><div><b>${esc(job.label)}</b><small>${refs.length} référent(s) · ${open} remontée(s) ouverte(s)</small></div></div>
        <div class="ref-section">Activité du métier (7 derniers jours)</div>
        <div id="jobStats-${esc(k)}">${JOBSTATS_CACHE[k] || '<div class="empty">Chargement…</div>'}</div>
        <div class="ref-section">Référents</div>
        <div class="ref-people">${people}</div>
        ${add}
        ${discord}
        <div class="ref-section">Remontées</div>
        ${form}
        <div class="ref-people">${rms}</div>`;
}

const euro = (v) => `${Math.round(Number(v) || 0).toLocaleString('fr-FR')} €`;
const JOBSTATS_CACHE = {}; // dernières stats affichées (pas de « Chargement… » à chaque mise à jour)
async function loadJobStats(k) {
    const st = await post('staffdash_jobStats', { job: k });
    const box = document.getElementById(`jobStats-${k}`);
    if (!box) return;
    if (!st || !st.linked) {
        box.innerHTML = '<div class="empty">Métier non relié à un job ESX (esxJobs dans config/staffdash.lua).</div>';
        return;
    }
    const t = st.total;
    const kp = (label, value, sub, cls = '') => `<div class="kpi ${cls}"><small>${label}</small><b>${value}</b>${sub ? `<i>${sub}</i>` : ''}</div>`;
    const net = t.income - t.expense;
    const pad = (x) => String(x).padStart(2, '0');
    const days = [];
    for (let i = 6; i >= 0; i--) {
        const d = new Date((st.now - i * 86400) * 1000);
        const key = `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
        days.push({ d, v: st.daily[key] || { income: 0, expense: 0 } });
    }
    const max = Math.max(1, ...days.map((x) => Math.max(x.v.income, x.v.expense)));
    box.innerHTML = `<div class="job-stats">
            ${kp('Employés', t.employees, `${t.online} en ligne`)}
            ${kp('En service', t.dutyKnown ? t.duty : '—', t.dutyKnown ? 'en ce moment' : 'service non géré pour ce métier')}
            ${kp('Solde société', euro(t.balance), st.rows.length > 1 ? `${st.rows.length} sociétés` : esc(st.rows[0].label), 'money')}
            ${kp("Chiffre d'affaires", euro(t.income), 'entrées sur 7 jours', 'money')}
            ${kp('Dépenses', euro(t.expense), 'sorties sur 7 jours', 'neg')}
            ${kp('Résultat', `${net >= 0 ? '+' : '-'} ${euro(Math.abs(net))}`, '7 jours', net >= 0 ? 'money' : 'neg')}
        </div>
        <div class="job-chart">${days.map((x) => `<div class="d" data-tip="${x.d.toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' })} : + ${euro(x.v.income)} / - ${euro(x.v.expense)}"><div class="bars">
            <i style="height:${(x.v.income / max) * 100}%" title="+ ${euro(x.v.income)}"></i>
            <i class="out" style="height:${(x.v.expense / max) * 100}%" title="- ${euro(x.v.expense)}"></i></div>
            <small>${['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'][x.d.getDay()]}</small></div>`).join('')}</div>
        ${st.rows.length > 1 ? `<div class="job-split">${st.rows.map((r) => `<span>${esc(r.label)} : ${r.employees} employé(s), ${r.online} en ligne, solde ${r.balance == null ? '—' : euro(r.balance)}, CA ${euro(r.income)}</span>`).join('')}</div>` : ''}`;
    JOBSTATS_CACHE[k] = box.innerHTML;
}

function renderPicker(q, k) {
    const list = document.getElementById(`refPickList-${k}`);
    if (!list) return;
    q = String(q || '').toLowerCase();
    const items = candidatesFor(k).filter((m) => !q || [m.name, m.rank, m.discordName].some((t) => String(t || '').toLowerCase().includes(q)));
    list.innerHTML = items.length ? items.map((m) => `
        <div class="row click ref-pick" data-refpick="${esc(m.identifier)}" data-job="${esc(k)}">
            <div class="ico avatar"${avatarStyle(m)}>${avatarInner(m)}</div>
            <div class="main-txt"><b>${esc(m.name)}${dname(m)}${rankPill(m)}${onlinePill(m)}</b><small>${esc(m.rank)}</small></div>
        </div>`).join('') : '<div class="empty">Aucun membre.</div>';
}

async function refAction(name, body) {
    const res = await post(name, body);
    if (res && res.referents) { S.data.referents = res.referents; renderReferents(); }
    return res;
}

/* ---------- Joueurs ---------- */
const P = { search: '', sort: 'recent', asc: false, page: 0, data: null, detail: null, timer: null };
const KIND_LABEL = { jobcall: 'Appel métier', afkpromo: 'Zone AFK', welcome: 'Bienvenue', newbie: 'Nouveau joueur', absence: 'Tu nous manques', update: 'Mise à jour', groupcall: 'Cité en ville', milestone: 'Palier de jeu',
    anniversary: 'Anniversaire', company: 'Entreprise', bills: 'Factures', giveaway: 'Concours VIP', jobmotiv: 'Ton métier t\u2019attend', streak: 'Série de connexions', event: 'Événement', cityfull: 'Ville pleine', recap: 'Récap de la semaine', referral: 'Parrainage', squad: 'Joue avec tes amis', happyhour: 'Happy hour', missions: 'Missions de la semaine', missionsrem: 'Rappel missions', feedback: 'Pourquoi tu ne viens plus', orgidle: 'Ton organisation', newbieq: 'Pourquoi tu n\u2019es pas revenu (nouveaux)' };
const agoTs = (ts, now) => {
    if (!ts) return 'Jamais';
    const d = Math.max(0, now - ts);
    if (d < 300) return 'En ligne / à l\u2019instant';
    if (d < 3600) return `Il y a ${Math.floor(d / 60)} min`;
    if (d < 86400) return `Il y a ${Math.floor(d / 3600)} h`;
    const n = Math.floor(d / 86400);
    return n === 1 ? 'Hier' : `Il y a ${n} jours`;
};
const fdate = (ts) => (ts ? new Date(ts * 1000).toLocaleDateString('fr-FR') : '—');

// nouveau joueur : arrivé il y a moins de 7 jours ET moins de 2 h de jeu
const isNewbie = (p, now) => p.firstSeen > 0 && now - p.firstSeen < 7 * 86400 && (p.playMin || 0) < 120;
const newPill = (p, now) => (isNewbie(p, now) ? '<span class="new-pill" title="Nouveau joueur (moins de 2 h de jeu)">🆕 NEW</span>' : '');

async function loadPlayers() {
    const onlineTab = S.page === 'online';
    const data = await post('staffdash_players', { search: P.search, sort: P.sort, asc: P.asc, online: onlineTab, page: P.page });
    if (!data || !data.players) return;
    P.data = data;
    $('bOnline').classList.toggle('hidden', !data.online);
    $('bOnline').textContent = data.online;
    $('plOnlineCount').textContent = data.online;
    if (!onlineTab) $('plTotal').textContent = data.total.toLocaleString('fr-FR');
    else if (P.totalAll == null) post('staffdash_players', { page: 0 }).then((all) => { if (all && all.total != null) { P.totalAll = all.total; $('plTotal').textContent = all.total.toLocaleString('fr-FR'); } });
    if (!onlineTab) P.totalAll = data.total;
    renderPlayers();
}
// « Nouveau » : date d'arrivée sur le serveur
function arrival(ts, now) {
    const n = Math.floor(Math.max(0, now - ts) / 86400);
    if (n === 0) return "Aujourd'hui";
    if (n === 1) return 'Hier';
    if (n < 31) return `Il y a ${n} j`;
    return new Date(ts * 1000).toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit', year: '2-digit' });
}

function renderPlayers() {
    const d = P.data;
    if (!d) { $('plList').innerHTML = '<div class="empty">Chargement…</div>'; return; }
    document.querySelectorAll('#plTabs button').forEach((b) => b.classList.toggle('active', b.dataset.tab === (S.page === 'online' ? 'online' : 'players')));
    document.querySelectorAll('#plCols button').forEach((b) => {
        b.classList.toggle('sorted', b.dataset.sort === P.sort);
        b.classList.toggle('asc', b.dataset.sort === P.sort && P.asc);
    });
    // nombre à côté du titre : joueurs connectés / joueurs inscrits
    if (S.page === 'online' || S.page === 'players') {
        const n = S.page === 'online' ? d.online : d.total;
        $('pageTitle').innerHTML = `${esc(TITLES[S.page])}<span class="title-count${S.page === 'online' ? ' on' : ''}">${n.toLocaleString('fr-FR')}</span>`;
    }
    $('plList').innerHTML = d.players.length ? d.players.map((p) => `
        <div class="row click" data-player="${esc(p.identifier)}">
            <div class="ico avatar">${esc(initials(p.rpName || p.pseudo || '?'))}</div>
            <div class="main-txt"><b>${esc(p.rpName || 'Sans personnage')}${newPill(p, d.now)}${p.online ? '<span class="online">En ligne</span>' : ''}</b><small>${esc(p.pseudo || '')}${p.serverId ? ' · ID ' + p.serverId : ''}</small></div>
            <div class="num">${p.job ? esc(p.job.label) + `<small>${esc(p.job.grade || '')}</small>` : '—'}</div>
            <div class="num">${p.job2 ? esc(p.job2.label) + `<small>${esc(p.job2.grade || '')}</small>` : '—'}</div>
            <div class="num">${euro(p.bank)}</div>
            <div class="num">${euro(p.cash)}</div>
            <div class="num">${hours(p.playMin)}</div>
            <div class="num ${!p.online && d.now - p.lastSeen > 7 * 86400 ? 'inactive-tag' : ''}">${p.online ? 'En ligne' : agoTs(p.lastSeen, d.now)}</div>
            <div class="num">${p.firstSeen ? arrival(p.firstSeen, d.now) : '—'}</div>
        </div>`).join('') : '<div class="empty">Aucun joueur trouvé.</div>';
    const pages = Math.max(1, Math.ceil(d.total / d.per));
    $('plInfo').textContent = `${d.total.toLocaleString('fr-FR')} joueur(s) · page ${d.page + 1} / ${pages} · ${d.online} en ligne`;
    $('plPrev').disabled = d.page <= 0;
    $('plNext').disabled = d.page + 1 >= pages;
}

// identifiant ESX (« char1:abc… » ou « abc… ») -> licence txAdmin « license:abc… »
const licenseOf = (identifier) => {
    const h = String(identifier || '').match(/([0-9a-f]{20,})$/i);
    return h ? 'license:' + h[1] : String(identifier || '');
};

function copyText(text) {
    const t = document.createElement('textarea');
    t.value = text;
    t.style.position = 'fixed'; t.style.opacity = '0';
    document.body.appendChild(t);
    t.select();
    let ok = false;
    try { ok = document.execCommand('copy'); } catch (e) { ok = false; }
    t.remove();
    return ok;
}

function openUrl(url) {
    // le jeu ouvre l'adresse dans le navigateur de Windows (via la page principale de PRLF_Core)
    post('staffdash_openurl', { url });
    return true;
}

async function openPlayer(id) {
    $('plListView').classList.add('hidden');
    $('plDetailView').classList.remove('hidden');
    $('plDetail').innerHTML = '<div class="empty">Chargement…</div>';
    const p = await post('staffdash_playerDetail', { identifier: id });
    if (!p || !p.identifier) { $('plDetail').innerHTML = '<div class="empty">Joueur introuvable.</div>'; return; }
    const kp = (label, value, sub, cls = '') => `<div class="kpi ${cls}"><small>${label}</small><b>${value}</b>${sub ? `<i>${sub}</i>` : ''}</div>`;
    const st = p.group && p.group !== 'user' ? rankStyle(p.group) : null;
    const grp = p.group && p.group !== 'user'
        ? `<span class="rank-pill coded"${st ? ` style="background:${esc(st.color)}"` : ''}>${esc(st ? st.code : p.group)}</span>` : '';
    const sanctions = (p.sanctions || []).map((x) => `<div class="abs-row"><b>${esc(x.type)}</b><small>${esc(x.content || '')}${x.admin ? ' · par ' + esc(x.admin) : ''}</small><span style="margin-left:auto;color:var(--white-70)">${fdate(x.ts)}</span></div>`).join('')
        || '<div class="empty">Aucune sanction enregistrée.</div>';
    const msgs = (p.messages || []).map((m) => `<div class="abs-row"><b>${esc(KIND_LABEL[m.kind] || m.kind)}</b><span style="margin-left:auto;color:var(--white-70)">${new Date(m.sent_at * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })}</span></div>`).join('')
        || '<div class="empty">Aucun message privé envoyé.</div>';
    $('plDetail').innerHTML = `
        <div class="ref-head"><div class="sd-avatar">${esc(initials(p.rpName || p.pseudo || '?'))}</div>
            <div><b>${esc(p.rpName || 'Sans personnage')} ${grp}${newPill(p, p.now)}${p.online ? '<span class="online">En ligne</span>' : ''}</b>
            <small>${esc(p.pseudo || p.wolfName || '')}${p.serverId ? ' · ID ' + p.serverId : ''} · ${esc(p.identifier)}${p.discordId ? ' · Discord ' + esc(p.discordId) : ''}</small></div></div>
        <div class="pl-ban">
            <button class="btn small-red" data-txban="${esc(licenseOf(p.identifier))}" data-sid="${p.online && p.serverId ? p.serverId : ''}">🔨 Bannir sur txAdmin</button>
            <button class="ghost" data-copy="${esc(licenseOf(p.identifier))}">Copier la licence</button>
            <span class="hint" id="banHint">${p.online && p.serverId ? 'Connecté : ouvre le menu txAdmin en jeu sur ce joueur (ID ' + p.serverId + ')' : 'Hors ligne : ouvre txAdmin dans ton navigateur, licence copiée'} · ${esc(licenseOf(p.identifier))}</span>
        </div>
        <div class="ref-section">Identité</div>
        <div class="pl-grid">
            ${kp('Nom RP', esc(p.rpName || '—'), p.dateofbirth ? 'Né(e) le ' + esc(p.dateofbirth) : '')}
            ${kp('Sexe / taille', esc((p.sex === 'm' ? 'Homme' : p.sex === 'f' ? 'Femme' : (p.sex || '—'))), p.height ? esc(p.height) + ' cm' : '')}
            ${kp('Téléphone', esc(p.phone || '—'))}
            ${kp('Véhicules', p.vehicles != null ? p.vehicles : '—', 'possédés')}
        </div>
        <div class="ref-section">Métiers et argent</div>
        <div class="pl-grid">
            ${kp('Métier', p.job ? esc(p.job.label) : '—', p.job ? esc(p.job.grade || '') : '')}
            ${kp('Job 2 / Organisation', p.job2 ? esc(p.job2.label) : '—', p.job2 ? esc(p.job2.grade || '') : '')}
            ${kp('Banque', euro(p.bank), p.online ? 'en direct' : 'dernière sauvegarde', 'sd-money')}
            ${kp('Liquide', euro(p.cash), p.dirty ? 'argent sale : ' + euro(p.dirty) : '')}
        </div>
        <div class="ref-section">Activité</div>
        <div class="pl-grid">
            ${kp('Première connexion', fdate(p.firstSeen))}
            ${kp('Dernière connexion', p.online ? 'En ligne' : agoTs(p.lastSeen, p.now), p.online ? '' : fdate(p.lastSeen))}
            ${kp('Temps de jeu', hours(p.playMin), p.milestone ? 'palier ' + p.milestone + ' h atteint' : '')}
            ${kp('Messages Discord', p.optout ? 'Désinscrit' : (p.discordId ? 'Actifs' : 'Discord inconnu'), p.lastBonus ? 'dernier bonus de retour : ' + fdate(p.lastBonus) : '', p.optout ? 'neg' : '')}
            ${p.bills ? kp('Factures impayées', p.bills.count, p.bills.count ? euro(p.bills.total) : '', p.bills.count ? 'neg' : '') : ''}
        </div>
        <div class="pl-two">
            <div><div class="ref-section">Sanctions (wolf-admin)</div>${sanctions}</div>
            <div><div class="ref-section">Messages privés reçus</div>${msgs}</div>
        </div>`;
}

/* ---------- Analyse ---------- */
async function loadAnalysis(silent) {
    if (!silent) $('anBody').innerHTML = '<div class="empty">Chargement…</div>';
    const [a, dq] = await Promise.all([post('staffdash_analysis'), post('staffdash_dmQueue')]);
    QUEUE.data = dq && !dq.error ? dq : null;
    if (!a || a.now == null) { if (!silent) $('anBody').innerHTML = '<div class="empty">Impossible de charger l\u2019analyse.</div>'; return; }
    const kp = (label, value, sub, cls = '') => `<div class="kpi ${cls}"><small>${label}</small><b>${value}</b>${sub ? `<i>${sub}</i>` : ''}</div>`;
    const pctv = (r) => (r && r.total ? Math.round((r.back / r.total) * 100) : null);
    const d1 = pctv(a.retentionD1), d7 = pctv(a.retentionD7);
    const pad = (x) => String(x).padStart(2, '0');
    const days = (map, n) => {
        const out = [];
        for (let i = n - 1; i >= 0; i--) {
            const t = new Date((a.now - i * 86400) * 1000);
            const key = `${t.getFullYear()}-${pad(t.getMonth() + 1)}-${pad(t.getDate())}`;
            out.push({ t, v: map[key] || {} });
        }
        return out;
    };
    const dm = {}; (a.daily || []).forEach((r) => (dm[r.d] = { sent: Number(r.sent) || 0, failed: Number(r.failed) || 0 }));
    const nw = {}; (a.newDaily || []).forEach((r) => (nw[r.d] = { n: Number(r.n) || 0 }));
    const dmDays = days(dm, 14), nwDays = days(nw, 14);
    const maxDm = Math.max(1, ...dmDays.map((x) => (x.v.sent || 0) + (x.v.failed || 0)));
    const maxNw = Math.max(1, ...nwDays.map((x) => x.v.n || 0));
    const dayLbl = (t) => `${pad(t.getDate())}/${pad(t.getMonth() + 1)}`;
    const kinds = (a.kinds || []).map((k) => {
        const sent = Number(k.sent) || 0, back = Number(k.returned) || 0, r = sent ? Math.round((back / sent) * 100) : 0;
        return `<div class="an-line dm-click" data-dmkind="${esc(k.kind)}" title="Clic pour voir à qui il a été envoyé"><span>${esc(KIND_LABEL[k.kind] || k.kind)}</span><span>${sent}</span><span>${back}</span>
            <span class="an-rate"><span class="obj-bar ${barCls(r * 2)}"><span style="width:${r}%"></span></span>${r} %</span></div>`;
    }).join('') || '<div class="empty">Aucun message envoyé ces 30 derniers jours.</div>';
    const q = a.queue;
    const queueTxt = q ? `${q.size} en attente${q.blockedUntil ? ' · suspendu par Discord jusqu\u2019à ' + new Date(q.blockedUntil * 1000).toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' }) : ''}` : 'module « retour » inactif';
    const recent = (a.recent || []).map((r) => `<div class="r"><b>${esc(KIND_LABEL[r.kind] || r.kind)}</b><span>${esc(r.name || '')}</span><span>${new Date(r.sent_at * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })}</span></div>`).join('')
        || '<div class="empty">Aucun message pour le moment.</div>';

    $('anBody').innerHTML = `
        <div class="ref-section">Messages privés Discord</div>
        <div class="an-grid">
            <div class="dm-click" data-dmtoday="1" title="Clic pour le détail">${kp("Envoyés aujourd'hui", `${a.today} / ${a.maxPerDay}`, queueTxt + ' · détail')}</div>
            <div class="dm-click" data-dmall="1" title="Clic pour le détail">${kp('Envoyés au total', a.totalSent.toLocaleString('fr-FR'), `${a.totalFailed} impossible(s) · détail`)}</div>
            ${kp('Joueurs joignables', a.withDiscord.toLocaleString('fr-FR'), 'Discord connu')}
            ${kp('Désinscrits', a.optouts, '/mp off', a.optouts ? 'neg' : '')}
            ${kp('Bonus de retour', a.bonus30, `30 derniers jours · ${a.newbieBonus} cadeau(x) nouveaux`, 'sd-money')}
        </div>
        <div class="an-row">
            <div class="box"><div class="box-head"><span>Messages envoyés (14 jours)</span></div>
                <div class="an-bars">${dmDays.map((x) => `<div class="d" data-dmday="${x.t.getFullYear()}-${String(x.t.getMonth() + 1).padStart(2, '0')}-${String(x.t.getDate()).padStart(2, '0')}" data-tip="${dayLbl(x.t)} : ${x.v.sent || 0} envoyé(s), ${x.v.failed || 0} impossible(s) · clic pour le détail"><div class="b">
                    <i style="height:${((x.v.sent || 0) / maxDm) * 100}%" title="${x.v.sent || 0} envoyé(s)"></i>
                    <i class="ko" style="height:${((x.v.failed || 0) / maxDm) * 100}%" title="${x.v.failed || 0} impossible(s)"></i></div>
                    <small>${dayLbl(x.t)}</small></div>`).join('')}</div></div>
            <div class="box"><div class="box-head"><span>Efficacité par message (30 jours)</span></div>
                <div class="an-table"><div class="an-line head"><span>Message</span><span>Envoyés</span><span>Revenus</span><span>Taux de retour</span></div>${kinds}</div></div>
        </div>
        <div class="ref-section">Joueurs</div>
        <div class="an-grid">
            ${kp('Joueurs inscrits', a.players.toLocaleString('fr-FR'), `${a.online} en ligne maintenant`)}
            ${kp('Actifs', a.active1, `24 h · ${a.active7} sur 7 j · ${a.active30} sur 30 j`)}
            ${kp('Nouveaux revenus le lendemain', d1 == null ? '—' : d1 + ' %', a.retentionD1.total ? `${a.retentionD1.back} / ${a.retentionD1.total} (30 j)` : 'pas encore de données', d1 != null && d1 < 40 ? 'neg' : 'sd-money')}
            ${kp('Nouveaux encore là à 7 jours', d7 == null ? '—' : d7 + ' %', a.retentionD7.total ? `${a.retentionD7.back} / ${a.retentionD7.total} (30 j)` : 'pas encore de données', d7 != null && d7 < 25 ? 'neg' : 'sd-money')}
            ${kp('Temps de jeu moyen', hours(a.avgPlay), 'joueurs actifs sur 30 j')}
        </div>
        <div class="an-row">
            <div class="box"><div class="box-head"><span>Nouveaux joueurs (14 jours)</span></div>
                <div class="an-bars">${nwDays.map((x) => `<div class="d" data-tip="${dayLbl(x.t)} : ${x.v.n || 0} nouveau(x) joueur(s)"><div class="b"><i class="nw" style="height:${((x.v.n || 0) / maxNw) * 100}%" title="${x.v.n || 0} nouveau(x)"></i></div><small>${dayLbl(x.t)}</small></div>`).join('')}</div></div>
            <div class="box"><div class="box-head"><span>Derniers messages envoyés</span></div><div class="an-recent">${recent}</div></div>
        </div>
        ${firstSessionBox(a.firstSession)}
        ${feedbackBox(a.feedbackNew, 'Pourquoi les nouveaux ne reviennent pas (60 jours)')}
        ${feedbackBox(a.feedback)}
        ${queueBox(QUEUE.data)}`;
}

// « Pourquoi tu ne viens plus ? » : réponses des joueurs absents (60 jours)
// ParislifeRP : combien de temps les nouveaux restent lors de leur 1re session, et combien reviennent
function firstSessionBox(fs) {
    if (!fs) return '';
    if (!fs.total) return `<div class="box"><div class="box-head"><span>Durée de la 1re session des nouveaux (30 jours)</span></div>
        <div class="empty">Pas encore de données : les nouveaux joueurs arrivés à partir de maintenant seront mesurés.</div></div>`;
    const max = Math.max(1, ...fs.buckets.map((b) => b.n));
    const rows = fs.buckets.map((b) => {
        const part = Math.round((b.n / fs.total) * 100), back = b.n ? Math.round((b.back / b.n) * 100) : 0;
        return `<div class="an-line fb-line"><span>${esc(b.label)}</span><span>${b.n} (${part} %)</span>
            <span class="an-rate"><span class="obj-bar ${barCls(back * 2)}"><span style="width:${back}%"></span></span>${back} % revenus</span></div>`;
    }).join('');
    return `<div class="box"><div class="box-head"><span>Durée de la 1re session des nouveaux (30 jours)</span>
        <small class="hint">${fs.total} nouveau(x) mesuré(s)</small></div>
        <div class="an-table"><div class="an-line fb-line head"><span>Durée</span><span>Joueurs</span><span>Revenus ensuite</span></div>${rows}</div></div>`;
}

function feedbackBox(f, title) {
    if (!f) return '';
    const max = Math.max(1, ...(f.answers || []).map((x) => x.n));
    const rows = (f.answers || []).map((x) => `<div class="an-line fb-line"><span>${esc(x.emoji)} ${esc(x.label)}</span><span>${x.n}</span>
        <span class="an-rate"><span class="obj-bar"><span style="width:${Math.round((x.n / max) * 100)}%"></span></span>${f.answered ? Math.round((x.n / f.answered) * 100) : 0} %</span></div>`).join('')
        || '<div class="empty">Pas encore de réponse.</div>';
    return `<div class="box"><div class="box-head"><span>${title || 'Pourquoi les joueurs ne viennent plus (60 jours)'}</span>
        <small class="hint">${f.answered} réponse(s) sur ${f.sent} question(s) envoyée(s)</small></div>
        <div class="an-table"><div class="an-line fb-line head"><span>Raison</span><span>Joueurs</span><span>Part</span></div>${rows}</div></div>`;
}

/* ---------- Analyse > Métiers / Jobs 2 ---------- */
const AN = { tab: 'general', jobs: null, sort: 'players', asc: false, search: '', open: {} };

async function loadAnalysisTab(silent) {
    document.querySelectorAll('#anTabs button').forEach((b) => b.classList.toggle('active', b.dataset.an === AN.tab));
    $('jobSearch').classList.toggle('hidden', AN.tab === 'general' || AN.tab === 'afk' || AN.tab === 'vehicles');
    $('jobSearch').placeholder = AN.tab === 'cites' ? 'Rechercher une cité' : AN.tab === 'groupes' ? 'Rechercher un groupe'
        : AN.tab === 'illegal' ? 'Rechercher une cité ou un groupe' : 'Rechercher un métier';
    if (AN.tab === 'general') return loadAnalysis(silent);
    if (AN.tab === 'afk') return loadAfk(silent);
    if (AN.tab === 'vehicles') { if (!silent) VEH.msg = null; return loadVehicles(silent); }
    if (!silent || !AN.jobs) { if (!silent) $('anBody').innerHTML = '<div class="empty">Chargement…</div>'; }
    const data = await post('staffdash_jobsOverview');
    if (!data || !data.jobs) { if (!silent) $('anBody').innerHTML = '<div class="empty">Impossible de charger les métiers.</div>'; return; }
    AN.jobs = data;
    renderJobs();
}

// Cités / Groupes : jobs 2 reconnus par leur nom affiché (« [Cité] Sevran », « [Groupe] Les Russes »)
// Jobs 2 illégaux : reconnus par leur nom affiché (« [Cité] … », « [Groupe] … ») ou par ces mots
// (nom affiché OU nom technique). Ajoute ici les organisations qui n'ont ni « Cité » ni « Groupe » dans leur nom.
const ILLEGAL_RE = /cit[ée]|groupe|gang|orga|ill[ée]gal|favela|gitan/i;
const isIllegal = (j) => ILLEGAL_RE.test(j.label) || ILLEGAL_RE.test(j.name);
const JOB2_KIND = {
    cites:   { label: 'Cités',   one: 'Cité',   test: (j) => /cit[ée]/i.test(j.label) },
    groupes: { label: 'Groupes', one: 'Groupe', test: (j) => isIllegal(j) && !/cit[ée]/i.test(j.label) },
    // tout l'illégal : cités + groupes + jobs 2 marqués « illégal »
    illegal: { label: 'Illégal', one: 'Organisation illégale', test: isIllegal },
};

function renderJobs() {
    const d = AN.jobs;
    if (!d) return;
    const kind = JOB2_KIND[AN.tab];
    const second = !!kind;
    if (second && !d.jobs2) { $('anBody').innerHTML = '<div class="empty">Ton serveur n\u2019a pas de job 2.</div>'; return; }
    let list = second ? d.jobs2.filter(kind.test) : d.jobs;
    list = (list || []).slice();
    const q = AN.search.toLowerCase();
    if (q) list = list.filter((j) => String(j.label).toLowerCase().includes(q) || String(j.name).toLowerCase().includes(q));
    const val = {
        label: (j) => String(j.label).toLowerCase(), players: (j) => j.players, active7: (j) => j.active7,
        online: (j) => j.online, duty: (j) => j.duty, society: (j) => (j.society == null ? -1 : j.society),
    }[AN.sort] || ((j) => j.players);
    list.sort((a, b) => { const x = val(a), y = val(b); const c = typeof x === 'string' ? x.localeCompare(y) : x - y; return AN.asc ? c : -c; });

    const all = second ? d.jobs2.filter(kind.test) : d.jobs;
    const tot = (k) => all.reduce((n, j) => n + (j[k] || 0), 0);
    const unemployed = all.filter((j) => /unemployed|chomeur|civil|sans/i.test(j.name)).reduce((n, j) => n + j.players, 0);
    const maxP = Math.max(1, ...all.map((j) => j.players));
    const kp = (label, value, sub, cls = '') => `<div class="kpi ${cls}"><small>${label}</small><b>${value}</b>${sub ? `<i>${sub}</i>` : ''}</div>`;
    const head = (k, label) => `<button data-jsort="${k}" class="${AN.sort === k ? 'sorted' + (AN.asc ? ' asc' : '') : ''}">${label}</button>`;
    const rows = list.map((j) => {
        const grades = (j.grades || []).slice().sort((a, b) => b.grade - a.grade)
            .map((g) => `<span class="jb-grade">${esc(g.label)}<b>${g.count}</b></span>`).join('') || '<span class="jb-grade">Aucun joueur</span>';
        return `<div class="jb-item${AN.open[j.name] ? ' open' : ''}">
            <div class="jb-row" data-job="${esc(j.name)}">
                <div><b>${esc(j.label)}</b><small>${esc(j.name)}</small><div class="jb-bar"><span style="width:${(j.players / maxP) * 100}%"></span></div></div>
                <div><b>${j.players.toLocaleString('fr-FR')}</b></div>
                <div class="${j.active7 ? '' : 'dim'}">${j.active7}</div>
                <div class="${j.online ? 'on' : 'dim'}">${j.online}</div>
                <div class="${j.duty ? 'on' : 'dim'}">${second ? '—' : j.duty}</div>
                <div class="${j.society == null ? 'dim' : 'money'}">${j.society == null ? '—' : euro(j.society)}</div>
                <div class="arrow">›</div>
            </div>
            <div class="jb-grades">${grades}<button class="btn small-blue jb-call" data-call="${esc(j.name)}" data-second="${second ? 1 : 0}">📩 Appeler les absents</button></div>
        </div>`;
    }).join('') || (second ? `<div class="empty">Aucun(e) ${kind.one.toLowerCase()} trouvé(e).</div>` : '<div class="empty">Aucun métier trouvé.</div>');

    $('anBody').innerHTML = `
        <div class="an-grid">
            ${kp(second ? kind.label : 'Métiers', all.length, `${all.filter((j) => j.players > 0).length} avec au moins un membre`)}
            ${kp(second ? 'Membres' : 'Joueurs', tot('players').toLocaleString('fr-FR'), second ? (AN.tab === 'illegal' ? 'dans l\u2019illégal' : `dans une ${kind.one.toLowerCase()}`) : (unemployed ? `${unemployed.toLocaleString('fr-FR')} sans emploi` : ''))}
            ${kp('Actifs sur 7 jours', tot('active7').toLocaleString('fr-FR'), 'connectés cette semaine')}
            ${kp('En ligne', tot('online'), `${d.online} joueurs connectés au total`, 'sd-money')}
            ${second ? kp('Le plus peuplé', esc((all.slice().sort((a, b) => b.players - a.players)[0] || {}).label || '—'), '') : kp('En service', tot('duty'), 'métiers qui gèrent la prise de service')}
        </div>
        <div class="jb-cols">${head('label', second ? kind.one : 'Métier')}${head('players', second ? 'Membres' : 'Joueurs')}${head('active7', 'Actifs 7 j')}${head('online', 'En ligne')}${head('duty', 'En service')}${head('society', 'Solde société')}<span></span></div>
        <div class="jb-list">${rows}</div>`;
}

/* ---------- Analyse > Zone AFK ---------- */
async function loadAfk(silent) {
    if (!silent) $('anBody').innerHTML = '<div class="empty">Chargement…</div>';
    const a = await post('staffdash_afk');
    if (!a || a.missing) { $('anBody').innerHTML = '<div class="empty">La zone AFK (addon de PRLF_discordRPC) n\u2019est pas lancée sur le serveur.</div>'; return; }
    if (a.error || !a.players) { if (!silent) $('anBody').innerHTML = '<div class="empty">Impossible de charger la zone AFK.</div>'; return; }
    const kp = (label, value, sub, cls = '') => `<div class="kpi ${cls}"><small>${label}</small><b>${value}</b>${sub ? `<i>${sub}</i>` : ''}</div>`;
    const mult = (v) => '×' + String(Math.round((v || 1) * 100) / 100).replace('.', ',');
    const medal = (r) => (r === 1 ? '🥇' : r === 2 ? '🥈' : r === 3 ? '🥉' : r);
    const set = a.settings || {};
    const pad = (x) => String(x).padStart(2, '0');
    const map = {}; (a.daily || []).forEach((r) => (map[r.d] = { e: Number(r.e) || 0, n: Number(r.n) || 0, m: Number(r.m) || 0 }));
    const days = [];
    for (let i = 13; i >= 0; i--) {
        const t = new Date((a.now - i * 86400) * 1000);
        const key = `${t.getFullYear()}-${pad(t.getMonth() + 1)}-${pad(t.getDate())}`;
        days.push({ lbl: `${pad(t.getDate())}/${pad(t.getMonth() + 1)}`, v: map[key] || { e: 0, n: 0, m: 0 } });
    }
    const maxE = Math.max(1, ...days.map((x) => x.v.e));
    const players = a.players.map((p) => `
        <div class="an-line afk-line">
            <span><b>${esc(p.name || p.pseudo)}</b><small>${esc(p.pseudo || '')} · ID ${p.id}</small></span>
            <span>${hours(p.minutes)}</span>
            <span class="afk-m">${mult(p.multiplier)}</span>
            <span>${euro(p.hourly)} / h</span>
            <span class="money">${euro(p.earned)}</span>
        </div>`).join('') || '<div class="empty">Personne en zone AFK en ce moment.</div>';
    const top = (a.top || []).map((r) => `
        <div class="an-line afk-top${r.rank <= 3 ? ' t' + r.rank : ''}">
            <span><b>${medal(r.rank)}</b> ${esc(r.name)}</span><span>${hours(r.minutes)}</span><span class="money">${euro(r.earned)}</span><span>${r.gc ? r.gc + ' GC' : ''}</span>
        </div>`).join('') || '<div class="empty">Personne cette semaine.</div>';
    const last = a.lastPaid && (a.lastPaid.winners || []).length
        ? `Dernier versement le ${new Date(a.lastPaid.at * 1000).toLocaleDateString('fr-FR')} : ${(a.lastPaid.winners || []).map((w, i) => `${medal(i + 1)} ${esc(w.name)} (${w.gc} GC)`).join(' · ')}`
        : 'Aucun versement pour le moment.';

    $('anBody').innerHTML = `
        <div class="an-grid">
            ${kp('En zone AFK', `${a.players.length}`, 'joueurs en ce moment', a.players.length ? 'sd-money' : '')}
            ${kp("Versé aujourd'hui", euro(a.today.earned), `${a.today.players} joueur(s) · ${hours(a.today.minutes)}`)}
            ${kp('Versé cette semaine', euro(a.week.earned), `${a.week.players} joueur(s) · ${hours(a.week.minutes)}`)}
            ${kp('Gains', `${euro(set.base)} / h`, `+${String(set.step).replace('.', ',')} par heure · jusqu'à ${mult(set.max)}`)}
            ${kp('Récompenses', (set.rewards || []).join(' · '), `GC au top 3, chaque dimanche à ${set.payHour} h`)}
        </div>
        <div class="box"><div class="box-head"><span>Joueurs en zone AFK maintenant</span></div>
            <div class="an-table"><div class="an-line afk-line head"><span>Joueur</span><span>Temps</span><span>Multiplicateur</span><span>Gain actuel</span><span>Gagné ici</span></div>${players}</div></div>
        <div class="an-row">
            <div class="box"><div class="box-head"><span>Classement de la semaine</span></div>
                <div class="an-table"><div class="an-line afk-top head"><span>Joueur</span><span>Temps</span><span>Gain</span><span>Récompense</span></div>${top}</div>
                <div class="hint" style="margin-top:1vh">${last}</div></div>
            <div class="box"><div class="box-head"><span>Argent versé en zone AFK (14 jours)</span></div>
                <div class="an-bars">${days.map((x) => `<div class="d" data-tip="${x.lbl} : ${euro(x.v.e)} versés · ${x.v.n} joueur(s) · ${hours(x.v.m)}"><div class="b"><i class="nw" style="height:${(x.v.e / maxE) * 100}%"></i></div><small>${x.lbl}</small></div>`).join('')}</div></div>
        </div>`;
}

/* ---------- Analyse > Véhicules (module vehusage) ---------- */
const VEH = { data: null, msg: null };
async function loadVehicles(silent) {
    if (!silent) $('anBody').innerHTML = '<div class="empty">Chargement…</div>';
    const v = await post('staffdash_vehicles');
    if (!v || v.missing) { $('anBody').innerHTML = '<div class="empty">Le suivi des véhicules n’est pas encore prêt (base de données).</div>'; return; }
    if (v.loading) { if (!silent) $('anBody').innerHTML = '<div class="empty">Calcul en cours, réessaie dans quelques secondes…</div>'; return; }
    if (v.error || !v.never) { if (!silent) $('anBody').innerHTML = '<div class="empty">Impossible de charger les véhicules.</div>'; return; }
    VEH.data = v;
    renderVehicles();
}

function renderVehicles() {
    const v = VEH.data;
    if (!v) return;
    const kp = (label, value, sub, cls = '') => `<div class="kpi ${cls}"><small>${label}</small><b>${value}</b>${sub ? `<i>${sub}</i>` : ''}</div>`;
    const day = (t) => new Date(t * 1000).toLocaleDateString('fr-FR');
    const ago = (t) => { const d = Math.floor((v.now - t) / 86400); return d <= 0 ? "aujourd'hui" : `il y a ${d} jour${d > 1 ? 's' : ''}`; };
    const delBtn = (x) => x.folder
        ? `<button class="btn small-red" data-vehdel="${esc(x.folder)}" data-vehres="${esc(x.res)}" data-vehnom="${esc(x.nom)}" data-vehwith="${esc((x.with || []).join(', '))}">Supprimer</button>`
        : '<span class="hint">—</span>';
    const withTxt = (x) => (x.with && x.with.length ? `<small>même dossier que : ${esc(x.with.join(', '))}</small>` : '');
    const never = v.never.map((x) => `<div class="an-line veh-line"><span><b>${esc(x.nom)}</b>${withTxt(x)}</span><span>—</span><span>${delBtn(x)}</span></div>`).join('')
        || '<div class="empty">Aucun : tous les véhicules ont été conduits au moins une fois.</div>';
    const old = v.old.map((x) => `<div class="an-line veh-line"><span><b>${esc(x.nom)}</b>${withTxt(x)}</span><span>${day(x.date)}<small>${ago(x.date)}</small></span><span>${delBtn(x)}</span></div>`).join('')
        || `<div class="empty">Aucun véhicule abandonné depuis plus de ${v.days} jours.</div>`;
    const deleted = (v.deleted || []).map((d) => `<div class="an-line veh-line"><span><b>${esc(d.models.join(', '))}</b><small>dossier ${esc(d.folder)}</small></span><span>${day(d.at)}<small>par ${esc(d.by)}</small></span><span><button class="btn small-blue" data-vehrestore="${esc(d.id)}" data-vehnom="${esc(d.models.join(', '))}">Restaurer</button></span></div>`).join('');
    const warn = v.waitDays
        ? `<div class="veh-warn">Le suivi a commencé le ${day(v.since)}. Attends encore <b>${v.waitDays} jour${v.waitDays > 1 ? 's' : ''}</b> avant de supprimer quoi que ce soit : un véhicule « jamais conduit » n’a peut-être juste pas encore été sorti.</div>`
        : '';
    const msg = VEH.msg ? `<div class="veh-warn ${VEH.msg.ok ? 'ok' : ''}">${VEH.msg.text}</div>` : '';
    const head = '<div class="an-line veh-line head"><span>Modèle</span><span>Dernière utilisation</span><span></span></div>';
    $('anBody').innerHTML = `
        ${msg}${warn}
        <div class="an-grid">
            ${kp('Modèles installés', v.total, 'PRLF_CoreVehicules')}
            ${kp('Jamais conduits', v.never.length, `depuis le ${day(v.since)}`, v.never.length ? 'neg' : '')}
            ${kp(`Plus de ${v.days} jours`, v.old.length, 'sans être conduits', v.old.length ? 'neg' : '')}
            ${kp('Utilisés', v.used, `ces ${v.days} derniers jours`, 'sd-money')}
        </div>
        <div class="an-row">
            <div class="box"><div class="box-head"><span>Jamais conduits depuis le début du suivi · ${v.never.length}</span></div>
                <div class="an-table">${head}${never}</div></div>
            <div class="box"><div class="box-head"><span>Pas conduits depuis plus de ${v.days} jours · ${v.old.length}</span></div>
                <div class="an-table">${head}${old}</div></div>
        </div>
        ${deleted ? `<div class="box"><div class="box-head"><span>Supprimés · effectif au prochain redémarrage du serveur</span></div>
            <div class="an-table"><div class="an-line veh-line head"><span>Véhicule</span><span>Supprimé le</span><span></span></div>${deleted}</div></div>` : ''}`;
}

document.addEventListener('click', (e) => {
    const del = e.target.closest('[data-vehdel]');
    const rest = e.target.closest('[data-vehrestore]');
    if (del) {
        const d = del.dataset;
        const all = d.vehwith ? `${d.vehnom}, ${d.vehwith}` : d.vehnom;
        confirmBox(`Supprimer ${all} ?`,
            `Les dossiers stream et data « ${d.vehdel} » seront retirés de ${d.vehres}`
            + (d.vehwith ? ` (ce dossier contient aussi : ${d.vehwith})` : '')
            + '. Ils sont gardés de côté : tu pourras les restaurer. Effectif au prochain redémarrage du serveur.',
            async () => {
                const r = await post('staffdash_vehicleDelete', { res: d.vehres, folder: d.vehdel });
                VEH.msg = r && r.ok
                    ? { ok: true, text: `<b>${esc(r.models.join(', '))}</b> supprimé. Le véhicule disparaîtra au prochain redémarrage du serveur.` }
                    : { ok: false, text: `Suppression impossible : ${esc((r && r.error) || 'erreur inconnue')}` };
                loadVehicles(true);
            });
    } else if (rest) {
        const d = rest.dataset;
        confirmBox(`Restaurer ${d.vehnom} ?`, 'Les fichiers du véhicule seront remis dans la ressource. Effectif au prochain redémarrage du serveur.',
            async () => {
                const r = await post('staffdash_vehicleRestore', { id: d.vehrestore });
                VEH.msg = r && r.ok
                    ? { ok: true, text: `<b>${esc(r.models.join(', '))}</b> restauré. Il reviendra au prochain redémarrage du serveur.` }
                    : { ok: false, text: `Restauration impossible : ${esc((r && r.error) || 'erreur inconnue')}` };
                loadVehicles(true);
            });
    }
});

/* ---------- Prochains messages (file d'attente) ---------- */
const QUEUE = { data: null };
const hm = (ts) => (ts ? new Date(ts * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '—');
function queueRow(x) {
    return `<div class="dm-row q-row${x.manual ? ' manual' : ''}">
        <span><b>${esc(x.name)}</b><small>${esc(x.pseudo || '')}${x.discord ? ' · ' + esc(x.discord) : ''}</small></span>
        <span>${esc(KIND_LABEL[x.kind] || x.kind)}</span>
        <span>${x.eta ? hm(x.eta) : '—'}<small>${x.pos}e dans la file</small></span>
        <span>${esc(x.status)}<small>ajouté ${hm(x.queuedAt)}</small></span>
    </div>`;
}
function queueBox(q) {
    if (!q) return '';
    const head = `<div class="box-head"><span>Prochains messages · ${q.total} en attente</span>${q.total > 6 ? '<button class="ghost" data-queueall="1">Tout voir</button>' : ''}</div>`;
    const info = q.blockedUntil ? `Envois suspendus par Discord jusqu'à ${hm(q.blockedUntil)}`
        : q.today >= q.maxDay ? `Limite du jour atteinte (${q.maxDay}) : reprise demain à ${q.hours[0]} h`
        : !q.inWindow ? `Hors des horaires d'envoi (${fmtH(q.hours[0])} – ${fmtH(q.hours[1])}) : seuls les messages prioritaires partent maintenant`
        : `Envoi en cours : ${q.today} / ${q.maxDay} aujourd'hui, un message toutes les quelques secondes`;
    const rows = (q.list || []).slice(0, 6).map(queueRow).join('') || '<div class="empty">Aucun message en attente.</div>';
    return `<div class="box">${head}<div class="hint" style="margin-bottom:.8vh">${info}</div>
        <div class="dm-cols q-cols"><span>Joueur</span><span>Message</span><span>Prévu vers</span><span>Statut</span></div>
        <div class="an-table">${rows}</div></div>`;
}
function openQueueAll() {
    const q = QUEUE.data;
    if (!q) return;
    $('dmTitle').textContent = `Prochains messages · ${q.total} en attente`;
    $('dmInfo').textContent = q.total > (q.list || []).length ? `${(q.list || []).length} premiers affichés` : 'Heure d\u2019envoi estimée selon la file, les horaires et la limite du jour';
    $('dmTabs').style.display = 'none';
    $('dmSearch').style.display = 'none';
    document.querySelector('#dmModal .dm-cols').innerHTML = '<span>Joueur</span><span>Message</span><span>Prévu vers</span><span>Statut</span>';
    $('dmList').innerHTML = (q.list || []).map(queueRow).join('') || '<div class="empty">Aucun message en attente.</div>';
    $('dmModal').classList.remove('hidden');
}

/* ---------- Détail des messages privés ---------- */
const DM = { rows: [], tab: 'all', search: '' };
async function openDm(filter, title) {
    DM.rows = []; DM.tab = 'all'; DM.search = ''; $('dmSearch').value = '';
    $('dmTabs').style.display = ''; $('dmSearch').style.display = '';
    document.querySelector('#dmModal .dm-cols').innerHTML = '<span>Joueur</span><span>Message</span><span>Date</span><span>Résultat</span>';
    $('dmTitle').textContent = title;
    $('dmInfo').textContent = 'Chargement…';
    $('dmList').innerHTML = '';
    $('dmModal').classList.remove('hidden');
    const r = await post('staffdash_dmLog', filter);
    if (!r || r.error) { $('dmInfo').textContent = 'Impossible de charger le détail.'; return; }
    DM.rows = r.rows || [];
    renderDm();
}
function renderDm() {
    document.querySelectorAll('#dmTabs button').forEach((b) => b.classList.toggle('active', b.dataset.dm === DM.tab));
    const ok = DM.rows.filter((x) => x.ok).length, ko = DM.rows.length - ok;
    const back = DM.rows.filter((x) => x.back).length;
    $('dmInfo').textContent = DM.rows.length
        ? `${ok} envoyé(s) · ${ko} impossible(s) · ${back} joueur(s) revenu(s) en jeu après le message${DM.rows.length >= 400 ? ' · 400 derniers affichés' : ''}`
        : 'Aucun message enregistré pour cette période (le détail est enregistré depuis cette mise à jour).';
    const q = DM.search.toLowerCase();
    const list = DM.rows.filter((x) => (DM.tab === 'all' || (DM.tab === 'ok' ? x.ok : !x.ok))
        && (!q || String(x.name).toLowerCase().includes(q) || String(x.pseudo || '').toLowerCase().includes(q) || String(x.discord || '').includes(q)));
    $('dmList').innerHTML = list.map((x) => `
        <div class="dm-row ${x.ok ? 'ok' : 'ko'}">
            <span><b>${esc(x.name)}</b><small>${esc(x.pseudo || '')}${x.discord ? ' · ' + esc(x.discord) : ''}</small></span>
            <span>${esc(KIND_LABEL[x.kind] || x.kind)}</span>
            <span>${new Date(x.at * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })}</span>
            <span>${x.ok ? `<b class="g">✓ Envoyé</b>${x.back ? '<small class="g">revenu en jeu depuis</small>' : ''}` : `<b class="r">✕ Impossible</b><small>${esc(x.reason || 'raison inconnue')}</small>`}</span>
        </div>`).join('') || '<div class="empty">Aucun message.</div>';
}

/* ---------- Appel des absents d'un métier ---------- */
const CALL = { job: null, second: false };
async function openCall(job, second) {
    CALL.job = job; CALL.second = second;
    $('callModal').classList.remove('hidden');
    $('callTitle').textContent = 'Appeler les absents';
    $('callInfo').textContent = 'Chargement…';
    $('callText').value = '';
    $('callSend').disabled = true;
    const p = await post('staffdash_jobCallPreview', { job, second });
    if (!p || p.error) { $('callInfo').textContent = 'Impossible de préparer l\u2019appel (module des messages Discord indisponible).'; return; }
    $('callTitle').textContent = `📩 Appeler les absents · ${p.label}`;
    $('callText').value = p.text || '';
    if (!p.enabled) { $('callInfo').textContent = 'Messages Discord désactivés (bot non configuré).'; return; }
    if (p.cooldown > 0) { $('callInfo').textContent = `Un appel a déjà été envoyé à ce métier : réessaie dans ${Math.ceil(p.cooldown / 60)} min.`; return; }
    $('callInfo').textContent = p.targets
        ? `${p.targets} membre(s) absent(s) recevront ce message en privé sur Discord (actifs ces 30 derniers jours, hors /mp off).`
        : 'Aucun membre absent joignable sur Discord pour ce métier.';
    $('callSend').disabled = !p.targets;
}
async function sendCall() {
    $('callSend').disabled = true;
    const r = await post('staffdash_jobCallSend', { job: CALL.job, second: CALL.second, text: $('callText').value });
    if (!r || r.error) {
        $('callInfo').textContent = r && r.error === 'cooldown' ? 'Un appel vient déjà d\u2019être envoyé à ce métier.' : 'L\u2019envoi a échoué.';
        return;
    }
    $('callInfo').textContent = `✓ Appel envoyé : ${r.sent} message(s) en cours d'envoi.`;
    setTimeout(() => $('callModal').classList.add('hidden'), 1800);
}

/* ---------- rendu global ---------- */
function renderAll() {
    const full = S.data.mode !== 'referent';
    // mode référent : seulement l'onglet Référents
    const hasMine = ((S.data.referents && S.data.referents.myJobs) || []).length > 0;
    document.querySelectorAll('#sideList button').forEach((b) => {
        const p = b.dataset.page;
        const show = full ? (p !== 'myrefs' || hasMine) : p === 'myrefs';
        b.classList.toggle('hidden', !show);
    });
    $('period').classList.toggle('hidden', !full);
    renderReferents();
    if (!full) return;
    renderRankFilter();
    renderOverview();
    renderTeam();
    renderRanking();
    renderInactive();
    document.querySelectorAll('#period button').forEach((b) => b.classList.toggle('active', Number(b.dataset.d) === S.data.days));
}

function open(data) {
    S.data = data;
    S.rank = 'all'; S.search = ''; $('search').value = '';
    S.refJob = null;
    renderAll();
    if (data.mode === 'referent') {
        goto('myrefs');
        renderReferents();
    } else goto('overview');
    $('sd').classList.remove('hidden');
}
function hide() { $('sd').classList.add('hidden'); }
function closeUI() { hide(); post('staffdash_close'); }

document.addEventListener('click', async (e) => {
    const el = (s) => e.target.closest(s);
    let b;
    if ((b = el('[data-close]'))) return closeUI();
    if ((b = el('#sideList button'))) {
        const p = b.dataset.page;
        if (p === 'referents' || p === 'myrefs') { S.refJob = null; goto(p); return renderReferents(); }
        if (p === 'players' || p === 'online') {
            if (S.page !== p) { P.page = 0; P.search = ''; $('plSearch').value = ''; P.data = null; renderPlayers(); }
            goto(p); $('plDetailView').classList.add('hidden'); $('plListView').classList.remove('hidden'); return loadPlayers();
        }
        if (p === 'analysis') { goto(p); return loadAnalysisTab(); }
        return goto(p);
    }
    if ((b = el('#backBtn'))) return goto('team');
    if ((b = el('#rankFilter button'))) { S.rank = b.dataset.r; renderRankFilter(); return renderTeam(); }
    if ((b = el('#teamCols button'))) {
        const k = b.dataset.sort;
        if (S.teamSort === k) S.teamAsc = !S.teamAsc; else { S.teamSort = k; S.teamAsc = k === 'name' || k === 'resp'; }
        return renderTeam();
    }
    if ((b = el('#rankDir'))) { S.rankDir = S.rankDir === 'asc' ? 'desc' : 'asc'; return renderRanking(); }
    if ((b = el('#inactiveSort button'))) { S.inactiveSort = b.dataset.s; return renderInactive(); }
    if ((b = el('#rankBy button'))) {
        S.rankBy = b.dataset.k;
        document.querySelectorAll('#rankBy button').forEach((x) => x.classList.toggle('active', x === b));
        return renderRanking();
    }
    if ((b = el('#period button'))) {
        const data = await post('staffdash_period', { days: Number(b.dataset.d) });
        if (data && data.members) {
            S.data = data;
            renderAll();
            if (S.page === 'member' && S.member) openMember(S.member.identifier);
        }
        return;
    }
    if ((b = el('[data-queueall]'))) { openQueueAll(); return; }
    if ((b = el('[data-dmday]'))) { const d = b.dataset.dmday; openDm({ day: d }, `Messages du ${d.split('-').reverse().slice(0, 2).join('/')}`); return; }
    if ((b = el('[data-dmkind]'))) { openDm({ kind: b.dataset.dmkind, days: 30 }, `${KIND_LABEL[b.dataset.dmkind] || b.dataset.dmkind} · 30 derniers jours`); return; }
    if ((b = el('[data-dmtoday]'))) { const t = new Date(); const d = `${t.getFullYear()}-${String(t.getMonth() + 1).padStart(2, '0')}-${String(t.getDate()).padStart(2, '0')}`; openDm({ day: d }, "Messages d'aujourd'hui"); return; }
    if ((b = el('[data-dmall]'))) { openDm({ days: 30 }, 'Tous les messages · 30 derniers jours'); return; }
    if ((b = el('#dmTabs button'))) { DM.tab = b.dataset.dm; renderDm(); return; }
    if ((b = el('#dmClose'))) { $('dmModal').classList.add('hidden'); return; }
    if ((b = el('[data-call]'))) { openCall(b.dataset.call, b.dataset.second === '1'); return; }
    if ((b = el('#callCancel'))) { $('callModal').classList.add('hidden'); return; }
    if ((b = el('#callSend'))) { if (!b.disabled) sendCall(); return; }
    if ((b = el('#anTabs button'))) { AN.tab = b.dataset.an; AN.search = ''; $('jobSearch').value = ''; return loadAnalysisTab(); }
    if ((b = el('[data-jsort]'))) {
        const k = b.dataset.jsort;
        if (AN.sort === k) AN.asc = !AN.asc; else { AN.sort = k; AN.asc = k === 'label'; }
        return renderJobs();
    }
    if ((b = el('.jb-row'))) { const k = b.dataset.job; AN.open[k] = !AN.open[k]; b.parentElement.classList.toggle('open', AN.open[k]); return; }
    if ((b = el('#plTabs button'))) {
        const target = b.dataset.tab;
        if ((target === 'online') !== (S.page === 'online')) {
            P.page = 0; P.search = ''; $('plSearch').value = ''; P.data = null; renderPlayers();
            goto(target); $('plDetailView').classList.add('hidden'); $('plListView').classList.remove('hidden');
            loadPlayers();
        }
        return;
    }
    if ((b = el('#plCols button'))) {
        const k = b.dataset.sort;
        if (P.sort === k) P.asc = !P.asc; else { P.sort = k; P.asc = k === 'name' || k === 'job' || k === 'job2'; }
        P.page = 0;
        return loadPlayers();
    }
    if ((b = el('#plPrev'))) { if (P.page > 0) { P.page--; loadPlayers(); } return; }
    if ((b = el('#plNext'))) { P.page++; return loadPlayers(); }
    if ((b = el('[data-player]'))) return openPlayer(b.dataset.player);
    if ((b = el('[data-copy]'))) {
        const ok = copyText(b.dataset.copy);
        $('banHint').textContent = ok ? `✓ Licence copiée : ${b.dataset.copy}` : `Copie impossible, licence : ${b.dataset.copy}`;
        return;
    }
    if ((b = el('[data-txban]'))) {
        const lic = b.dataset.txban;
        // joueur connecté : menu txAdmin en jeu, directement sur ce joueur
        if (b.dataset.sid) { post('staffdash_txmenu', { id: Number(b.dataset.sid) }); return; }
        const copied = copyText(lic);
        const url = S.data && S.data.txAdminUrl;
        if (url) {
            openUrl(`${url}/players`);
            $('banHint').textContent = `✓ txAdmin s'ouvre dans ton navigateur${copied ? ', licence copiée' : ''} : colle-la (Ctrl+V) dans la recherche des joueurs. Si rien ne s'ouvre : ${url}/players`;
        } else {
            $('banHint').textContent = `${copied ? '✓ Licence copiée' : 'Licence'} : ${lic}. Ajoute « set prlf_txadmin_url "http://IP:40120" » dans ton server.cfg pour ouvrir txAdmin automatiquement.`;
        }
        return;
    }
    if ((b = el('#plBack'))) { $('plDetailView').classList.add('hidden'); $('plListView').classList.remove('hidden'); return; }
    if ((b = el('[data-refjob]'))) { S.refJob = b.dataset.refjob; return renderReferents(); }
    if ((b = el('#refBack'))) { S.refJob = null; return renderReferents(); }
    if ((b = el('#absAdd'))) {
        const m = S.member;
        if (!m) return;
        b.disabled = true;
        const res = await post('staffdash_absenceAdd', { identifier: m.identifier, start: $('absStart').value.trim(), finish: $('absEnd').value.trim(), reason: $('absReason').value.trim() });
        b.disabled = false;
        if (res && res.ok) reloadKeepMember();
        return;
    }
    if ((b = el('[data-absdel]'))) {
        const res = await post('staffdash_absenceRemove', { id: Number(b.dataset.absdel) });
        if (res && res.ok) reloadKeepMember();
        return;
    }
    if ((b = el('[data-refpick]'))) {
        const id = b.dataset.refpick, jobKey = b.dataset.job;
        document.querySelectorAll('.ref-pick-list').forEach((l) => l.classList.add('hidden'));
        const m = memberById(id), job = jobByKey(jobKey);
        return confirmBox('Nommer un référent', `${m ? m.name : 'Ce membre'} deviendra référent de ${job ? job.label : 'ce métier'}. Confirmer ?`,
            () => refAction('staffdash_refAssign', { job: jobKey, identifier: id }));
    }
    if ((b = el('[data-refremove]'))) {
        const id = b.dataset.refremove, jobKey = b.dataset.job, m = memberById(id), job = jobByKey(jobKey);
        return confirmBox('Retirer un référent', `${m ? m.name : 'Ce membre'} ne sera plus référent de ${job ? job.label : 'ce métier'}. Confirmer ?`,
            () => refAction('staffdash_refRemove', { job: jobKey, identifier: id }));
    }
    if ((b = el('[data-rmsend]'))) {
        const jobKey = b.dataset.rmsend;
        const text = document.getElementById(`rmText-${jobKey}`).value.trim();
        if (text.length < 5) return;
        b.disabled = true;
        return refAction('staffdash_refPost', { job: jobKey, type: document.getElementById(`rmType-${jobKey}`).value, text }).then(() => { b.disabled = false; });
    }
    if ((b = el('[data-rmstatus]'))) return refAction('staffdash_refStatus', { id: Number(b.dataset.rmstatus), status: b.dataset.to });
    if ((b = el('[data-dcsave]'))) {
        const k = b.dataset.dcsave, v = (id) => document.getElementById(`${id}-${k}`).value.trim();
        b.disabled = true;
        return refAction('staffdash_refDiscordSave', { job: k, url: v('dcUrl'), role: v('dcRole') }).then(() => { b.disabled = false; });
    }
    if ((b = el('[data-dcremove]'))) {
        const k = b.dataset.dcremove;
        return confirmBox('Retirer le Discord du métier', 'Les appels ne seront plus envoyés sur le Discord de ce métier. Confirmer ?',
            () => refAction('staffdash_refDiscordSave', { job: k, remove: true }));
    }
    if ((b = el('[data-dctest]'))) { b.disabled = true; return post('staffdash_refDiscordTest', { job: b.dataset.dctest }).then(() => { b.disabled = false; }); }
    if ((b = el('[data-setrank]'))) return b.disabled ? null : askSetRank(b.dataset.setrank);
    if ((b = el('[data-member]'))) return openMember(b.dataset.member);
});
$('search').addEventListener('input', (e) => { S.search = e.target.value.trim(); renderTeam(); });
$('jobSearch').addEventListener('input', (e) => { AN.search = e.target.value.trim(); renderJobs(); });
$('dmSearch').addEventListener('input', (e) => { DM.search = e.target.value.trim(); renderDm(); });
$('plSearch').addEventListener('input', (e) => {
    clearTimeout(P.timer);
    P.timer = setTimeout(() => { P.search = e.target.value.trim(); P.page = 0; loadPlayers(); }, 350);
});
// liste des membres à nommer (photo, rang) : s'ouvre au clic dans le champ, se filtre en tapant
document.addEventListener('focusin', (e) => {
    if (e.target.classList && e.target.classList.contains('ref-pick-search')) {
        const k = e.target.dataset.job;
        document.getElementById(`refPickList-${k}`).classList.remove('hidden');
        renderPicker(e.target.value, k);
    }
});
document.addEventListener('input', (e) => {
    if (e.target.classList && e.target.classList.contains('ref-pick-search')) renderPicker(e.target.value, e.target.dataset.job);
    if (e.target.id === 'refSearch') { S.refSearch = e.target.value.trim(); renderReferents(); }
});
document.addEventListener('mousedown', (e) => {
    if (!e.target.closest('.ref-picker')) document.querySelectorAll('.ref-pick-list').forEach((l) => l.classList.add('hidden'));
});
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !$('modal').classList.contains('hidden')) { $('mCancel').click(); return; }
    if (e.key === 'Escape' && !$('callModal').classList.contains('hidden')) { $('callModal').classList.add('hidden'); return; }
    if (e.key === 'Escape' && !$('dmModal').classList.contains('hidden')) { $('dmModal').classList.add('hidden'); return; }
    if (e.key === 'Escape' && !$('sd').classList.contains('hidden')) {
        if (S.page === 'member') return goto('team');
        if ((S.page === 'players' || S.page === 'online') && !$('plDetailView').classList.contains('hidden')) { $('plBack').click(); return; }
        if ((S.page === 'referents' || S.page === 'myrefs') && S.refJob) { S.refJob = null; return renderReferents(); }
        closeUI();
    }
});
window.addEventListener('message', (ev) => {
    const d = ev.data || {};
    if (d.action === 'staffdashOpen') open(d.data);
    else if (d.action === 'staffdashClose') hide();
});


/* ---------- valeur d'une barre de graphique au clic ---------- */
(function () {
    const tip = document.createElement('div');
    tip.className = 'chart-tip hidden';
    document.body.appendChild(tip);
    let current = null;
    function show(el) {
        current = el;
        tip.textContent = el.dataset.tip;
        tip.classList.remove('hidden');
        const r = el.getBoundingClientRect();
        const w = tip.offsetWidth;
        tip.style.left = `${Math.max(8, Math.min(window.innerWidth - w - 8, r.left + r.width / 2 - w / 2))}px`;
        tip.style.top = `${Math.max(8, r.top - tip.offsetHeight - 8)}px`;
        document.querySelectorAll('[data-tip].tip-on').forEach((x) => x.classList.remove('tip-on'));
        el.classList.add('tip-on');
    }
    function hide() { current = null; tip.classList.add('hidden'); document.querySelectorAll('[data-tip].tip-on').forEach((x) => x.classList.remove('tip-on')); }
    // au survol : la valeur s'affiche dès qu'on passe la souris sur une barre
    document.addEventListener('mouseover', (e) => {
        const el = e.target.closest('[data-tip]');
        if (el && el !== current) show(el);
        else if (!el && current) hide();
    });
    document.addEventListener('mouseleave', hide);
    window.addEventListener('message', hide);
    document.addEventListener('scroll', hide, true); // la bulle ne reste pas en l'air quand on fait défiler
})();


/* =====================================================================
   Mise à jour automatique de l'onglet affiché (toutes les 20 s, TAZE ouvert)
   - pas pendant une saisie (champ actif ou texte en cours), une confirmation
     ou la liste de choix d'un référent ouverte
   - la position de défilement est conservée
   ===================================================================== */
const AUTO_MS = 20000;
let autoTimer = null, autoBusy = false;

function userIsEditing() {
    const a = document.activeElement;
    if (a && (a.tagName === 'TEXTAREA' || (a.tagName === 'INPUT' && a.type !== 'button'))) return true;
    if (!$('modal').classList.contains('hidden')) return true;
    if (!$('callModal').classList.contains('hidden')) return true;
    if (!$('dmModal').classList.contains('hidden')) return true;
    if ([...document.querySelectorAll('textarea')].some((t) => t.value.trim() !== '')) return true;
    if ([...document.querySelectorAll('#absStart, #absEnd, #absReason')].some((t) => t.value.trim() !== '')) return true;
    if ([...document.querySelectorAll('.ref-pick-list')].some((l) => !l.classList.contains('hidden'))) return true;
    return false;
}

function keepScroll(fn) {
    const saved = [...document.querySelectorAll('.scroll, .list, .an-wrap, .ref-detail-box, .pl-detail-box, #page-member')]
        .map((el) => [el, el.scrollTop]);
    return Promise.resolve(fn()).then(() => saved.forEach(([el, top]) => { if (document.body.contains(el)) el.scrollTop = top; }));
}

function setLive(ok) {
    $('liveInfo').classList.toggle('busy', !ok);
    if (ok) $('liveTime').textContent = 'À jour · ' + new Date().toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
}

async function autoRefresh() {
    if (autoBusy || $('sd').classList.contains('hidden') || userIsEditing()) return;
    autoBusy = true;
    setLive(false);
    try {
        await keepScroll(async () => {
            const page = S.page;
            if (page === 'players' || page === 'online') {
                if ($('plDetailView').classList.contains('hidden')) await loadPlayers(); // liste seulement (la fiche ne clignote pas)
            } else if (page === 'analysis') {
                await loadAnalysisTab(true);
            } else {
                const data = await post('staffdash_period', { days: S.data.days });
                if (!data || !data.members) return;
                S.data = data;
                if (page === 'member') {
                    // fiche membre : seulement l'en-tête et les compteurs, sans recharger l'historique
                    const m = data.members.find((x) => x.identifier === (S.member && S.member.identifier));
                    if (m) { S.member = m; renderObjective(m); }
                    renderReferents();
                } else {
                    renderAll();
                    if (page === 'referents' || page === 'myrefs') renderReferents();
                }
            }
        });
        setLive(true);
    } catch (e) { /* on réessaiera au prochain passage */ }
    autoBusy = false;
}

function startAuto() { stopAuto(); setLive(true); autoTimer = setInterval(autoRefresh, AUTO_MS); }
function stopAuto() { if (autoTimer) clearInterval(autoTimer); autoTimer = null; }

window.addEventListener('message', (ev) => {
    const d = ev.data || {};
    if (d.action === 'staffdashOpen') startAuto();
    else if (d.action === 'staffdashClose') stopAuto();
    else if (d.action === 'staffdashChanged') onLiveChange(d.topics || []);
});

/* =====================================================================
   Mise à jour EN DIRECT : le serveur prévient dès qu'une information change
   (message privé, joueur connecté / déconnecté, report, sanction, référent,
   changement de métier…). Seul l'onglet concerné est rechargé ; si tu es en
   train d'écrire, la mise à jour attend que tu aies fini.
   ===================================================================== */
const LIVE_TOPICS = {
    players: ['players', 'jobs', 'all'],
    online: ['players', 'jobs', 'all'],
    analysis: ['dm', 'players', 'jobs', 'afk', 'all'],
};
const LIVE_DEFAULT = ['staff', 'players', 'jobs', 'refs', 'all'];
let liveTimer = null, livePending = false;

function onLiveChange(topics) {
    if ($('sd').classList.contains('hidden')) return;
    const wanted = LIVE_TOPICS[S.page] || LIVE_DEFAULT;
    if (!topics.some((t) => wanted.includes(t))) return;
    livePending = true;
    scheduleLive(400);
}

function scheduleLive(ms) {
    if (liveTimer) return;
    liveTimer = setTimeout(async () => {
        liveTimer = null;
        if (!livePending || $('sd').classList.contains('hidden')) return;
        if (autoBusy || userIsEditing()) return scheduleLive(2500); // on réessaie un peu plus tard
        livePending = false;
        await autoRefresh();
    }, ms);
}
document.addEventListener('click', (e) => { if (e.target.closest('[data-close]')) stopAuto(); });

