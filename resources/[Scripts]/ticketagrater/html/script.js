let canvas, ctx;
let isScratching = false;
let scratchedPixels = 0;
let totalPixels = 0;
let currentTicket = null;
let rewardRevealed = false;

// Initialisation
$(document).ready(function() {
    canvas = document.getElementById('scratchCanvas');
    ctx = canvas.getContext('2d');
    
    // Écouter les messages du client Lua
    window.addEventListener('message', function(event) {
        const data = event.data;
        
        if (data.action === 'openTicket') {
            openTicket(data.ticketType, data.ticketData);
        } else if (data.action === 'showResult') {
            showResult(data.reward);
        }
    });
});

// Ouvrir le ticket
function openTicket(ticketType, ticketData, reward) {
    currentTicket = {
        type: ticketType,
        data: ticketData,
        reward: reward
    };
    
    rewardRevealed = false;
    scratchedPixels = 0;
    lastLoggedProgress = 0;
    
    // Afficher le conteneur
    $('#container').removeClass('hidden').show();
    
    // Appliquer le style du ticket
    $('#ticket-wrapper').removeClass('ticket-bronze ticket-argent ticket-or ticket-diamant big-win');
    $('#ticket-wrapper').addClass('ticket-' + ticketType.replace('ticket_', ''));
    
    // Mettre à jour le titre
    $('#ticket-title').text(ticketData.label.toUpperCase());
    
    // Réinitialiser la récompense
    $('#reward-display').hide().addClass('hidden');
    $('#reward-icon').text('🎁');
    $('#reward-title').text('FÉLICITATIONS !').css('color', '#FFD700');
    $('#reward-text').text('VOUS AVEZ GAGNÉ');
    $('#reward-amount').text('0$').removeClass('mega-win big-win medium-win no-win');
    $('#close-btn').hide();
    
    // Afficher les éléments de grattage
    $('#scratch-hint').show();
    $('#scratch-progress').show();
    $('#progress-bar').css('width', '0%');
    
    // Afficher le canvas
    $(canvas).show();
    
    // Initialiser le canvas
    initCanvas();
}

// Initialiser le canvas de grattage
function initCanvas() {
    // Définir la taille du canvas
    const rect = canvas.getBoundingClientRect();
    
    // Vérifier que le canvas a une taille valide
    if (rect.width === 0 || rect.height === 0) {
        console.error('Canvas rect size is 0, retrying...');
        setTimeout(initCanvas, 100);
        return;
    }
    
    canvas.width = rect.width * 2; // Haute résolution
    canvas.height = rect.height * 2;
    ctx.scale(2, 2);
    
    // Dessiner un fond premium avec dégradé complexe
    const baseColor = currentTicket.data.color;
    const gradient = ctx.createLinearGradient(0, 0, canvas.width, canvas.height);
    
    // Dégradé multi-points selon le type de ticket
    switch(currentTicket.type) {
        case 'ticket_bronze':
            gradient.addColorStop(0, '#E6A857');
            gradient.addColorStop(0.25, '#CD7F32');
            gradient.addColorStop(0.5, '#B87333');
            gradient.addColorStop(0.75, '#CD7F32');
            gradient.addColorStop(1, '#8B4513');
            break;
        case 'ticket_argent':
            gradient.addColorStop(0, '#F5F5F5');
            gradient.addColorStop(0.25, '#C0C0C0');
            gradient.addColorStop(0.5, '#A8A8A8');
            gradient.addColorStop(0.75, '#C0C0C0');
            gradient.addColorStop(1, '#808080');
            break;
        case 'ticket_or':
            gradient.addColorStop(0, '#FFD700');
            gradient.addColorStop(0.25, '#FFA500');
            gradient.addColorStop(0.5, '#FF8C00');
            gradient.addColorStop(0.75, '#FFA500');
            gradient.addColorStop(1, '#FFD700');
            break;
        case 'ticket_diamant':
            gradient.addColorStop(0, '#E0F7FA');
            gradient.addColorStop(0.25, '#B2EBF2');
            gradient.addColorStop(0.5, '#4DD0E1');
            gradient.addColorStop(0.75, '#00BCD4');
            gradient.addColorStop(1, '#0097A7');
            break;
        default:
            gradient.addColorStop(0, baseColor);
            gradient.addColorStop(1, adjustColor(baseColor, -30));
    }
    
    ctx.fillStyle = gradient;
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    
    // AFFICHER LE LOT GAGNÉ SOUS LA COUCHE À GRATTER
    if (currentTicket.reward) {
        displayRewardInTicketCanvas(currentTicket.reward);
    }
    
    // Ajouter un overlay de brillance
    const shineGradient = ctx.createLinearGradient(0, 0, canvas.width, canvas.height / 3);
    shineGradient.addColorStop(0, 'rgba(255, 255, 255, 0.3)');
    shineGradient.addColorStop(1, 'rgba(255, 255, 255, 0)');
    ctx.fillStyle = shineGradient;
    ctx.fillRect(0, 0, canvas.width, canvas.height / 3);
    
    // Ajouter un motif de texture
    addScratchTexture();
    
    // Ajouter des motifs décoratifs selon le type de ticket
    addTicketPattern();
    
    // Ajouter du texte premium avec effets
    addPremiumTextLocal();
    
    // Réinitialiser le mode de composition
    ctx.globalCompositeOperation = 'source-over';
    
    // Calculer le nombre total de pixels
    totalPixels = canvas.width * canvas.height;
    
    // Activer les événements de grattage
    setupScratchEvents();
}

