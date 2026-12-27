// bulle « E Zone AFK »
window.addEventListener('message', (event) => {
    const d = event.data || {};
    const el = document.getElementById('prompt');
    if (d.action === 'showPrompt') {
        el.querySelector('.key').innerText = d.key || 'E';
        el.querySelector('.text').innerText = d.label || 'Zone AFK';
        el.style.left = `${d.x * 100}%`;
        el.style.top = `${d.y * 100}%`;
        el.classList.remove('hidden');
    } else if (d.action === 'hidePrompt') {
        el.classList.add('hidden');
    }
});

// =====================================================================
// Zone AFK : panneau des gains
// =====================================================================
(function () {
    const $a = (id) => document.getElementById(id);
    const eur = (v) => `${Math.round(Number(v) || 0).toLocaleString('fr-FR')} €`;
    const dur = (m) => { m = Math.max(0, Math.floor(m || 0)); const h = Math.floor(m / 60); return h ? `${h} h ${String(m % 60).padStart(2, '0')}` : `${m} min`; };
    const mult = (v) => '×' + String(Math.round((v || 1) * 100) / 100).replace('.', ',');
    window.addEventListener('message', (event) => {
        const d = event.data || {};
        if (d.action === 'afkHud') {
            const hud = $a('afkHud');
            if (!d.show || !d.state) { hud.classList.add('hidden'); return; }
            const st = d.state;
            hud.classList.remove('hidden');
            const atMax = st.multiplier >= (st.maxMultiplier || d.max || 3);
            const inHour = st.minutes % 60;
            $a('afkTime').textContent = dur(st.minutes);
            $a('afkMult').textContent = mult(st.multiplier);
            $a('afkRate').textContent = `${eur(st.hourly)} / h en ce moment`;
            $a('afkBar').style.width = atMax ? '100%' : `${(inHour / 60) * 100}%`;
            $a('afkNextMult').textContent = atMax ? 'Multiplicateur maximum atteint 🔥'
                : `Prochain palier (${mult(st.nextMultiplier)}) dans ${60 - inHour} min · maximum dans ${dur(st.maxIn)}`;
            $a('afkNext').textContent = st.capReached ? '—' : eur(st.nextPay);
            $a('afkNextIn').textContent = st.capReached ? 'plafond du jour atteint' : `dans ${st.nextPayIn} min`;
            $a('afkEarned').textContent = eur(st.earned);
            $a('afkSince').textContent = `depuis ${dur(st.minutes)}`;
            $a('afkDay').textContent = eur(st.dayEarned);
            $a('afkDayTime').textContent = `${dur(st.dayMinutes)} en zone AFK` + (st.capHours > 0 ? ` / ${st.capHours} h` : '');
            $a('afkNextHourly').textContent = atMax ? `${eur(st.hourly)} / h` : `${eur(st.nextHourly)} / h`;
            $a('afkNextHourlyIn').textContent = atMax ? 'au maximum' : `à ${mult(st.nextMultiplier)}, dans ${60 - inHour} min`;
            $a('afkBase').textContent = `${eur(st.base)} / h`;
            $a('afkEvery').textContent = `toutes les ${st.every} min`;
            $a('afkMax').textContent = mult(st.maxMultiplier);
            const foot = $a('afkFoot');
            foot.classList.toggle('cap', !!st.capReached);
            foot.textContent = st.capReached ? `Plafond de ${st.capHours} h atteint : plus de gain AFK avant demain`
                : `/${d.command || 'afk'} pour sortir · sortir ou se déconnecter remet le multiplicateur à ×1`;
        } else if (d.action === 'afkPaid') {
            const p = $a('afkPaid');
            p.textContent = `+ ${eur(d.amount)}`;
            p.classList.remove('hidden');
            p.style.animation = 'none'; void p.offsetWidth; p.style.animation = '';
            clearTimeout(p._t); p._t = setTimeout(() => p.classList.add('hidden'), 3000);
        }
    });
})();


