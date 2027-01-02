'use strict';
MODULES.unshift({ k: 'civil', l: 'Journal Civil', d: 'Mouvements suspects et changements au registre', i: 'search', s: 'pref' });

VIEWS.civil = async (token) => {
    const f = { q: '', cat: '', level: 0 };
    const box = h('div', { class: 'u-pane' });
    const kpis = h('div', { class: 'u-kpis' });
    let seq = 0, timer = null;
    const load = async () => {
        const mine = ++seq;
        const r = await api('civil', f);
        if (r.error || mine !== seq || token !== S.token) return;
        const s = r.stats || {};
        kpis.replaceChildren(kpi('Suspects à traiter', s.hot || 0, 'Sur 24 heures', 'u-due'), kpi('À surveiller', s.warn || 0, 'Sur 24 heures'), kpi('Événements', s.total || 0, 'Sur 24 heures'));
        const list = A(r.list);
        box.replaceChildren(...(list.length ? list.map((x) => row(`${x.name} : ${x.title}`, `${x.detail} · ${dateTime(x.at)}${x.done_by ? ` · traité par ${x.done_by}` : ''}`,
            tag(['', 'Info', 'À surveiller', 'Suspect'][x.level], x.level > 2 ? 'bad' : ''),
            x.identifier ? btn('Relevé', () => act('releveTotal', { id: x.identifier })) : null,
            x.done_by || x.level < 2 ? null : btn('Traiter', () => act('civilDone', { id: x.id }, load)))) : [empty('Aucun événement pour ces filtres.')]));
    };
    const select = (key, label, options) => h('select', { class: 'u-in', 'aria-label': label, onchange: (e) => { f[key] = e.target.value; load(); } },
        options.map(([v, l]) => h('option', { value: v }, l)));
    page('civil', kpis, h('div', { class: 'u-bar' },
        h('input', { class: 'u-in', type: 'search', placeholder: 'Nom, plaque, événement', 'aria-label': 'Rechercher', oninput: (e) => { f.q = e.target.value.trim(); clearTimeout(timer); timer = setTimeout(load, 300); } }),
        select('cat', 'Catégorie', [['', 'Toutes les catégories'], ['argent', 'Argent'], ['vehicule', 'Véhicules'], ['logement', 'Logements'], ['emploi', 'Emplois'], ['identite', 'Identités']]),
        select('level', 'Niveau', [['0', 'Tous les niveaux'], ['2', 'À surveiller et plus'], ['3', 'Suspects seulement']])), box);
    load();
};
