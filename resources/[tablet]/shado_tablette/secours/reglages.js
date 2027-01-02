'use strict';

/* Réglages partagés avec la tablette police : thème, interface et notifications. */
const Reglages = (() => {
    const SKIN = 'shado_pv.skin.v2';
    const THEME = 'shado_pv.theme';
    const NOTIF = 'shado_sec.notif';
    const read = (k) => { try { return localStorage.getItem(k); } catch (e) { return null; } };
    const write = (k, v) => { try { localStorage.setItem(k, v); } catch (e) { } };

    let skin = read(SKIN) === 'classic' ? 'classic' : 'secours';
    let dark = read(THEME) ? read(THEME) === 'dark' : read('shado_tab_dark') === '1';
    let notif = { sound: true, volume: 1 };
    try { notif = { ...notif, ...JSON.parse(read(NOTIF) || '{}') }; } catch (e) { }

    const paint = () => {
        document.body.classList.toggle('dark', dark);
        document.body.dataset.skin = skin;
    };
    /* Redessine la page en cours sans fermer la fenêtre des paramètres. */
    function redraw() {
        paint();
        if (!S.me) return;
        renderHeader();
        if (!S.open || !S.onDuty || !currentPage || $('#login')) return;
        if (currentPage.unmount) currentPage.unmount();
        const el = document.createElement('div');
        el.className = `page page-${S.page}`;
        $('#content').innerHTML = '';
        $('#content').appendChild(el);
        currentPage = pageFor(S.page);
        currentPage.mount(el, {});
    }
    const pageFor = (name) => (name === 'home' && skin === 'classic' ? Pages.accueil : Pages[name]);

    window.addEventListener('storage', (e) => {
        if (e.key === THEME && e.newValue) { dark = e.newValue === 'dark'; redraw(); }
        if (e.key === SKIN && e.newValue) { skin = e.newValue === 'classic' ? 'classic' : 'secours'; redraw(); }
    });
    paint();

    return {
        skin: () => skin,
        dark: () => dark,
        notif: () => notif,
        pageFor,
        setSkin(v) { skin = v; write(SKIN, v); redraw(); },
        setDark(v) { dark = v; write(THEME, v ? 'dark' : 'light'); redraw(); },
        setNotif(k, v) { notif[k] = v; write(NOTIF, JSON.stringify(notif)); },
    };
})();

/* Son du bipeur, des appels et des interventions (les alarmes de caserne ne sont pas concernées). */
function playNotif(file, volume) {
    const p = Reglages.notif();
    if (p.sound) play(file, volume * p.volume);
}

async function refreshData() {
    await init();
    if (currentPage && currentPage.update) currentPage.update();
    toast('Données actualisées', 'info');
}

/* Petits boutons en bas à gauche (barre du bas en interface « Moins moderne »). */
function userFooter() {
    const photo = S.account && S.account.profile && S.account.profile.photo;
    const tool = (act, icon, title) => `<button type="button" class="sb-theme" data-act="${act}" title="${title}" aria-label="${title}"><i class="fa-solid ${icon}"></i></button>`;
    return `<div class="sb-user">
        <button type="button" class="sb-who" data-act="profile" title="Mon profil">
            <span class="av">${photo ? `<img src="${esc(photo)}" alt="">` : esc(initials(S.me.name))}</span>
            <span class="who"><b>${esc(S.me.name)}</b><small>${esc(S.me.gradeLabel || '')}</small></span></button>
        <div class="sb-tools">
            ${tool('refresh', 'fa-rotate-right', 'Actualiser')}
            ${tool('profile', 'fa-id-badge', 'Mon profil')}
            ${tool('login', 'fa-user', 'Mon identifiant')}
            ${tool('password', 'fa-key', 'Mon mot de passe')}
            ${tool('settings', 'fa-sliders', 'Paramètres')}
            ${tool('theme', Reglages.dark() ? 'fa-sun' : 'fa-moon', Reglages.dark() ? 'Mode clair' : 'Mode sombre')}
        </div></div>`;
}

function bindFooter() {
    const acts = {
        refresh: refreshData,
        profile: openProfile,
        login: changeLogin,
        password: () => changePassword(),
        settings: openSettings,
        theme: () => Reglages.setDark(!Reglages.dark()),
    };
    $$('[data-act]', $('#sidebar')).forEach(b => b.onclick = () => acts[b.dataset.act]());
}

