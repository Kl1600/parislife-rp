'use strict';

Pages.archives = {
    mount(el) {
        this.el = el;
        this.offset = 0;
        el.innerHTML = `
            <div class="page-head"><h2>Archives <small>Historique des interventions & CRSS</small></h2>
                <div class="actions"><input class="inp" id="ar-s" placeholder="N°, motif, adresse, agent..." style="width:calc(280 * var(--px));height:calc(30 * var(--px))">
                <button class="btn" data-go="home"><i class="fa-solid fa-house"></i>Accueil</button></div></div>
            <div class="card scroll" style="flex:1"><table class="table"><thead><tr><th>N°</th><th>Date</th><th>Motif</th><th>Adresse</th><th>Engins</th><th>CAT</th><th>Clôturée par</th></tr></thead><tbody id="ar-b"></tbody></table>
            <div style="padding:calc(10 * var(--px));text-align:center"><button class="btn sm" id="ar-more">Charger plus</button></div></div>`;
        $('[data-go]', el).onclick = () => go('home');
        let t = null;
        $('#ar-s', el).oninput = () => { clearTimeout(t); t = setTimeout(() => this.load(true), 300); };
        $('#ar-more', el).onclick = () => this.load(false);
        this.load(true);
    },
    async load(reset) {
        if (reset) { this.offset = 0; this.rows = []; }
        const r = await api('archives', { search: $('#ar-s', this.el).value, offset: this.offset });
        const rows = A(r?.rows);
        this.offset += rows.length;
        this.rows = this.rows.concat(rows);
        $('#ar-more', this.el).classList.toggle('hidden', rows.length < 40);
        $('#ar-b', this.el).innerHTML = this.rows.map(x => `<tr class="click" data-ar="${x.id}">
            <td><b>${esc(x.numero)}</b></td><td>${fmtDT(x.created_at)}</td><td>${esc(x.motif)}</td><td>${esc(x.adresse || '—')}</td>
            <td>${A(x.vehicles).map(id => S.live.vehicles.find(v => v.id === id)?.label).filter(Boolean).map(esc).join(', ') || '—'}</td><td>${conduiteBadge(x.conduite)}</td><td>${esc(x.closed_by || '—')}</td></tr>`).join('')
            || `<tr><td colspan="7">${emptyState('fa-box-open', 'Aucune archive')}</td></tr>`;
        $$('[data-ar]', this.el).forEach(tr => tr.onclick = () => openArchive(Number(tr.dataset.ar), () => this.load(true)));
    },
};

async function openArchive(id, onDelete) {
    const r = await api('archive', { id });
    if (!r?.ok) return toast('Archive introuvable.', 'error');
    const i = r.inter;
    const tl = A(i.timeline), bilans = A(r.bilans);
    const m = modal({
        title: `<i class="fa-solid fa-box-archive"></i> ${esc(i.numero)} — ${esc(i.motif)}`, size: 'xl',
        body: `<div style="display:grid;grid-template-columns:1fr calc(380 * var(--px));gap:calc(16 * var(--px))">
            <div>
                <div class="grid3" style="margin-bottom:calc(12 * var(--px))">
                    <div class="field"><label>Adresse</label><div class="info-box">${esc(i.adresse || '—')}</div></div>
                    <div class="field"><label>Créée</label><div class="info-box">${fmtDT(i.createdAt)} — ${esc(i.createdBy || '')}</div></div>
                    <div class="field"><label>Clôturée</label><div class="info-box">${fmtDT(i.closedAt)} — ${esc(i.closedBy || '')}</div></div>
                </div>
                <div class="grid2" style="margin-bottom:calc(12 * var(--px))">
                    <div class="field"><label>Engins</label><div class="info-box">${A(i.vehicles).map(v => S.live.vehicles.find(x => x.id === v)?.label).filter(Boolean).map(esc).join(', ') || '—'}</div></div>
                    <div class="field"><label>Personnels</label><div class="info-box">${esc(A(i.agents).join(', ') || '—')}</div></div>
                </div>
                <div class="field"><label>Compte rendu de sortie de secours (CRSS)</label><div class="info-box" style="font-family:ui-monospace,monospace;font-size:calc(11.5 * var(--px));min-height:calc(260 * var(--px))">${esc(i.crss || 'Aucun CRSS.')}</div></div>
            </div>
            <div>
                <div class="sec-title">Bilans associés <span class="count">${bilans.length}</span></div>
                ${bilans.map(b => `<div class="doc-item" data-bl="${b.id}" style="border-left-color:var(--main)"><i class="ic fa-solid fa-file-waveform" style="background:var(--soft);color:var(--main)"></i><div><b>${esc(b.victime)}</b><small>${esc(b.author)} — ${fmtDT(b.created_at)}</small></div></div>`).join('') || '<div class="muted" style="font-size:calc(11 * var(--px));margin-bottom:calc(12 * var(--px))">Aucun bilan transmis.</div>'}
                <div class="sec-title" style="margin-top:calc(12 * var(--px))">Main courante</div>
                <div class="timeline scroll" style="max-height:calc(330 * var(--px));padding:calc(4 * var(--px)) 0 0 calc(6 * var(--px))">${tl.map(t => `<div class="tl-item"><time>${fmtTime(t.t)}</time><span>${esc(t.txt)}</span></div>`).join('')}</div>
            </div></div>`,
        foot: `${S.me.isBoss ? '<button class="btn" data-del style="color:var(--bad)"><i class="fa-solid fa-trash"></i>Supprimer</button>' : ''}<span style="flex:1"></span><button class="btn primary" data-x2>Fermer</button>`,
    });
    $('[data-x2]', m.el).onclick = () => m.close();
    $$('[data-bl]', m.el).forEach(b => b.onclick = () => openBilanView(Number(b.dataset.bl)));
    const del = $('[data-del]', m.el);
    if (del) del.onclick = async () => { if (await confirmBox(`Supprimer définitivement l'archive ${esc(i.numero)} ?`, 'Supprimer')) { if (result(await api('deleteArchive', { id }), 'Archive supprimée')) { m.close(); onDelete && onDelete(); } } };
}

