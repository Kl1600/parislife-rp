// Écran de pompe : compteurs à rouleaux (prix sur 4 chiffres, carburant sur 3)
const DIGIT_H = 60;

function makeDigits(rowId, count, beforeUnit) {
    const row = document.getElementById(rowId);
    const unit = row.querySelector('.unit');
    const rollers = [];
    for (let i = 0; i < count; i++) {
        const box = document.createElement('div');
        box.className = 'digit-box';
        const roller = document.createElement('div');
        roller.className = 'roller';
        roller.innerHTML = Array.from({ length: 10 }, (_, d) => `<span>${d}</span>`).join('');
        box.appendChild(roller);
        if (beforeUnit) row.insertBefore(box, unit); else row.appendChild(box);
        rollers.push(roller);
    }
    return rollers;
}

// Prix : « € 0 0 9 2 »  —  Carburant : « 0 9 5 L »
const priceRollers = makeDigits('priceRow', 4, false);
const fuelRollers = makeDigits('fuelRow', 3, true);

function setValue(rollers, value, instant) {
    const max = Math.pow(10, rollers.length) - 1;
    const n = Math.max(0, Math.min(max, Math.floor(Number(value) || 0)));
    const digits = String(n).padStart(rollers.length, '0');
    rollers.forEach((r, i) => {
        r.style.transition = instant ? 'none' : '';
        r.style.top = `${-Number(digits[i]) * DIGIT_H}px`;
    });
}

function update(price, fuel, instant) {
    setValue(priceRollers, price, instant);
    setValue(fuelRollers, fuel, instant);
}

// Valeurs de départ passées dans l'adresse (?price=…&fuel=…)
const params = new URLSearchParams(location.search);
update(params.get('price'), params.get('fuel'), true);

window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.type === 'updateGasStation') {
        document.body.classList.remove('off');
        update(d.price, d.fuel, false);
    } else if (d.type === 'hideGasStation') {
        document.body.classList.add('off');
    }
});
