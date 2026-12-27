let currentIndex = 0;
let lastActiveIndex = null;

function parseGTAColors(text) {
    text = String(text || '');
    return text
        .replace(/~r~/g, '<span class="gta-r">')
        .replace(/~g~/g, '<span class="gta-g">')
        .replace(/~b~/g, '<span class="gta-b">')
        .replace(/~y~/g, '<span class="gta-y">')
        .replace(/~o~/g, '<span class="gta-o">')
        .replace(/~p~/g, '<span class="gta-p">')
        .replace(/~w~/g, '<span class="gta-w">')
        .replace(/~s~/g, '</span>')
        .replace(/~u~/g, '<span class="gta-u">')
        .replace(/~h~/g, '<span class="gta-h">');
}

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === "showMenu") {
        document.getElementById('menu').style.display = "block";
        document.getElementById('menu-header').innerHTML = parseGTAColors(data.menu.title);
        document.querySelector('#menu-subbar span:first-child').innerHTML = parseGTAColors(data.menu.subtitle);

        const list = document.getElementById('menu-elements');
        list.innerHTML = '';

        let visualIndex = 0;

        data.menu.elements.forEach((element) => {
            const li = document.createElement('li');

            if (element.separator) {
                li.classList.add("separator");
                li.style.textAlign = element.align || 'center';
                li.innerHTML = parseGTAColors(element.text);
                list.appendChild(li);
                return;
            }

            li.classList.add("menu-item");
            li.dataset.index = (++visualIndex);

            const left = document.createElement('span');
            left.className = "left";
            left.innerHTML = parseGTAColors(element.title);

            const right = document.createElement('span');
            right.className = "right";

            const enabled = element.enabled !== false;

            if (!enabled) {
                right.innerHTML = '<i class="fa-solid fa-lock"></i>';
                li.classList.add("disabled");
            } else if (element.options?.RightLabel === ">>>") {
                right.innerHTML = `
                    <span class="chevrons">
                        <i class="fa-solid fa-chevron-right"></i>
                        <i class="fa-solid fa-chevron-right"></i>
                        <i class="fa-solid fa-chevron-right"></i>
                    </span>`;
            } else if (element.options?.Checkbox !== undefined) {
                right.innerHTML = `<div class="checkbox ${element.options.Checkbox ? 'checked' : ''}">
                    ${element.options.Checkbox ? '<i class="fa-solid fa-check"></i>' : ''}
                </div>`;
            } else if (element.options?.SlideValue !== undefined) {
                right.innerHTML = `
                    <div class="slider-container">
                        <div class="slider-bar">
                            <div class="slider-thumb" style="left: ${element.options.SlideValue}%;"></div>
                        </div>
                    </div>
                `;
            } else if (element.options?.RightLabel) {
                right.innerHTML = parseGTAColors(element.options.RightLabel);
            }

            li.appendChild(left);
            li.appendChild(right);

            if (visualIndex === 1) li.classList.add("selected");

            list.appendChild(li);
        });

        currentIndex = 1;
        lastActiveIndex = null;
        document.getElementById('menu-pagination').innerText = `${currentIndex}/${visualIndex}`;
    }

    if (data.action === "setImage") {
        document.getElementById('rui-image').src = data.url;
        document.getElementById('rui-image').style.display = "block";
    }

    if (data.action === "clearImage") {
        document.getElementById('rui-image').style.display = "none";
    }

    if (data.action === "openLink") {
        if (typeof data.url === "string" && data.url.startsWith("http")) {
            window.invokeNative("openUrl", data.url);
        }
    }

    if (data.action === "hideMenu") {
        document.getElementById('menu').style.display = "none";
    }

    if (data.action === "updateSelection") {
    const items = document.querySelectorAll('#menu-elements .menu-item');

    items.forEach((li, idx) => {
        li.classList.toggle("selected", idx + 1 === data.index);
    });

    document.getElementById('menu-pagination').innerText = `${data.index}/${items.length}`;

    
    const selectedItem = document.querySelector('#menu-elements li.selected');
    if (selectedItem) {
        selectedItem.scrollIntoView({
            block: "nearest",   
            behavior: "smooth"  
        });
    }

    if (data.description) {
        document.getElementById('menu-description').style.display = "block";
        document.getElementById('menu-description').innerHTML = parseGTAColors(data.description);
    } else {
        document.getElementById('menu-description').style.display = "none";
    }

    if (lastActiveIndex !== data.index) {
        lastActiveIndex = data.index;
        fetch(`https://${GetParentResourceName()}/onActive`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ index: data.index })
        });
    }
}


    if (data.action === "updateSlide") {
        const items = document.querySelectorAll('#menu-elements .menu-item');
        const target = items[data.index - 1];
        if (target) {
            const thumb = target.querySelector('.slider-thumb');
            if (thumb) {
                thumb.style.left = `${data.value}%`;
            }
        }
    }

    if (data.action === "updateRightLabel") {
        const items = document.querySelectorAll('#menu-elements .menu-item');
        const target = items[data.index - 1];
        if (target) {
            const right = target.querySelector('.right');
            if (right) {
                const label = data.label;
                if (label === ">>>") {
                    right.innerHTML = '<i class="fa-solid fa-chevron-right"></i><i class="fa-solid fa-chevron-right"></i><i class="fa-solid fa-chevron-right"></i>';
                } else {
                    right.innerHTML = parseGTAColors(label);
                }
            }
        }
    }

    if (data.action === "updateCheckbox") {
        const items = document.querySelectorAll('#menu-elements .menu-item');
        const target = items[data.index - 1];
        if (target) {
            const right = target.querySelector('.right');
            if (right) {
                right.innerHTML = `<div class="checkbox ${data.checked ? 'checked' : ''}">
                    ${data.checked ? '<i class="fa-solid fa-check"></i>' : ''}
                </div>`;
            }
        }
    }

    if (data.action === "updateOpacity") {
        const styleId = "dynamic-opacity-style";
        let style = document.getElementById(styleId);
        if (!style) {
            style = document.createElement('style');
            style.id = styleId;
            document.head.appendChild(style);
        }

        const currentColor = document.body.dataset.libColor || "Parislife";
        document.body.dataset.libOpacity = data.value / 100;

        const colorMap = {
            "Parislife": "rgba(16, 38, 104, OPACITY)",
            "Rouge": "rgba(125, 0, 0, OPACITY)",
            "Vert": "rgba(0, 125, 0, OPACITY)",
            "Bleu": "rgba(0, 75, 125, OPACITY)",
            "Orange": "rgba(255, 140, 0, OPACITY)",
            "Jaune": "rgba(170, 133, 51, OPACITY)",
            "Rose": "rgba(255, 0, 127, OPACITY)",
            "VertFonce": "rgba(0, 60, 0, OPACITY)",
            "Violet": "rgba(128, 0, 128, OPACITY)"
        };

        const color = colorMap[currentColor] || colorMap["Parislife"];
        const withOpacity = color.replace("OPACITY", data.value / 100);

        style.innerHTML = `
            #menu-elements li.selected {
                background: ${withOpacity} !important;
            }
        `;
    }

    if (data.action === "updateColor") {
        const colorMap = {
            "Parislife": {
                main: "rgba(15, 36, 99, 0.4)",
                hover: "rgba(47, 86, 214, 0.2)",
                selected: "rgba(16, 38, 104, 1)"
            },
            "Rouge": {
                main: "rgba(100, 0, 0, 0.4)",
                hover: "rgba(255, 0, 0, 0.2)",
                selected: "rgba(125, 0, 0, 1)"
            },
            "Vert": {
                main: "rgba(0, 100, 0, 0.4)",
                hover: "rgba(0, 255, 0, 0.2)",
                selected: "rgba(0, 125, 0, 1)"
            },
            "Bleu": {
                main: "rgba(0, 0, 100, 0.4)",
                hover: "rgba(0, 150, 255, 0.2)",
                selected: "rgba(0, 75, 125, 1)"
            },
            "Orange": {
                main: "rgba(255, 140, 0, 0.4)",
                hover: "rgba(255, 165, 0, 0.2)",
                selected: "rgba(255, 140, 0, 1)"
            },
            "Jaune": {
                main: "rgba(170, 133, 51, 0.4)",
                hover: "rgba(170, 133, 51, 0.2)",
                selected: "rgba(170, 133, 51, 1)"
            },
            "Rose": {
                main: "rgba(255, 0, 127, 0.4)",
                hover: "rgba(255, 105, 180, 0.2)",
                selected: "rgba(255, 0, 127, 1)"
            },
            "VertFonce": {
                main: "rgba(0, 60, 0, 0.4)",
                hover: "rgba(0, 100, 0, 0.2)",
                selected: "rgba(0, 60, 0, 1)"
            },
            "Violet": {
                main: "rgba(128, 0, 128, 0.4)",
                hover: "rgba(186, 85, 211, 0.2)",
                selected: "rgba(128, 0, 128, 1)"
            }
        };

        const selected = colorMap[data.color] || colorMap["Parislife"];
        document.body.dataset.libColor = data.color;

        document.getElementById('menu-header').style.background =
            `linear-gradient(to top, ${selected.main}, rgba(0, 0, 0, 0.5))`;

        const styleId = "dynamic-color-style";
        let style = document.getElementById(styleId);
        if (!style) {
            style = document.createElement('style');
            style.id = styleId;
            document.head.appendChild(style);
        }

        style.innerHTML = `
            .menu-item:hover:not(.disabled):not(.separator) {
                background-color: ${selected.hover} !important;
            }
            #menu-elements li.selected {
                background: ${selected.selected} !important;
            }
        `;

        const opacityStyleId = "dynamic-opacity-style";
        let opacityStyle = document.getElementById(opacityStyleId);
        if (!opacityStyle) {
            opacityStyle = document.createElement('style');
            opacityStyle.id = opacityStyleId;
            document.head.appendChild(opacityStyle);
        }

        const currentOpacity = document.body.dataset.libOpacity || "1";
        const colorName = document.body.dataset.libColor || "Parislife";
        const baseColor = colorMap[colorName]?.selected || colorMap["Parislife"].selected;
        const withOpacity = baseColor.replace(/[\d.]+\)$/g, `${currentOpacity})`);

        opacityStyle.innerHTML = `
            #menu-elements li.selected {
                background: ${withOpacity} !important;
            }
        `;
    }
});