// Ajouter une texture de grattage avancée
function addScratchTexture() {
    // Vérifier que le canvas a une taille valide
    if (canvas.width === 0 || canvas.height === 0) {
        console.warn('Canvas size is 0, skipping texture');
        return;
    }
    
    const imageData = ctx.getImageData(0, 0, canvas.width, canvas.height);
    const data = imageData.data;
    
    // Ajouter du bruit et des motifs
    for (let y = 0; y < canvas.height; y++) {
        for (let x = 0; x < canvas.width; x++) {
            const i = (y * canvas.width + x) * 4;
            
            // Bruit aléatoire
            const noise = Math.random() * 30 - 15;
            
            // Motif diagonal
            const diagonal = Math.sin((x + y) * 0.05) * 10;
            
            // Motif de cercles
            const circles = Math.sin(Math.sqrt(x * x + y * y) * 0.02) * 5;
            
            const combined = noise + diagonal + circles;
            
            data[i] += combined;     // Rouge
            data[i + 1] += combined; // Vert
            data[i + 2] += combined; // Bleu
        }
    }
    
    ctx.putImageData(imageData, 0, 0);
    
    // Ajouter des reflets brillants
    addShinyOverlay();
}

// Ajouter des reflets brillants
function addShinyOverlay() {
    const gradient = ctx.createLinearGradient(0, 0, canvas.width, 0);
    gradient.addColorStop(0, 'transparent');
    gradient.addColorStop(0.3, 'rgba(255, 255, 255, 0.1)');
    gradient.addColorStop(0.5, 'rgba(255, 255, 255, 0.2)');
    gradient.addColorStop(0.7, 'rgba(255, 255, 255, 0.1)');
    gradient.addColorStop(1, 'transparent');
    
    ctx.fillStyle = gradient;
    ctx.fillRect(0, 0, canvas.width, canvas.height);
}

// Configurer les événements de grattage
function setupScratchEvents() {
    // Souris
    canvas.addEventListener('mousedown', startScratching);
    canvas.addEventListener('mousemove', scratch);
    canvas.addEventListener('mouseup', stopScratching);
    canvas.addEventListener('mouseleave', stopScratching);
    
    // Tactile
    canvas.addEventListener('touchstart', function(e) {
        e.preventDefault();
        startScratching(e);
    });
    canvas.addEventListener('touchmove', function(e) {
        e.preventDefault();
        scratch(e);
    });
    canvas.addEventListener('touchend', function(e) {
        e.preventDefault();
        stopScratching(e);
    });
}

// Commencer à gratter
function startScratching(e) {
    isScratching = true;
    scratch(e);
}