function hbars(entries, color) {
    if (!entries.length) return emptyState('fa-chart-simple', 'Pas encore de données');
    const max = Math.max(...entries.map(e => e[1]), 1);
    return `<div class="hbars">${entries.map(([k, v, c]) => `<div class="hbar"><span class="lb" title="${esc(k)}">${esc(k)}</span><span class="tr"><i style="width:${(v / max) * 100}%;${(c || color) ? `background:${c || color}` : ''}"></i></span><span class="v">${v}</span></div>`).join('')}</div>`;
}
const fmtDur = sec => { if (!sec && sec !== 0) return '—'; const m = Math.floor(sec / 60), s_ = Math.round(sec % 60); return m >= 60 ? `${Math.floor(m / 60)} h ${pad(m % 60)}` : `${m} min ${pad(s_)}`; };

Pages.stats = {
    mount(el) {
        this.el = el;
        this.period = this.period || '7j';
        el.innerHTML = `
            <div class="page-head"><h2>Statistiques <small>Activité du service</small></h2>
                <div class="actions"><button class="btn sm" id="st-ref"><i class="fa-solid fa-rotate-right"></i>Actualiser</button></div></div>
            <div class="seg" id="st-p"><button data-p="24h">24 heures</button><button data-p="7j">7 jours</button><button data-p="30j">30 jours</button></div>
            <div id="st-root" class="scroll" style="flex:1"></div>`;
        $$('[data-p]', el).forEach(b => b.onclick = () => { this.period = b.dataset.p; this.load(); });
        $('#st-ref', el).onclick = () => this.load();
        this.load();
    },
    async load() {
        $$('[data-p]', this.el).forEach(b => b.classList.toggle('on', b.dataset.p === this.period));
        const q = this.period === '24h' ? { hours: 24 } : { days: this.period === '7j' ? 7 : 30 };
        const r = await api('stats', q);
        const rows = A(r?.rows).map(x => ({ ...x, agents: A(x.agents), vehicles: A(x.vehicles) }));
        const count = arr => { const o = {}; arr.forEach(k => { if (k) o[k] = (o[k] || 0) + 1; }); return Object.entries(o).sort((a, b) => b[1] - a[1]); };
        const avg = arr => arr.length ? arr.reduce((s_, v) => s_ + v, 0) / arr.length : null;
        const closed = rows.filter(x => x.closed_at && x.created_at);
        const dEng = avg(rows.filter(x => x.t_depart).map(x => x.t_depart - x.created_at));
        const dLieux = avg(rows.filter(x => x.t_lieux).map(x => x.t_lieux - x.created_at));
        const dDur = avg(closed.map(x => x.closed_at - x.created_at));
        const motifs = count(rows.map(x => x.motif)).slice(0, 8);
        const fires = rows.filter(x => x.categorie);
        const fireCats_ = fireCats().map(c => [c.label, fires.filter(x => x.categorie === c.id).length, c.color]).filter(x => x[1] > 0);
        const bilansBy = {}; A(r?.bilansBy).forEach(b => bilansBy[b.author] = Number(b.n));
        const agents = count(rows.flatMap(x => x.agents)).slice(0, 12);

        let cols;
        if (this.period === '24h') {
            const start = Math.floor(now() / 3600) * 3600 - 23 * 3600;
            cols = Array.from({ length: 24 }, (_, k) => ({ t: start + k * 3600, v: 0, l: `${pad(new Date((start + k * 3600) * 1000).getHours())}h` }));
            rows.forEach(x => { const k = Math.floor((x.created_at - start) / 3600); if (k >= 0 && k < 24) cols[k].v++; });
        } else {
            const n = this.period === '7j' ? 7 : 30;
            const d0 = new Date(); d0.setHours(0, 0, 0, 0);
            const start = d0.getTime() / 1000 - (n - 1) * 86400;
            cols = Array.from({ length: n }, (_, k) => { const d = new Date((start + k * 86400) * 1000); return { t: start + k * 86400, v: 0, l: `${pad(d.getDate())}/${pad(d.getMonth() + 1)}` }; });
            rows.forEach(x => { const k = Math.floor((x.created_at - start) / 86400); if (k >= 0 && k < n) cols[k].v++; });
        }
        const maxC = Math.max(...cols.map(c => c.v), 1);
        const step = Math.ceil(cols.length / 12);
        $('#st-root', this.el).innerHTML = `
            <div class="kpi-row k6">
                <div class="kpi2 st"><span class="ic" style="--k:#d42a2a"><i class="fa-solid fa-tower-broadcast"></i></span><div><b>${rows.length}</b><small>Interventions</small></div></div>
                <div class="kpi2 st"><span class="ic" style="--k:#2e9e5b"><i class="fa-solid fa-flag-checkered"></i></span><div><b>${closed.length}</b><small>Clôturées</small></div></div>
                <div class="kpi2 st"><span class="ic" style="--k:#e0a100"><i class="fa-solid fa-stopwatch"></i></span><div><b>${fmtDur(dEng)}</b><small>Délai moyen<br>d'engagement</small></div></div>
                <div class="kpi2 st"><span class="ic" style="--k:#ce1126"><i class="fa-solid fa-location-dot"></i></span><div><b>${fmtDur(dLieux)}</b><small>Délai moyen<br>d'arrivée sur les lieux</small></div></div>
                <div class="kpi2 st"><span class="ic" style="--k:#3d3a35"><i class="fa-solid fa-hourglass-half"></i></span><div><b>${fmtDur(dDur)}</b><small>Durée moyenne<br>d'intervention</small></div></div>
                <div class="kpi2 st"><span class="ic" style="--k:#5b8a3a"><i class="fa-solid fa-file-waveform"></i></span><div><b>${r?.bilans ?? 0}</b><small>Bilans transmis</small></div></div>
            </div>
            <div class="st-grid">
                <div class="card dcard"><div class="dhead"><b>Interventions par ${this.period === '24h' ? 'heure' : 'jour'}</b><span class="muted">${rows.length} au total</span></div>
                    <div class="cols">${cols.map((c, k) => `<div class="c"><i data-v="${c.v}" style="height:calc((100% - calc(16 * var(--px))) * ${(c.v / maxC).toFixed(3)})"></i><span>${k % step === 0 ? c.l : ''}</span></div>`).join('')}</div></div>
                <div class="card dcard"><div class="dhead"><b>Motifs les plus fréquents</b></div>${hbars(motifs)}</div>
                ${canFire() ? `<div class="card dcard"><div class="dhead"><b><i class="fa-solid fa-fire" style="color:#e06a00"></i> Incendies par catégorie</b><span class="muted">${fires.length} feu(x)</span></div>${hbars(fireCats_)}</div>` : ''}
                <div class="card dcard ${canFire() ? '' : 'span2'}"><div class="dhead"><b>Activité des agents</b><span class="muted">${agents.length} agent(s)</span></div>
                    <table class="table mini"><thead><tr><th style="width:calc(26 * var(--px))">#</th><th>Agent</th><th>Interventions</th><th style="width:calc(70 * var(--px))">Bilans</th></tr></thead>
                    <tbody>${agents.map(([n, v], k) => `<tr><td class="muted">${k + 1}</td><td><b>${esc(n)}</b></td><td><div class="hbar" style="grid-template-columns:1fr calc(26 * var(--px))"><span class="tr"><i style="width:${(v / (agents[0]?.[1] || 1)) * 100}%"></i></span><span class="v">${v}</span></div></td><td>${bilansBy[n] || 0}</td></tr>`).join('') || `<tr><td colspan="4">${emptyState('fa-users', 'Pas encore de données')}</td></tr>`}</tbody></table></div>
            </div>`;
    },
};

