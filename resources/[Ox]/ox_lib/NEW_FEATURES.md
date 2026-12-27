# New Features: Taskbar & Timer



## Taskbar

Display a persistent task or notification on the screen with a title and optional description.

### Usage

```lua
-- Show the taskbar
lib.showTaskbar(title, description, position)
```

*   **title** (string): The main title text.
*   **description** (string, optional): Smaller description text below the title.
*   **position** (string, optional): One of `'top-center'`, `'bottom-center'`, `'left-center'`, `'right-center'`. Defaults to `'top-center'`.

```lua
-- Hide the taskbar
lib.hideTaskbar()
```

### Example

```lua
lib.showTaskbar('Heist in Progress', 'Locate the vault keycard', 'top-center')

-- later...
lib.hideTaskbar()
```

---

## Timer

Display a countdown or count-up timer on the screen.

### Usage

```lua
-- Show the timer
lib.showTimer(duration, title, type, position)
```

*   **duration** (number): Duration in milliseconds.
    *   If `type` is `'down'`, this is the total time to count down.
    *   If `type` is `'up'`, the timer starts from 0 (duration is generally unused but required by signature, pass 0).
*   **title** (string, optional): Label displayed above the timer.
*   **type** (string, optional): `'up'` (stopwatch) or `'down'` (countdown). Defaults to `'down'`.
*   **position** (string, optional): One of `'top-center'`, `'bottom-center'`, `'left-center'`, `'right-center'`. Defaults to `'right-center'`.

```lua
-- Hide the timer
lib.hideTimer()
```

### Example

```lua
-- 60 second countdown at the bottom
lib.showTimer(60000, 'Bomb Detonation', 'down', 'bottom-center')

-- Stopwatch starting from 0 on the right
lib.showTimer(0, 'Time Elapsed', 'up', 'right-center')

-- later...
lib.hideTimer()
```

---

## Paper

Display a stylized piece of paper with text.

### Usage

```lua
-- Show the paper
lib.showPaper(title, description)
```

*   **title** (string, optional): Text displayed above the paper (e.g., "NAME YOUR BATCH").
*   **description** (string, optional): Stylized text displayed inside the paper (e.g., "The Best Shirt").

```lua
-- Hide the paper
lib.hidePaper()
```

### Example

```lua
lib.showPaper('NAME YOUR BATCH', 'THE BEST SHIT')

-- later...
lib.hidePaper()
```

