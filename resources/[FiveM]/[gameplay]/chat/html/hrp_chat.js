window.addEventListener("message", function (event) {
  if (event.data.type === "hrpMessage") {
    const container = document.getElementById("hrp-chat");

    if (!container) {
      console.warn("HRP container introuvable !");
      return;
    }

    const msg = document.createElement("div");
    msg.className = "hrp-message";
    msg.textContent = `[HRP] ${event.data.name}: ${event.data.message}`;
    container.appendChild(msg);
    container.scrollTop = container.scrollHeight;
  }
});

window.addEventListener("message", function (event) {
    const data = event.data;
    if (data.type === "hrpStatus") {
        const indicator = document.getElementById("hrp-indicator");
        if (!indicator) return;
        if (data.enabled) {
            indicator.textContent = "HRP: ON";
            indicator.classList.remove("disabled");
        } else {
            indicator.textContent = "HRP: OFF";
            indicator.classList.add("disabled");
        }
    }
});