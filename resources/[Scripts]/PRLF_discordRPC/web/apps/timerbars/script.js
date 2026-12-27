function renderTimerBar(timerBar) {
    switch (timerBar.type) {
        case 'text': {
            var titleColor = timerBar.titleColor || 'white';
            var valueColor = timerBar.valueColor || 'white';
            return `
                <div class="timerbar">
                    <div class="timerbar-title" style="color: ${titleColor};">${timerBar.title}</div>
                    <div class="timerbar-value-text" style="color: ${valueColor};">${timerBar.value}</div>
                </div>
            `;
        }
        case 'checkpoints': {
            var checkpoints = timerBar.checkpoints || [];
            var dotsHtml = '';
            for (var i = 0; i < checkpoints.length; i++) {
                var stateClass = checkpoints[i].active ? 'active' : 'inactive';
                dotsHtml += '<div class="timerbar-checkpoint ' + stateClass + '"></div>';
            }
            return `
                <div class="timerbar">
                    <div class="timerbar-title">${timerBar.title}</div>
                    <div class="timerbar-checkpoints">${dotsHtml}</div>
                </div>
            `;
        }
        case 'progress': {
            var progress = Math.min(100, Math.max(0, timerBar.value || 0));
            return `
                <div class="timerbar">
                    <div class="timerbar-title">${timerBar.title}</div>
                    <div class="timerbar-progress-container">
                        <div class="timerbar-progress-bar" style="width: ${progress}%;"></div>
                    </div>
                </div>
            `;
        }
        default: {
            return `
                <div class="timerbar">
                    <div class="timerbar-title">${timerBar.title}</div>
                    <div class="timerbar-value-text">${timerBar.value || ''}</div>
                </div>
            `;
        }
    }
}

window.addEventListener('message', function (event) {
    var data = event.data;
    switch (data.action) {
        case 'openTimer':
            var $container = $('.main-timerbars');
            if ($container.find('.timerbars-list').length === 0) {
                $container.append('<div class="timerbars-list"></div>');
            }
            $container.fadeIn(285);
            break;

        case 'close':
            $('.main-timerbars').fadeOut(285);
            break;

        case 'updateTimer':
            var timerBars = data.timerBars;
            var $list = $('.timerbars-list');
            $list.empty();
            for (const timerBar of timerBars) {
                $list.append(`<div id="tb-${timerBar.id}">${renderTimerBar(timerBar)}</div>`);
            }
            break;

        case 'settimerbar':
            var timerBar = data.timerBar;
            var $existing = $(`#tb-${timerBar.id}`);
            if ($existing.length === 0) {
                $('.timerbars-list').append(`<div id="tb-${timerBar.id}">${renderTimerBar(timerBar)}</div>`);
            } else {
                $existing.html(renderTimerBar(timerBar));
            }
            break;

        case 'removetimerbar':
            $(`#tb-${data.timerBar.id}`).remove();
            if ($('.timerbars-list').children().length === 0) {
                $('.main-timerbars').fadeOut(285);
            }
            break;
    }
});