// Gratter avec effets de poussière
function scratch(e) {
    if (!isScratching) return;
    
    const rect = canvas.getBoundingClientRect();
    let x, y;
    
    if (e.type.includes('touch')) {
        x = (e.touches[0].clientX - rect.left) * 2;
        y = (e.touches[0].clientY - rect.top) * 2;
    } else {
        x = (e.clientX - rect.left) * 2;
        y = (e.clientY - rect.top) * 2;
    }
    
    // Dessiner un cercle transparent avec effet
    ctx.globalCompositeOperation = 'destination-out';
    
    // Grattage principal avec dégradé - TAILLE AUGMENTÉE
    const brushSize = 60; // Augmenté de 45 à 60
    const scratchGradient = ctx.createRadialGradient(x, y, 0, x, y, brushSize);
    scratchGradient.addColorStop(0, 'rgba(0, 0, 0, 1)');
    scratchGradient.addColorStop(0.6, 'rgba(0, 0, 0, 0.9)');
    scratchGradient.addColorStop(0.85, 'rgba(0, 0, 0, 0.5)');
    scratchGradient.addColorStop(1, 'rgba(0, 0, 0, 0)');
    
    ctx.fillStyle = scratchGradient;
    ctx.beginPath();
    ctx.arc(x, y, brushSize, 0, Math.PI * 2);
    ctx.fill();
    
    // Ajouter des particules de poussière plus réalistes - PLUS DE PARTICULES
    for (let i = 0; i < 12; i++) { // Augmenté de 8 à 12
        const angle = (Math.PI * 2 * i) / 12 + Math.random() * 0.5;
        const distance = Math.random() * 40 + 25; // Distance augmentée
        const offsetX = Math.cos(angle) * distance;
        const offsetY = Math.sin(angle) * distance;
        const size = Math.random() * 15 + 5; // Taille augmentée
        
        ctx.globalAlpha = Math.random() * 0.6 + 0.3;
        ctx.beginPath();
        ctx.arc(x + offsetX, y + offsetY, size, 0, Math.PI * 2);
        ctx.fill();
    }
    
    ctx.globalAlpha = 1;
    
    // Créer des particules visuelles animées
    createScratchParticles(rect.left + x / 2, rect.top + y / 2);
    
    // Calculer le pourcentage gratté
    updateScratchProgress();
}

// Créer des particules de grattage animées - AMÉLIORÉES
function createScratchParticles(x, y) {
    const colors = [
        currentTicket.data.color,
        adjustColor(currentTicket.data.color, 30),
        adjustColor(currentTicket.data.color, -30),
        '#FFD700', // Or
        '#FFA500'  // Orange
    ];
    
    // Plus de particules pour un effet plus riche
    for (let i = 0; i < 6; i++) { // Augmenté de 3 à 6
        const particle = $('<div class="scratch-particle"></div>');
        const angle = Math.random() * Math.PI * 2;
        const velocity = Math.random() * 70 + 40; // Vitesse augmentée
        const size = Math.random() * 10 + 5; // Taille augmentée
        
        particle.css({
            left: x + 'px',
            top: y + 'px',
            width: size + 'px',
            height: size + 'px',
            background: colors[Math.floor(Math.random() * colors.length)],
            '--tx': (Math.cos(angle) * velocity) + 'px',
            '--ty': (Math.sin(angle) * velocity - 40) + 'px', // Mouvement vers le haut plus prononcé
            boxShadow: `0 0 ${size}px ${colors[Math.floor(Math.random() * colors.length)]}`
        });
        
        $('#container').append(particle);
        
        setTimeout(() => particle.remove(), 700); // Durée légèrement augmentée
    }
}

// Arrêter de gratter
function stopScratching() {
    isScratching = false;
}

// Mettre à jour la progression du grattage
let lastLoggedProgress = 0;
function updateScratchProgress() {
    // Vérifier que le canvas est valide
    if (canvas.width === 0 || canvas.height === 0) {
        return;
    }
    
    const imageData = ctx.getImageData(0, 0, canvas.width, canvas.height);
    let transparent = 0;
    
    for (let i = 3; i < imageData.data.length; i += 4) {
        if (imageData.data[i] < 128) {
            transparent++;
        }
    }
    
    const percentage = (transparent / totalPixels) * 100;
    $('#progress-bar').css('width', percentage + '%');
    
    // Logger seulement tous les 10%
    if (Math.floor(percentage / 10) > Math.floor(lastLoggedProgress / 10)) {
        lastLoggedProgress = percentage;
    }
    
    // Si plus de 65% est gratté, révéler automatiquement (réduit de 70%)
    if (percentage > 65 && !rewardRevealed) {
        revealReward();
    }
}

// Révéler la récompense
function revealReward() {
    rewardRevealed = true;
    
    // Désactiver les événements de grattage
    isScratching = false;
    
    // Demander la récompense au serveur AVANT de masquer le canvas
    $.post('https://ticketagrater/revealReward', JSON.stringify({}));
    
    // Masquer l'indice et la barre de progression
    $('#scratch-hint').fadeOut(300);
    $('#progress-bar').parent().fadeOut(300);
    
    // Attendre un peu avant de masquer le canvas pour que le serveur réponde
    setTimeout(function() {
        // Masquer le canvas avec animation
        $(canvas).fadeOut(500);
    }, 200);
}

