// CONFIGURATION SONS:

var maxSong = 21;

// CONFIGURATION SONS

var lastPlayed = 0; 
var pedSounds = {}; 

var isSoundPlaying = false; 

window.addEventListener('message', function(event) {
    var data = event.data;

    if (data.action === "playsound") {
        if (!pedSounds[data.pedId] || pedSounds[data.pedId].distance !== data.distance) {
            playSound(data.gender, data.distance, data.pedId);
        }
    }
});

var ignoredPeds = {}; 

function playSound(gender, distance, pedId) {
    var pedIdStr = pedId.toString(); 

    if (!pedSounds[pedIdStr]) {

        if (ignoredPeds[pedIdStr]) {
            return; 
        }

        if (isSoundPlaying) {
            ignoredPeds[pedIdStr] = true;
            return;
        }

        var filePrefix = gender === "homme" ? "homme_" : "femme_";
        var fileNumber = Math.floor(Math.random() * maxSong) + 1;
        var audio = new Audio('audios/' + filePrefix + fileNumber + '.mp3');

        audio.volume = calculateVolume(distance);
        audio.onended = function() {
            isSoundPlaying = false;
        };

        pedSounds[pedIdStr] = { audio: audio, distance: distance, played: true };
        isSoundPlaying = true; 
        audio.play();
    } else {
        if (pedSounds[pedIdStr].distance !== distance) {
            var newVolume = calculateVolume(distance);
            pedSounds[pedIdStr].audio.volume = newVolume;
        }
    }
}

function calculateVolume(distance) {
    var maxDistance = 6; 

    if (distance >= maxDistance) {
        return 0; 
    } else {
        var volume = 1 - (Math.pow(distance / maxDistance, 2));
        return Math.max(0.0, volume) * 0.2;
    }
}