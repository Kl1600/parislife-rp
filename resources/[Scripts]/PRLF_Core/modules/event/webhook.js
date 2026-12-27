(() => { // portée séparée (WaveShield ajoute aussi du JavaScript dans la ressource)
// ParislifeRP : envoie le message Discord d'un événement AVEC son image en pièce jointe
// (data/event_images/<type>.png). Plus besoin d'héberger l'image ailleurs : Discord l'affiche à coup sûr.
// Si le fichier n'existe pas, le message part avec l'image en lien (ConfigEvent.WebhookImages).
const fs = require('fs');
const path = require('path');
const https = require('https');
const { URL } = require('url');

function post(url, headers, body) {
    return new Promise((resolve) => {
        let u;
        try { u = new URL(url); } catch (e) { return resolve({ status: 0, body: 'URL invalide' }); }
        const req = https.request({ method: 'POST', hostname: u.hostname, port: u.port || 443, path: u.pathname + u.search,
            headers: Object.assign({ 'Content-Length': body.length }, headers) }, (res) => {
            let data = '';
            res.on('data', (c) => (data += c));
            res.on('end', () => resolve({ status: res.statusCode, body: data }));
        });
        req.on('error', (e) => resolve({ status: 0, body: e.message }));
        req.write(body);
        req.end();
    });
}

global.exports('SendEventWebhook', (url, payloadJson, eventType, fallbackImage) => {
    (async () => {
        let payload;
        try { payload = JSON.parse(payloadJson); } catch (e) { return console.log('[Event] message Discord invalide'); }
        const file = path.join(GetResourcePath(GetCurrentResourceName()), 'data', 'event_images', `${eventType}.png`);
        let res;
        if (fs.existsSync(file)) {
            const embed = payload.embeds && payload.embeds[0];
            if (embed) embed.image = { url: 'attachment://event.png' };
            payload.attachments = [{ id: 0, filename: 'event.png' }];
            const boundary = '----prlf' + Date.now().toString(16);
            const img = fs.readFileSync(file);
            const body = Buffer.concat([
                Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="payload_json"\r\nContent-Type: application/json\r\n\r\n${JSON.stringify(payload)}\r\n`),
                Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="files[0]"; filename="event.png"\r\nContent-Type: image/png\r\n\r\n`),
                img,
                Buffer.from(`\r\n--${boundary}--\r\n`),
            ]);
            res = await post(url, { 'Content-Type': `multipart/form-data; boundary=${boundary}` }, body);
            console.log(`[Event] Message Discord « ${eventType} » envoyé avec l'image data/event_images/${eventType}.png (statut ${res.status})`);
        } else {
            const embed = payload.embeds && payload.embeds[0];
            if (embed && fallbackImage) embed.image = { url: fallbackImage };
            const body = Buffer.from(JSON.stringify(payload));
            res = await post(url, { 'Content-Type': 'application/json' }, body);
            console.log(`[Event] Message Discord « ${eventType} » envoyé avec l'image en lien ${fallbackImage} (statut ${res.status})`);
        }
        if (res.status !== 200 && res.status !== 204) console.log(`[Event] Discord a refusé le message : ${String(res.body).slice(0, 300)}`);
    })();
});
})();
