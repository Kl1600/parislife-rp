// Motifs décoratifs pour chaque type de ticket

function addTicketPattern() {
    const ticketType = currentTicket.type;
    
    ctx.globalAlpha = 0.15;
    
    switch(ticketType) {
        case 'ticket_bronze':
            addBronzePattern();
            break;
        case 'ticket_argent':
            addSilverPattern();
            break;
        case 'ticket_or':
            addGoldPattern();
            break;
        case 'ticket_diamant':
            addDiamondPattern();
            break;
    }
    
    ctx.globalAlpha = 1;
}

// Motif Bronze - Cercles concentriques
function addBronzePattern() {
    ctx.strokeStyle = 'rgba(255, 255, 255, 0.5)';
    ctx.lineWidth = 2;
    
    for (let i = 0; i < 8; i++) {
        const x = (i % 4) * (canvas.width / 8) + canvas.width / 8;
        const y = Math.floor(i / 4) * (canvas.height / 4) + canvas.height / 4;
        
        for (let r = 10; r < 50; r += 10) {
            ctx.beginPath();
            ctx.arc(x, y, r, 0, Math.PI * 2);
            ctx.stroke();
        }
    }
}

// Motif Argent - Lignes diagonales
function addSilverPattern() {
    ctx.strokeStyle = 'rgba(255, 255, 255, 0.6)';
    ctx.lineWidth = 3;
    
    const spacing = 40;
    for (let i = -canvas.height; i < canvas.width + canvas.height; i += spacing) {
        ctx.beginPath();
        ctx.moveTo(i, 0);
        ctx.lineTo(i + canvas.height, canvas.height);
        ctx.stroke();
    }
}

// Motif Or - Étoiles brillantes
function addGoldPattern() {
    ctx.fillStyle = 'rgba(255, 255, 255, 0.7)';
    ctx.strokeStyle = 'rgba(255, 255, 255, 0.7)';
    ctx.lineWidth = 2;
    
    for (let i = 0; i < 20; i++) {
        const x = (Math.random() * canvas.width);
        const y = (Math.random() * canvas.height);
        const size = Math.random() * 20 + 10;
        
        drawStar(x, y, 5, size, size / 2);
    }
}

// Motif Diamant - Cristaux géométriques
function addDiamondPattern() {
    ctx.strokeStyle = 'rgba(255, 255, 255, 0.8)';
    ctx.lineWidth = 2;
    
    for (let i = 0; i < 15; i++) {
        const x = (Math.random() * canvas.width);
        const y = (Math.random() * canvas.height);
        const size = Math.random() * 40 + 20;
        
        drawDiamond(x, y, size);
    }
}

// Dessiner une étoile
function drawStar(x, y, points, outer, inner) {
    ctx.beginPath();
    ctx.moveTo(x, y - outer);
    
    for (let i = 0; i < points * 2; i++) {
        const radius = i % 2 === 0 ? outer : inner;
        const angle = (Math.PI * i) / points - Math.PI / 2;
        ctx.lineTo(x + Math.cos(angle) * radius, y + Math.sin(angle) * radius);
    }
    
    ctx.closePath();
    ctx.fill();
    ctx.stroke();
}

// Dessiner un diamant
function drawDiamond(x, y, size) {
    ctx.beginPath();
    ctx.moveTo(x, y - size);
    ctx.lineTo(x + size * 0.6, y);
    ctx.lineTo(x, y + size);
    ctx.lineTo(x - size * 0.6, y);
    ctx.closePath();
    ctx.stroke();
    
    // Lignes internes
    ctx.beginPath();
    ctx.moveTo(x, y - size);
    ctx.lineTo(x, y + size);
    ctx.stroke();
    
    ctx.beginPath();
    ctx.moveTo(x - size * 0.6, y);
    ctx.lineTo(x + size * 0.6, y);
    ctx.stroke();
}

