// ParislifeRP : écran « Jouer »
(function () {
    const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'PRLF_Arrivee';
    const $ = (id) => document.getElementById(id);
    let open = false;

    function initials(name) {
        return String(name || '?').trim().split(/\s+/).slice(0, 2).map((p) => p[0] || '').join('').toUpperCase() || '?';
    }

    function show(d) {
        $('jServer').textContent = d.serverName || 'PARISLIFE RP';
        $('jName').textContent = d.name || '';
        const av = $('jAvatar');
        av.textContent = initials(d.name);
        av.style.backgroundImage = '';
        if (d.avatar) {
            // photo Discord ; si elle ne charge pas, on garde les initiales
            const img = new Image();
            img.onload = () => { av.textContent = ''; av.style.backgroundImage = `url("${d.avatar}")`; };
            img.src = d.avatar;
        }
        $('jAcc').textContent = 'Discord : ' + (d.account || '');
        // temps de jeu en heures et minutes : « 249 h 18 min », « 12 min »
        const sec = Math.max(0, Math.floor(d.seconds || 0));
        const h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60);
        $('jHours').textContent = h > 0 ? `${h} h ${String(m).padStart(2, '0')} min` : `${m} min`;
        $('jLast').textContent = d.last || '';
        $('jPhrase').textContent = d.phrase || '';
        $('jPhrase').style.display = d.phrase ? '' : 'none';
        $('jouer').classList.add('on');
        open = true;
    }

    function play() {
        if (!open) return;
        open = false;
        $('jouer').classList.remove('on');
        fetch(`https://${RES}/jouer`, { method: 'POST', body: '{}' }).catch(() => {});
    }

    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action === 'jouer_show') show(d);
        else if (d.action === 'jouer_hide') { open = false; $('jouer').classList.remove('on'); }
    });
    document.addEventListener('DOMContentLoaded', () => { $('jPlay').addEventListener('click', play); });
    document.addEventListener('keydown', (e) => { if (open && e.key === 'Enter') play(); });
})();