// Afficher le résultat
function showResult(reward) {
    let rewardText = '';
    let rewardIcon = '🎁';
    let isBigWin = false;
    let rewardClass = '';
    
    // Masquer le canvas
    $(canvas).fadeOut(400);
    
    // Préparer l'affichage de la récompense
    $('#reward-title').text('FÉLICITATIONS !').css('color', '#FFD700');
    $('#reward-text').text('VOUS AVEZ GAGNÉ');
    $('#reward-amount').removeClass('mega-win big-win medium-win no-win');
    $('#reward-display').removeClass('lost');
    
    if (reward.money && reward.money > 0) {
        rewardText = reward.money.toLocaleString('fr-FR') + '$';
        
        if (reward.money >= 100000) {
            rewardIcon = '💎💰💎';
            isBigWin = true;
            rewardClass = 'mega-win';
        } else if (reward.money >= 50000) {
            rewardIcon = '💎';
            isBigWin = true;
            rewardClass = 'big-win';
        } else if (reward.money >= 10000) {
            rewardIcon = '💰💰';
            rewardClass = 'medium-win';
        } else {
            rewardIcon = '💰';
        }
    } else if (reward.item) {
        rewardText = reward.label;
        rewardIcon = '📦';
    } else if (reward.vehicle) {
        rewardText = reward.label;
        rewardIcon = '🚗✨';
        isBigWin = true;
        rewardClass = 'mega-win';
    } else {
        rewardText = 'RIEN';
        rewardIcon = '😢💔';
        rewardClass = 'no-win';
        $('#reward-title').text('DOMMAGE !').css({
            'color': '#ff6666',
            'text-shadow': '0 0 50px rgba(255, 102, 102, 1), 0 0 100px rgba(255, 102, 102, 0.7), 0 5px 15px rgba(0, 0, 0, 1)'
        });
        $('#reward-text').text('RÉESSAYEZ VOTRE CHANCE');
        $('#reward-amount').addClass('no-win');
        $('#reward-display').addClass('lost');
    }
    
    // Afficher la récompense
    $('#reward-icon').text(rewardIcon);
    $('#reward-amount').text(rewardText).addClass(rewardClass);
    
    // Afficher reward-display
    $('#reward-display').removeClass('hidden').css('opacity', '0').show().animate({ opacity: 1 }, 600);
    
    // Retirer la classe lost si c'est un gain
    if (rewardClass !== 'no-win') {
        $('#reward-display').removeClass('lost');
    }
    
    // Si gros gain, ajouter des effets
    if (isBigWin) {
        $('#ticket-wrapper').addClass('big-win');
        createConfetti();
        
        // Vibration si supportée
        if (navigator.vibrate) {
            navigator.vibrate([100, 50, 100, 50, 200]);
        }
    }
    
    // Afficher le bouton de fermeture
    setTimeout(function() {
        $('#close-btn').css({
            'opacity': '0',
            'transform': 'scale(0.9)'
        }).show().animate({
            opacity: 1
        }, 400, function() {
            $(this).css('transform', 'scale(1)');
        });
    }, 800);
}

// Créer des confettis améliorés
function createConfetti() {
    const colors = ['#FFD700', '#FFA500', '#FF6347', '#4169E1', '#32CD32', '#FF1493', '#00CED1'];
    const shapes = ['●', '■', '▲', '★'];
    
    for (let i = 0; i < 100; i++) {
        setTimeout(function() {
            const shape = shapes[Math.floor(Math.random() * shapes.length)];
            const confetti = $('<div class="confetti">' + shape + '</div>');
            confetti.css({
                left: Math.random() * 100 + '%',
                top: '-20px',
                color: colors[Math.floor(Math.random() * colors.length)],
                fontSize: (Math.random() * 20 + 15) + 'px',
                animationDelay: Math.random() * 1 + 's',
                animationDuration: (Math.random() * 2 + 2) + 's',
                opacity: Math.random() * 0.5 + 0.5
            });
            $('body').append(confetti);
            
            setTimeout(function() {
                confetti.remove();
            }, 6000);
        }, i * 30);
    }
    
    // Ajouter un effet de flash
    $('body').append('<div class="flash-effect"></div>');
    setTimeout(function() {
        $('.flash-effect').remove();
    }, 500);
}

// Fermer le ticket
$('#close-btn').click(function() {
    closeTicket();
});