Pages.rh = {
    mount(el) {
        this.el = el;
        if (!S.me.isBoss) { el.innerHTML = emptyState('fa-lock', 'Accès réservé au patron.'); return; }
        this.tab = 'eff';
        el.innerHTML = `
            <div class="page-head"><h2>Ressources humaines <small>Effectifs, recrutement et annonces</small></h2></div>
            <div class="seg" id="rh-t"><button data-t="eff">Effectifs</button><button data-t="rec">Recrutement</button><button data-t="ann">Annonces</button></div>
            <div id="rh-root" style="flex:1;display:flex;flex-direction:column;min-height:0"></div>`;
        $$('[data-t]', el).forEach(b => b.onclick = () => { this.tab = b.dataset.t; this.render(); });
        this.load();
    },
    async load() {
        const r = await api('employees');
        if (!r?.ok) return toast(r?.msg || 'Erreur', 'error');
        this.list = A(r.list); this.grades = A(r.grades);
        this.render();
    },
    render() {
        $$('[data-t]', this.el).forEach(b => b.classList.toggle('on', b.dataset.t === this.tab));
        const root = $('#rh-root', this.el);
        if (this.tab === 'eff') {
            const online = (this.list || []).filter(p => p.online).length;
            root.innerHTML = `<div class="card" style="flex:1;display:flex;flex-direction:column;min-height:0"><div class="dhead" style="padding:calc(12 * var(--px)) calc(14 * var(--px)) 0"><b>${(this.list || []).length} agent(s)</b><span class="muted">${online} en ligne</span><input class="inp" id="rh-s" placeholder="Rechercher..." style="width:calc(220 * var(--px));height:calc(28 * var(--px));margin-left:calc(12 * var(--px))"></div>
                <div class="scroll" style="flex:1"><table class="table"><thead><tr><th>Agent</th><th>Grade</th><th>Statut</th><th>Affectation</th><th style="width:calc(270 * var(--px))"></th></tr></thead><tbody id="rh-b"></tbody></table></div></div>`;
            $('#rh-s', root).oninput = () => this.drawEff();
            this.drawEff();
        } else if (this.tab === 'rec') {
            root.innerHTML = `<div class="card card-pad" style="max-width:calc(620 * var(--px))"><div class="dhead"><b><i class="fa-solid fa-user-plus"></i> Recruter un joueur à proximité</b><button class="btn sm" id="rh-near"><i class="fa-solid fa-rotate-right"></i>Rechercher</button></div><div id="rh-nl"></div></div>`;
            $('#rh-near', root).onclick = () => this.near();
            this.near();
        } else {
            const L_ = S.live;
            root.innerHTML = `<div class="grid2" style="flex:1;min-height:0;align-items:start">
                <div class="card card-pad"><div class="dhead"><b><i class="fa-solid fa-bullhorn"></i> Nouvelle annonce</b></div>
                    <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Titre</label><input class="inp" id="an-t" maxlength="120"></div>
                    <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Contenu</label><textarea class="inp" id="an-c" rows="6"></textarea></div>
                    <label class="check" style="margin-bottom:calc(10 * var(--px))"><input type="checkbox" id="an-b" checked>Envoyer un bip à tout le service</label>
                    <button class="btn primary" id="an-go"><i class="fa-solid fa-paper-plane"></i>Publier sur le tableau de bord</button></div>
                <div class="card card-pad scroll" style="max-height:100%"><div class="dhead"><b>Annonces publiées</b></div>${A(L_.annonces).map(a => `<div class="ann"><div class="t"><b>${esc(a.title)}</b><button class="x-btn" data-dann="${a.id}"><i class="fa-solid fa-xmark"></i></button></div>${a.content ? `<p>${esc(a.content)}</p>` : ''}<small>${esc(a.author || '')} · ${fmtDT(a.created_at)}</small></div>`).join('') || '<div class="empty">Aucune annonce.</div>'}</div></div>`;
            $('#an-go', root).onclick = async () => { if (result(await api('addAnnonce', { title: $('#an-t', root).value, content: $('#an-c', root).value, bip: $('#an-b', root).checked }), 'Annonce publiée')) setTimeout(() => this.render(), 300); };
            $$('[data-dann]', root).forEach(b => b.onclick = async () => { if (await confirmBox('Supprimer cette annonce ?', 'Supprimer')) { result(await api('deleteAnnonce', { id: Number(b.dataset.dann) }), 'Annonce supprimée'); setTimeout(() => this.render(), 300); } });
        }
    },
    update() { if (this.tab === 'ann') this.render(); },
    drawEff() {
        const q = ($('#rh-s', this.el)?.value || '').toLowerCase();
        $('#rh-b', this.el).innerHTML = (this.list || []).filter(p => p.name.toLowerCase().includes(q)).map(p => {
            const self = p.identifier === S.me.identifier;
            const aff = assignmentOf(p.identifier);
            return `<tr><td><b>${esc(p.name)}</b>${self ? ' <span class="badge soft">vous</span>' : ''}${p.resetAt ? ` <span class="badge red" title="${esc(p.resetMsg || '')}">mot de passe oublié</span>` : ''}</td>
            <td>${self ? esc(p.gradeLabel) : `<select class="inp" data-g="${esc(p.identifier)}" style="height:calc(28 * var(--px));width:calc(210 * var(--px))">${this.grades.map(g => `<option value="${g.grade}" ${g.grade === p.grade ? 'selected' : ''}>${esc(g.label)}</option>`).join('')}</select>`}</td>
            <td>${p.online ? '<span class="tag ok"><i></i>EN SERVICE</span>' : '<span class="muted">Hors ligne</span>'}</td>
            <td class="muted">${esc(aff || '—')}</td>
            <td style="text-align:right;white-space:nowrap"><button class="btn sm" data-pwr="${esc(p.identifier)}">Réinit. mot de passe</button> <button class="btn sm" data-card="${esc(p.identifier)}" title="Émettre une nouvelle carte"><i class="fa-solid fa-id-card"></i></button> ${self ? '' : `<button class="btn sm danger-soft" data-fire="${esc(p.identifier)}">Renvoyer</button>`}</td></tr>`;
        }).join('') || `<tr><td colspan="5">${emptyState('fa-users', 'Aucun employé')}</td></tr>`;
        $$('[data-g]', this.el).forEach(s_ => s_.onchange = async () => {
            const p = this.list.find(x => x.identifier === s_.dataset.g);
            if (await confirmBox(`Passer <b>${esc(p.name)}</b> au grade <b>${esc(s_.selectedOptions[0].text)}</b> ?`)) { result(await api('setGrade', { identifier: p.identifier, grade: Number(s_.value) }), 'Grade modifié'); }
            this.load();
        });
        $$('[data-pwr]', this.el).forEach(b => b.onclick = async () => {
            const p = this.list.find(x => x.identifier === b.dataset.pwr);
            if (!(await confirmBox(`Réinitialiser le mot de passe de <b>${esc(p.name)}</b> ?`, 'Réinitialiser'))) return;
            const r = await api('accReset', { identifier: p.identifier });
            if (!result(r)) return;
            modal({ title: 'Code provisoire', size: 'sm', body: `<p>À transmettre à <b>${esc(p.name)}</b>. Il devra le changer à la connexion.</p><div class="lg-code">${esc(r.code)}</div>` });
            this.load();
        });
        $$('[data-card]', this.el).forEach(b => b.onclick = async () => {
            const p = this.list.find(x => x.identifier === b.dataset.card);
            if (await confirmBox(`Émettre une nouvelle carte pour <b>${esc(p.name)}</b> ?`, 'Émettre')) result(await api('accNewCard', { identifier: p.identifier }), 'Nouvelle carte émise');
        });
        $$('[data-fire]', this.el).forEach(b => b.onclick = async () => {
            const p = this.list.find(x => x.identifier === b.dataset.fire);
            if (await confirmBox(`Renvoyer <b>${esc(p.name)}</b> du service ?`, 'Renvoyer')) { if (result(await api('fire', { identifier: p.identifier }), `${p.name} renvoyé`)) this.load(); }
        });
    },
    async near() {
        const r = await api('nearby');
        const list = A(r?.list);
        const box = $('#rh-nl', this.el);
        if (!box) return;
        box.innerHTML = list.map(p => `<div class="person"><i class="fa-solid fa-user"></i><div class="nm"><b>${esc(p.name)}</b><small>ID ${p.id} — ${esc(p.job)}</small></div><button class="btn sm primary" data-rec="${p.id}">Recruter</button></div>`).join('') || emptyState('fa-person-circle-question', 'Aucun joueur à proximité (6 m).');
        $$('[data-rec]', box).forEach(b => b.onclick = async () => { if (result(await api('recruit', { id: Number(b.dataset.rec) }), 'Joueur recruté')) { this.load(); this.near(); } });
    },
};

