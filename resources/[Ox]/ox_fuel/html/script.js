const container = document.getElementById('promptContainer');
const activeElements = {};

function upsertPrompt(p) {
    let el = activeElements[p.id];

    if (!el) {
        el = document.createElement('div');
        el.className = 'prompt';
        el.innerHTML = `
            <div class="key"></div>
            <div class="text"></div>
        `;
        container.appendChild(el);
        activeElements[p.id] = el;
    }

    el.querySelector('.key').innerText = p.key || 'E';
    el.querySelector('.text').innerText = p.label || 'Appuyer sur E pour faire le plein ou acheter un jerrican';
    el.style.left = `${p.x * 100}%`;
    el.style.top = `${p.y * 100}%`;
    el.classList.remove('hidden');
}

function removeStalePrompts(currentIds) {
    for (const id in activeElements) {
        if (!currentIds.has(id)) {
            activeElements[id].remove();
            delete activeElements[id];
        }
    }
}

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'showPrompts') {
        const currentIds = new Set((data.prompts || []).map((p) => String(p.id)));

        (data.prompts || []).forEach((p) => upsertPrompt({ ...p, id: String(p.id) }));
        removeStalePrompts(currentIds);
    } else if (data.action === 'hidePrompts') {
        removeStalePrompts(new Set());
    }
});