// Fermer avec Échap
$(document).keyup(function(e) {
    if (e.key === 'Escape') {
        closeTicket();
    }
});

function closeTicket() {
    $('#container').fadeOut(300, function() {
        $('#container').addClass('hidden');
        $('#ticket-wrapper').removeClass('big-win');
        $('.confetti').remove();
        $('.scratch-particle').remove();
        
        // Réinitialiser
        $('#reward-display').hide().addClass('hidden');
        $('#close-btn').hide();
        $(canvas).show();
    });
    
    // Informer le client Lua
    $.post('https://ticketagrater/closeTicket', JSON.stringify({}));
}

// Fonction utilitaire pour ajuster la couleur
function adjustColor(color, amount) {
    const clamp = (num) => Math.min(Math.max(num, 0), 255);
    
    const num = parseInt(color.replace('#', ''), 16);
    const r = clamp((num >> 16) + amount);
    const g = clamp(((num >> 8) & 0x00FF) + amount);
    const b = clamp((num & 0x0000FF) + amount);
    
    return '#' + (0x1000000 + (r << 16) + (g << 8) + b).toString(16).slice(1);
}

// Afficher le lot gagné dans le canvas (sous la couche à gratter)
function displayRewardInTicketCanvas(reward) {
    if (!reward) return;
    
    ctx.save();
    
    // Déterminer le texte et la couleur selon la récompense
    let rewardText = '';
    let textColor = '#FFD700';
    let fontSize = 80;
    
    if (reward.money && reward.money > 0) {
        rewardText = reward.money.toLocaleString('fr-FR') + '$';
        if (reward.money >= 100000) {
            textColor = '#FF1493';
            fontSize = 100;
        } else if (reward.money >= 50000) {
            textColor = '#00CED1';
            fontSize = 90;
        }
    } else if (reward.item) {
        rewardText = reward.label;
        fontSize = 60;
        textColor = '#FFD700';
    } else if (reward.vehicle) {
        rewardText = '🚗 ' + reward.label;
        fontSize = 65;
        textColor = '#00CED1';
    } else {
        rewardText = 'RIEN';
        textColor = '#666';
        fontSize = 70;
    }
    
    // Dessiner le fond pour le texte
    const centerX = canvas.width / 4;
    const centerY = canvas.height / 4;
    const padding = 40;
    
    // Fond semi-transparent
    ctx.fillStyle = 'rgba(0, 0, 0, 0.7)';
    ctx.fillRect(centerX - 200, centerY - 60, 400, 120);
    
    // Bordure dorée
    ctx.strokeStyle = '#FFD700';
    ctx.lineWidth = 4;
    ctx.strokeRect(centerX - 200, centerY - 60, 400, 120);
    
    // Texte du lot
    ctx.fillStyle = textColor;
    ctx.font = `bold ${fontSize}px Poppins`;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.shadowColor = 'rgba(0, 0, 0, 0.9)';
    ctx.shadowBlur = 20;
    ctx.shadowOffsetX = 4;
    ctx.shadowOffsetY = 4;
    
    ctx.fillText(rewardText, centerX, centerY);
    
    // Label "VOUS AVEZ GAGNÉ"
    ctx.fillStyle = '#FFF';
    ctx.font = 'bold 30px Poppins';
    ctx.shadowBlur = 15;
    ctx.fillText('VOUS AVEZ GAGNÉ', centerX, centerY - 50);
    
    ctx.restore();
}

