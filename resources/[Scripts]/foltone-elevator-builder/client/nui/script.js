$(function () {
    $("#container").hide();
    window.addEventListener('message', function(event) {
        if (event.data.action === "open") {
            $("#container").show();
            var html = "";
            var html2 = "";
            var numAsc = event.data.number;
            for (var i = 0; i < event.data.list.length; i++) {
                html += `<a class="btn" onClick="buttonselect(${numAsc}, ${event.data.list[i].idEtage})"><p>${event.data.list[i].name}</p></a>`;
            }

            if (event.data.etage === '1' || event.data.etage === '2' || event.data.etage === '3' || event.data.etage === '4' || event.data.etage === '5' || event.data.etage === '6' || event.data.etage === '7' || event.data.etage === '8' || event.data.etage === '9' || event.data.etage === 1 || event.data.etage === 2 || event.data.etage === 3 || event.data.etage === 4 || event.data.etage === 5 || event.data.etage === 6 || event.data.etage === 7 || event.data.etage === 8 || event.data.etage === 9) {
                html2 += `<h1 class="back">88</h1><h1 class="remplace">0${event.data.etage}</h1>`;
            } else {
                html2 += `<h1 class="back">88</h1><h1 class="remplace">${event.data.etage}</h1>`;
            }
            $('#etages').html(html);
            $('#affichage').html(html2);
        } else if (event.data.action === "close") {
            $("#container").hide();
        }
    });

    document.onkeyup = function (data) { // pess esc to close
        if (data.which == 27) {
            $.post('https://foltone-elevator-builder/exit', JSON.stringify({}));
            return
        }
    };
})

function buttonselect(numAsc, etage) {
    $.post(`https://foltone-elevator-builder/toto`, JSON.stringify({
        numAsc: numAsc,
        etage: etage
    }));
}