Pages.bipper = {
    mount(el) {
        this.el = el;
        const mgr = canManage();
        el.innerHTML = `
            <div class="page-head"><h2>Bipeur <small>Messages reçus${mgr ? ' & envoi' : ''}</small></h2>
                <div class="actions"><button class="btn" id="bp-clear"><i class="fa-solid fa-trash"></i>Vider</button></div></div>
            <div class="bipper-page">
                <div style="display:flex;flex-direction:column;align-items:center;justify-content:center;gap:calc(18 * var(--px))"><div class="pager-static" style="zoom:1.25">
                    <div class="pager-led" style="animation:none;opacity:.3"></div><div class="pager-brand">ALPHA<span>PAGE</span></div>
                    <div class="pager-lcd"><div class="lcd-top"><span id="bp-title">EN VEILLE</span><span id="bp-time"></span></div><div class="lcd-msg" id="bp-msg">AUCUN MESSAGE</div></div>
                    <div class="pager-keys"><span></span><span class="pad"></span><span></span></div></div>
                    <button class="btn sm" id="bp-test"><i class="fa-solid fa-bell"></i>Tester la sonnerie</button>
                    ${mgr ? `<div class="card card-pad" style="width:100%"><div class="sec-title"><i class="fa-solid fa-paper-plane"></i>Envoyer un bip</div>
                        <div class="input-group"><select class="inp" id="bp-tgt" style="flex:.8"><option value="astreinte">Astreintes</option><option value="all">Tout le personnel</option>${S.live.vehicles.map(v => `<option value="v:${esc(v.id)}">${esc(v.label)}</option>`).join('')}</select>
                        <input class="inp" id="bp-m" placeholder="Message..." maxlength="200"><button class="btn primary" id="bp-go"><i class="fa-solid fa-paper-plane"></i></button></div></div>` : ''}</div>
                <div class="card bip-hist"><div class="sec-title"><i class="fa-solid fa-clock-rotate-left"></i>Historique <span class="count" id="bp-n">0</span></div><div class="scroll" id="bp-list" style="flex:1"></div></div>
            </div>`;
        $('#bp-clear', el).onclick = () => { S.bips = []; this.update(); };
        $('#bp-test', el).onclick = () => play(S.cfg?.bipSound || 'bip.mp3', S.cfg?.bipVolume ?? 0.6);
        const go_ = $('#bp-go', el);
        if (go_) go_.onclick = async () => {
            const t = $('#bp-tgt', el).value, msg = $('#bp-m', el).value;
            const d = t.startsWith('v:') ? { target: 'vehicle', id: t.slice(2) } : { target: t };
            const r = await api('sendBip', { ...d, message: msg });
            if (result(r, `Bip envoyé (${r?.count ?? 0} destinataire(s))`)) $('#bp-m', el).value = '';
        };
        this.update();
    },
    show(b) {
        $('#bp-title', this.el).textContent = b ? b.title : 'EN VEILLE';
        $('#bp-time', this.el).textContent = b ? fmtTime(b.t) : '';
        $('#bp-msg', this.el).textContent = b ? b.message : 'AUCUN MESSAGE';
    },
    update() {
        $('#bp-n', this.el).textContent = S.bips.length;
        this.show(S.bips[0]);
        $('#bp-list', this.el).innerHTML = S.bips.map((b, k) => `<div class="bip-row" data-b="${k}"><time>${fmtTime(b.t)}</time><b>${esc(b.title)}</b><p>${esc(b.message)}</p>${b.coords?.x !== undefined ? '<i class="fa-solid fa-route muted" title="GPS"></i>' : ''}</div>`).join('') || emptyState('fa-pager', 'Aucun message reçu depuis votre connexion.');
        $$('[data-b]', this.el).forEach(r => r.onclick = () => {
            const b = S.bips[Number(r.dataset.b)];
            this.show(b);
            if (b?.coords?.x !== undefined) cli('gps', b.coords);
            if (b?.interventionId) go('interventions', { id: b.interventionId });
        });
    },
};