// Fonction pour ajouter du texte premium (intégré)
function addPremiumTextLocal() {
    const centerX = canvas.width / 4;
    const centerY = canvas.height / 4;
    const fontSize = 70;
    
    // Style selon le type de ticket
    let textColor, shadowColor, textGlow, strokeColor;
    
    switch(currentTicket.type) {
        case 'ticket_bronze':
            textColor = 'rgba(255, 200, 100, 0.8)';
            shadowColor = 'rgba(139, 69, 19, 0.9)';
            textGlow = 'rgba(255, 140, 0, 0.6)';
            strokeColor = 'rgba(255, 215, 0, 0.4)';
            break;
        case 'ticket_argent':
            textColor = 'rgba(255, 255, 255, 0.85)';
            shadowColor = 'rgba(100, 100, 100, 0.9)';
            textGlow = 'rgba(220, 220, 220, 0.7)';
            strokeColor = 'rgba(255, 255, 255, 0.5)';
            break;
        case 'ticket_or':
            textColor = 'rgba(255, 235, 0, 0.95)';
            shadowColor = 'rgba(255, 140, 0, 0.9)';
            textGlow = 'rgba(255, 255, 255, 0.8)';
            strokeColor = 'rgba(255, 255, 255, 0.6)';
            break;
        case 'ticket_diamant':
            textColor = 'rgba(200, 235, 255, 0.95)';
            shadowColor = 'rgba(0, 150, 255, 0.9)';
            textGlow = 'rgba(255, 255, 255, 0.9)';
            strokeColor = 'rgba(255, 255, 255, 0.7)';
            break;
        default:
            textColor = 'rgba(255, 255, 255, 0.7)';
            shadowColor = 'rgba(0, 0, 0, 0.8)';
            textGlow = 'rgba(255, 255, 255, 0.4)';
            strokeColor = 'rgba(255, 255, 255, 0.3)';
    }
    
    ctx.font = `bold ${fontSize}px Poppins`;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    
    // Grille de textes premium
    const rows = 3;
    const cols = 2;
    const spacingX = canvas.width / cols;
    const spacingY = canvas.height / (rows + 1);
    
    for (let row = 0; row < rows; row++) {
        for (let col = 0; col < cols; col++) {
            const x = (col + 0.5) * spacingX;
            const y = (row + 1) * spacingY;
            
            // Ombre profonde
            ctx.shadowColor = 'rgba(0, 0, 0, 0.9)';
            ctx.shadowBlur = 25;
            ctx.shadowOffsetX = 5;
            ctx.shadowOffsetY = 5;
            ctx.fillStyle = 'rgba(0, 0, 0, 0.6)';
            ctx.fillText('GRATTEZ', x + 4, y + 4);
            
            // Contour extérieur
            if (currentTicket.type === 'ticket_or' || currentTicket.type === 'ticket_diamant') {
                ctx.strokeStyle = strokeColor;
                ctx.lineWidth = 4;
                ctx.shadowColor = textGlow;
                ctx.shadowBlur = 20;
                ctx.shadowOffsetX = 0;
                ctx.shadowOffsetY = 0;
                ctx.strokeText('GRATTEZ', x, y);
            }
            
            // Texte principal avec glow
            ctx.shadowColor = textGlow;
            ctx.shadowBlur = 20;
            ctx.shadowOffsetX = 0;
            ctx.shadowOffsetY = 0;
            ctx.fillStyle = textColor;
            ctx.fillText('GRATTEZ', x, y);
        }
    }
    
    // Ajouter des icônes pour les tickets premium
    if (currentTicket.type === 'ticket_or' || currentTicket.type === 'ticket_diamant') {
        addPremiumIconsLocal();
    }
    
    // Réinitialiser
    ctx.shadowColor = 'transparent';
    ctx.shadowBlur = 0;
}

// Ajouter des icônes premium
function addPremiumIconsLocal() {
    const iconSize = 25;
    let iconColor = currentTicket.type === 'ticket_or' 
        ? 'rgba(255, 215, 0, 0.7)' 
        : 'rgba(185, 242, 255, 0.7)';
    
    ctx.globalAlpha = 0.6;
    
    // Étoiles en cercle
    for (let i = 0; i < 12; i++) {
        const angle = (Math.PI * 2 * i) / 12;
        const radius = Math.min(canvas.width, canvas.height) * 0.35;
        const x = canvas.width / 4 + Math.cos(angle) * radius;
        const y = canvas.height / 4 + Math.sin(angle) * radius;
        
        drawStarLocal(x, y, iconSize, iconColor);
    }
    
    ctx.globalAlpha = 1;
}

// Dessiner une étoile locale
function drawStarLocal(x, y, size, color) {
    ctx.save();
    ctx.fillStyle = color;
    ctx.shadowColor = color;
    ctx.shadowBlur = 15;
    
    ctx.beginPath();
    const spikes = 5;
    const outerRadius = size;
    const innerRadius = size * 0.4;
    
    for (let i = 0; i < spikes * 2; i++) {
        const radius = i % 2 === 0 ? outerRadius : innerRadius;
        const angle = (Math.PI * i) / spikes - Math.PI / 2;
        const px = x + Math.cos(angle) * radius;
        const py = y + Math.sin(angle) * radius;
        
        if (i === 0) {
            ctx.moveTo(px, py);
        } else {
            ctx.lineTo(px, py);
        }
    }
    
    ctx.closePath();
    ctx.fill();
    ctx.restore();
}