// montant au-dessus de la tête des joueurs AFK
(function () {
    const box = document.getElementById('afkTags');
    const tags = {};
    const eur = (v) => `${Math.round(Number(v) || 0).toLocaleString('fr-FR')} €`;
    const mult = (v) => 'x' + String(Math.round((v || 1) * 100) / 100).replace('.', ',');
    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action !== 'afkTags') return;
        const seen = {};
        for (const t of d.tags || []) {
            seen[t.id] = true;
            let el = tags[t.id];
            if (!el) {
                el = document.createElement('div');
                el.className = 'afk-tag';
                el.innerHTML = '<span class="e">🤑</span><span class="v"></span>';
                box.appendChild(el);
                tags[t.id] = el;
            }
            el.style.left = `${t.x * 100}%`;
            el.style.top = `${t.y * 100}%`;
            const v = eur(t.earned);
            if (el._v !== v) { el.querySelector('.v').textContent = v; el._v = v; }
        }
        for (const id in tags) {
            if (!seen[id]) { tags[id].remove(); delete tags[id]; }
        }
    });
})();


// classement de la semaine
(function () {
    const $b = (id) => document.getElementById(id);
    const eur = (v) => `${Math.round(Number(v) || 0).toLocaleString('fr-FR')} €`;
    const dur = (m) => { m = Math.max(0, Math.floor(m || 0)); const h = Math.floor(m / 60); return h ? `${h} h ${String(m % 60).padStart(2, '0')}` : `${m} min`; };
    const esc = (t) => String(t == null ? '' : t).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const medal = (r) => (r === 1 ? '🥇' : r === 2 ? '🥈' : r === 3 ? '🥉' : r);
    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action !== 'afkBoard') return;
        const box = $b('afkBoard');
        if (!d.show || !d.board) { box.classList.add('hidden'); return; }
        const b = d.board;
        box.classList.remove('hidden');
        $b('afkBoardSub').textContent = `Classé par ${b.rankBy === 'earned' ? 'gain' : 'temps passé'} · récompenses versées tous les dimanches à ${b.payHour} h`;
        $b('afkBoardRewards').innerHTML = (b.rewards || []).map((gc, i) => `<div>${medal(i + 1)} ${i + 1}<sup>${i ? 'e' : 'er'}</sup><b>${gc}<i class="gc-ico"></i></b></div>`).join('');
        const me = b.me || {};
        $b('afkBoardList').innerHTML = (b.top || []).length ? b.top.map((r) => `
            <div class="board-row${r.rank <= 3 ? ' top' + r.rank : ''}${r.rank === me.rank ? ' mine' : ''}">
                <span class="r">${medal(r.rank)}</span>
                <span class="n" title="${esc(r.name)}${r.gc ? ' · ' + r.gc + ' GoldCoins' : ''}">${esc(r.name)}</span>
                <span class="t">${dur(r.minutes)}</span>
                <span class="e">${eur(r.earned)}</span>
            </div>`).join('') : '<div class="board-empty">Personne pour le moment : sois le premier de la semaine !</div>';
        $b('afkBoardMe').innerHTML = `<span>Ta place : <b>${me.rank ? me.rank + (me.rank === 1 ? 'er' : 'e') : '—'}</b></span><span>${dur(me.minutes)} · <b>${eur(me.earned)}</b></span>`;
    });
})();


// « Ne pars pas ! » au moment de quitter le jeu
(function () {
    const $q = (id) => document.getElementById(id);
    const eur = (v) => `${Math.round(Number(v) || 0).toLocaleString('fr-FR')} €`;
    const mult = (v) => '×' + String(Math.round((v || 1) * 100) / 100).replace('.', ',');
    let night = '30 000 €', timer = null;
    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action === 'afkQuitPromo') {
            if (!d.show) { $q('afkQuit').classList.add('hidden'); return; }
            const p = d.promo || {};
            night = eur(p.night);
            $q('afkQuitNight').textContent = night;
            $q('afkQuitNightSub').textContent = `en une nuit (${p.hours} h), sans rien faire 🤑`;
            $q('afkQuitBase').textContent = `${eur(p.base)} / h`;
            $q('afkQuitMax').textContent = `${mult(p.max)} · ${eur(p.maxHourly)} / h`;
            $q('afkQuitTop').textContent = p.top ? `${p.top} GC au 1er` : 'Classement';
            $q('afkQuit').classList.remove('hidden');
        } else if (d.action === 'afkQuitOffer') {
            const box = $q('afkOffer');
            clearInterval(timer);
            if (!d.show) { box.classList.add('hidden'); return; }
            let left = d.seconds || 15;
            const tick = () => { $q('afkOfferSub').textContent = `jusqu'à ${night} en une nuit · ${left} s`; if (left-- <= 0) { clearInterval(timer); box.classList.add('hidden'); } };
            box.classList.remove('hidden'); tick();
            timer = setInterval(tick, 1000);
        }
    });
})();
