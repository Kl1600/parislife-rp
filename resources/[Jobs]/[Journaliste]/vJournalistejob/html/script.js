const creatorModal = document.getElementById('creator-modal');
const adCard = document.getElementById('ad-card');
const closeBtn = document.getElementById('close-btn');
const btnPreview = document.getElementById('btn-preview');
const btnPublish = document.getElementById('btn-publish');

const inputTitle = document.getElementById('input-title');
const inputMessage = document.getElementById('input-message');
const inputUrl = document.getElementById('input-url');

const displayTitle = document.getElementById('display-title');
const displayMessage = document.getElementById('display-message');
const displayImg = document.getElementById('display-img');
const displayVideo = document.getElementById('display-video');
const mediaContainer = document.getElementById('media-container');
const progressBar = document.querySelector('.progress-bar');

let adTimeout;
let progressInterval;

window.addEventListener('message', function (event) {
    const data = event.data;

    if (data.action === 'openMenu') {
        creatorModal.classList.remove('hidden');
    }

    if (data.action === 'showAd') {
        showAdvertisement(data.title, data.message, data.url, data.type);
    }

    if (data.action === 'toggleHide') {
        if (adCard.classList.contains('show')) {
            adCard.classList.toggle('hidden');
        }
    }
});

closeBtn.addEventListener('click', closeMenu);

function closeMenu() {
    creatorModal.classList.add('hidden');
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

btnPreview.addEventListener('click', () => {
    const type = document.querySelector('input[name="mediatype"]:checked').value;
    showAdvertisement(
        inputTitle.value || "Titre de l'annonce",
        inputMessage.value || "Voici un exemple de texte pour voir le rendu.",
        inputUrl.value,
        type
    );
});

btnPublish.addEventListener('click', () => {
    const type = document.querySelector('input[name="mediatype"]:checked').value;

    if (!inputTitle.value || !inputMessage.value) return;

    fetch(`https://${GetParentResourceName()}/publishAd`, {
        method: 'POST',
        body: JSON.stringify({
            title: inputTitle.value,
            message: inputMessage.value,
            url: inputUrl.value,
            type: type
        })
    });

    closeMenu();
});

function showAdvertisement(title, message, url, type) {
    clearTimeout(adTimeout);
    clearInterval(progressInterval);
    adCard.classList.remove('show');

    setTimeout(() => {
        displayTitle.textContent = title;
        displayMessage.textContent = message;

        mediaContainer.classList.add('hidden');
        displayImg.style.display = 'none';
        displayVideo.style.display = 'none';

        if (url && url.length > 5) {
            mediaContainer.classList.remove('hidden');
            if (type === 'video') {
                displayVideo.style.display = 'block';
                displayVideo.src = url;
                displayVideo.play().catch(e => console.error("Video Error:", e));
            } else {
                displayImg.style.display = 'block';
                displayImg.src = url;
            }
        }

        adCard.classList.remove('hidden');
        requestAnimationFrame(() => {
            adCard.classList.add('show');
        });

        progressBar.style.transition = 'none';
        progressBar.style.width = '0%';

        setTimeout(() => {
            progressBar.style.transition = 'width 30s linear';
            progressBar.style.width = '100%';
        }, 100);

        adTimeout = setTimeout(() => {
            adCard.classList.remove('show');
            setTimeout(() => {
                adCard.classList.add('hidden');
                displayVideo.pause();
                displayVideo.src = "";
            }, 600);
        }, 30000);
    }, 300);
}