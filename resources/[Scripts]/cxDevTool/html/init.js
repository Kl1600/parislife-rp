$(document).ready(function(){
  window.addEventListener('message', function(event) {
    if (!event.data) return;
    var text = null;
    if (event.data.action === 'copyClipboard' && event.data.text) {
      text = '' + event.data.text;
    } else if (event.data.tool) {
      text = '' + event.data.tool;
    }
    if (text) {
      window.invokeNative('clipboardCopy', text);
    }
  });
});