function openSettings() {
    let tab = 'look';
    const m = modal({ title: '<i class="fa-solid fa-sliders"></i> Paramètres', body: '<div class="st-tabs"></div><div class="st-panel"></div>' });
    const tabs = m.el.querySelector('.st-tabs');
    const panel = m.el.querySelector('.st-panel');

    const card = (on, attr, preview, label, sub) => `<button type="button" class="st-card ${on ? 'on' : ''}" ${attr} aria-pressed="${on}">
        <span class="st-prev ${preview}"><i></i><i></i><i></i></span><b>${label}</b><small>${sub}</small></button>`;

    const panels = {
        look: () => `<p class="st-help">Ces choix sont propres à votre poste et communs avec la tablette police.</p>
            <div class="st-grid">${card(!Reglages.dark(), 'data-dark="0"', 'light', 'Clair', 'Fond blanc, idéal en plein jour')}
            ${card(Reglages.dark(), 'data-dark="1"', 'dark', 'Sombre', 'Fond noir, reposant la nuit')}</div>
            <p class="st-help">Interface de la tablette</p>
            <div class="st-grid">${card(Reglages.skin() === 'classic', 'data-skin-set="classic"', 'classic', 'Moins moderne', 'Accueil avec bannière')}
            ${card(Reglages.skin() === 'secours', 'data-skin-set="secours"', 'modern', 'Moderne', 'Menus à icônes, applications toujours visibles')}</div>`,
        notif: () => {
            const p = Reglages.notif();
            return `<p class="st-help">Concerne le bipeur, les appels entrants et les nouvelles interventions.</p>
                <label class="st-row"><span>Son des notifications</span><input type="checkbox" id="st-sound" ${p.sound ? 'checked' : ''}></label>
                <label class="st-row"><span>Volume</span><input type="range" id="st-vol" min="0" max="100" value="${Math.round(p.volume * 100)}"></label>
                <button type="button" class="btn" id="st-test">Tester le son</button>`;
        },
        account: () => `<p class="st-help">Identifiant : <b>${esc(S.account.login || '—')}</b></p>
            <button type="button" class="btn block" id="st-out">Se déconnecter</button>
            <button type="button" class="btn block" id="st-duty">Terminer le service</button>`,
    };

    const render = () => {
        tabs.innerHTML = [['look', 'Apparence', 'fa-sun'], ['notif', 'Notifications', 'fa-bell'], ['account', 'Compte', 'fa-user']]
            .map(([k, l, ic]) => `<button type="button" class="${tab === k ? 'on' : ''}" data-tab="${k}"><i class="fa-solid ${ic}"></i>${l}</button>`).join('');
        panel.innerHTML = panels[tab]();
        $$('[data-tab]', tabs).forEach(b => b.onclick = () => { tab = b.dataset.tab; render(); });
        $$('[data-dark]', panel).forEach(b => b.onclick = () => { Reglages.setDark(b.dataset.dark === '1'); render(); });
        $$('[data-skin-set]', panel).forEach(b => b.onclick = () => { Reglages.setSkin(b.dataset.skinSet); render(); });
        const on = (id, ev, fn) => { const e = panel.querySelector(id); if (e) e[ev] = fn; };
        on('#st-sound', 'onchange', e => Reglages.setNotif('sound', e.target.checked));
        on('#st-vol', 'oninput', e => Reglages.setNotif('volume', Number(e.target.value) / 100));
        on('#st-test', 'onclick', () => playNotif(S.cfg?.bipSound || 'bip.ogg', S.cfg?.bipVolume ?? 0.6));
        on('#st-out', 'onclick', async () => {
            await api('accLogout');
            if (currentPage && currentPage.unmount) currentPage.unmount();
            currentPage = null;
            $('#content').innerHTML = '';
            showLogin();
        });
        on('#st-duty', 'onclick', async () => {
            const r = await api('dutySet', { on: false });
            if (r && r.ok) { S.onDuty = false; m.close(); dutyScreen(); }
        });
    };
    render();
}

/* Accueil « Moins moderne » : bannière et grille d'applications. */
const APP_DESC = {
    interventions: 'Suivre et engager les moyens', sta: 'Prendre les appels', stationnaire: 'Régulation au poste',
    carte: 'Engins et interventions', incendie: 'Feux, hydrants et fiches', engins: 'Parc et statuts',
    operationnel: 'Équipage et statut', garde: 'Effectifs et postes', patients: 'Dossiers et bilans',
    bilan: 'Saisir une fiche', protocoles: 'Conduites à tenir', stats: 'Activité du service',
    archives: 'Interventions closes', bipper: 'Messages reçus', rh: 'Personnel et grades',
};

Pages.accueil = {
    mount(el) { this.el = el; this.update(); },
    update() {
        const first = String(S.me.name || '').split(' ')[0];
        let html = `<div class="ac-banner"><div><h2>Bonjour${first ? ', ' + esc(first) : ''}</h2>
            <p>${esc([S.me.gradeLabel, jobCfg(S.me.jobKey).label].filter(Boolean).join(' · '))}</p></div>
            <div class="ac-emblem">${emblem(S.me.jobKey)}</div></div>`;
        NAV.filter(n => n.id !== 'home' && !(n.hide && n.hide())).forEach(n => {
            if (n.g) { html += `${html.includes('ac-grid') ? '</div>' : ''}<h3 class="ac-group">${esc(n.g)}</h3><div class="ac-grid">`; return; }
            const nb = n.nb ? n.nb() : 0;
            html += `<button type="button" class="ac-app" data-go="${n.id}"><i class="fa-solid ${n.icon}"></i>
                <span><b>${esc(callv(n.label))}</b><small>${APP_DESC[n.id] || ''}</small></span>${nb ? `<em>${nb}</em>` : ''}</button>`;
        });
        this.el.innerHTML = `${html}</div>`;
        $$('[data-go]', this.el).forEach(b => b.onclick = () => go(b.dataset.go));
    },
};
