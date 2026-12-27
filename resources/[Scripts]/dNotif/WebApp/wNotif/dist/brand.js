// Notification « Parislife RP » (ajout dNotif)
// Codes couleur acceptés dans le message : ~g~ ~r~ ~b~ ~o~ ~y~ ~p~ ~c~ ~s~ / ~w~ (retour au blanc)
(function () {
    const COLORS = {
        g: '#38D662', // vert
        r: '#ff4b4b', // rouge
        b: '#4f86ff', // bleu
        o: '#F78434', // orange
        y: '#F7E034', // jaune
        p: '#9163CB', // violet
        c: '#9a9a9a', // gris
        s: null,
        w: null
    };

    function escapeHtml(str) {
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    function format(message) {
        const parts = escapeHtml(message).split(/~([a-z])~/);
        let html = '';
        let open = false;
        for (let i = 0; i < parts.length; i++) {
            if (i % 2 === 0) {
                html += parts[i];
            } else if (Object.prototype.hasOwnProperty.call(COLORS, parts[i])) {
                if (open) { html += '</span>'; open = false; }
                const color = COLORS[parts[i]];
                if (color) { html += `<span style="color:${color}">`; open = true; }
            }
        }
        if (open) html += '</span>';
        return html.replace(/\n/g, '<br>');
    }

    function container() {
        let el = document.getElementById('brandNotifContainer');
        if (!el) {
            el = document.createElement('div');
            el.id = 'brandNotifContainer';
            document.body.appendChild(el);
        }
        return el;
    }

    function show(data) {
        const time = Number(data.time) || 5000;
        const notif = document.createElement('div');
        notif.className = 'brandNotif';
        notif.innerHTML = `
            <div class="brandNotifTimer"><div class="brandNotifTimerBar"></div></div>
            <div class="brandNotifBody">
                <div class="brandNotifHeader">
                    <img class="brandNotifLogo" src="${escapeHtml(data.logo || 'parislife.png')}" onerror="this.style.display='none'">
                    <div>
                        <div class="brandNotifTitle">${escapeHtml(data.title || 'Parislife RP')}</div>
                        <div class="brandNotifSubtitle">${escapeHtml(data.subtitle || 'Général')}</div>
                    </div>
                </div>
                <div class="brandNotifText">${format(data.message || '')}</div>
            </div>`;

        const list = container();
        list.appendChild(notif);
        while (list.children.length > 5) list.removeChild(list.firstChild);

        const bar = notif.querySelector('.brandNotifTimerBar');
        bar.style.transitionDuration = time + 'ms';
        requestAnimationFrame(() => requestAnimationFrame(() => { bar.style.width = '0%'; }));

        setTimeout(() => {
            notif.classList.add('out');
            setTimeout(() => notif.remove(), 400);
        }, time);
    }

    window.addEventListener('message', (event) => {
        const d = event.data;
        if (d && d.action === 'brandNotif') show(d);
    });
})();
