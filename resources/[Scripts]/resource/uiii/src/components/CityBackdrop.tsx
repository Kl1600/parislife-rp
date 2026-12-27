// Fond procédural généré à partir d'une seed (ex: l'id du groupe), avec 3 variantes :
// - "cite"    : barres HLM façon photo de référence (ciel couvert, 2 tours, linge coloré)
// - "groupe"  : ambiance couloir de tribunal (colonnes en pierre, flashs de presse) —
//               volontairement abstrait, aucune personne représentée (photo de presse
//               = droits d'auteur + individus reconnaissables, on ne reproduit pas)
// - "default" : skyline générique simple, pour les noms sans préfixe
//
// Même groupe = toujours le même rendu, sans images externes.

interface CityBackdropProps {
  seed: string | number;
  opacity?: number;
  heightPx?: number;
  className?: string;
  variant?: "cite" | "groupe" | "default";
}

function hashSeed(input: string): number {
  let h = 0;
  for (let i = 0; i < input.length; i++) {
    h = (h << 5) - h + input.charCodeAt(i);
    h |= 0;
  }
  return Math.abs(h);
}

function mulberry32(seed: number) {
  let a = seed;
  return function () {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function buildTower(
  rand: () => number,
  x: number,
  w: number,
  h: number,
  viewHeight: number,
  tint: number,
  lightness: number,
  accentChance: number
) {
  const winW = 1.6;
  const winH = 2;
  const gapX = 1.1;
  const gapY = 1.3;
  const marginX = 1.4;
  const marginTop = 2.5;
  const cols = Math.max(2, Math.floor((w - marginX * 2) / (winW + gapX)));
  const rows = Math.max(3, Math.floor((h - marginTop) / (winH + gapY)));
  const windows: JSX.Element[] = [];
  const accentColors = ["hsl(20 75% 52%)", "hsl(0 65% 48%)", "hsl(205 65% 50%)"];

  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const wx = x + marginX + c * (winW + gapX);
      const wy = viewHeight - h + marginTop + r * (winH + gapY);
      const roll = rand();
      const lit = roll < 0.1;
      const accent = !lit && roll > 0.94 && rand() < accentChance;
      windows.push(
        <rect
          key={`${r}-${c}`}
          x={wx}
          y={wy}
          width={winW}
          height={winH}
          fill={accent ? accentColors[Math.floor(rand() * accentColors.length)] : lit ? "hsl(38 70% 65%)" : "hsl(220 10% 8%)"}
          opacity={accent ? 0.5 : lit ? 0.55 : 0.4}
        />
      );
    }
  }

  return (
    <g key={x}>
      <rect x={x} y={viewHeight - h} width={w} height={h} fill={`hsl(${tint} 10% ${lightness}%)`} />
      {windows}
    </g>
  );
}

function buildColumn(x: number, w: number, h: number, viewHeight: number, hue: number, lightness: number) {
  return (
    <g key={x}>
      <rect x={x} y={viewHeight - h} width={w} height={h} rx={w * 0.12} fill={`hsl(${hue} 10% ${lightness}%)`} />
      <rect
        x={x - w * 0.15}
        y={viewHeight - h - 1.4}
        width={w * 1.3}
        height={1.8}
        rx={0.7}
        fill={`hsl(${hue} 8% ${lightness + 9}%)`}
      />
    </g>
  );
}

export const CityBackdrop = ({ seed, opacity = 0.22, heightPx, className = "", variant = "default" }: CityBackdropProps) => {
  const hashed = hashSeed(String(seed));
  const rand = mulberry32(hashed);
  const viewHeight = 68;
  const gradId = `city-grad-${hashed}`;

  if (variant === "cite") {
    // Deux tours façon photo de référence : une grande au premier plan,
    // une plus petite et plus pâle en retrait (effet de profondeur/brume).
    const baseLightness = 22 + rand() * 8;
    const tint = 205 + rand() * 30; // bleu-gris froid, style béton
    const backW = 14 + rand() * 4;
    const backH = 34 + rand() * 10;
    const frontW = 24 + rand() * 6;
    const frontH = 52 + rand() * 12;
    const gap = 6 + rand() * 4;
    const totalWidth = backW + gap + frontW + 6;

    return (
      <svg
        className={`absolute inset-x-0 bottom-0 w-full pointer-events-none select-none ${className}`}
        viewBox={`0 0 ${totalWidth} ${viewHeight}`}
        preserveAspectRatio="xMidYMax slice"
        style={{ opacity, height: heightPx ? `${heightPx}px` : undefined }}
        aria-hidden="true"
      >
        <defs>
          <linearGradient id={gradId} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={`hsl(${tint} 18% 42%)`} stopOpacity="0.55" />
            <stop offset="100%" stopColor={`hsl(${tint} 12% 18%)`} stopOpacity="0" />
          </linearGradient>
        </defs>

        {/* Ciel couvert */}
        <rect x={0} y={0} width={totalWidth} height={viewHeight * 0.62} fill={`url(#${gradId})`} />

        {/* Tour en retrait (plus pâle = effet de brume/distance) */}
        {buildTower(rand, 0, backW, backH, viewHeight, tint, baseLightness + 10, 0.15)}

        {/* Tour au premier plan */}
        {buildTower(rand, backW + gap, frontW, frontH, viewHeight, tint, baseLightness, 0.35)}

        {/* Rue en bas avec quelques voitures */}
        <rect x={0} y={viewHeight - 3} width={totalWidth} height={3} fill={`hsl(${tint} 8% 10%)`} opacity={0.6} />
        {[0.08, 0.22, 0.38].map((p, i) => (
          <rect
            key={i}
            x={totalWidth * p}
            y={viewHeight - 2.6}
            width={4.2}
            height={1.8}
            rx={0.4}
            fill={`hsl(${210 + rand() * 40} 15% ${15 + rand() * 10}%)`}
            opacity={0.55}
          />
        ))}
      </svg>
    );
  }

  if (variant === "groupe") {
    // Ambiance "couloir de tribunal" : colonnes en pierre chaude, halo de lumière
    // en hauteur, quelques flashs d'appareil photo — tout reste abstrait,
    // aucune silhouette humaine représentée.
    const hue = 32 + rand() * 12; // pierre/beige chaud
    const baseLightness = 26 + rand() * 6;

    const columnCount = 4;
    let x = 4;
    const columns: { x: number; w: number; h: number }[] = [];
    for (let i = 0; i < columnCount; i++) {
      const w = 5 + rand() * 2.5;
      const h = 38 + rand() * 18;
      columns.push({ x, w, h });
      x += w + 7 + rand() * 5;
    }
    const totalWidth = x + 4;

    const flashes = Array.from({ length: 5 }).map((_, i) => ({
      cx: rand() * totalWidth,
      cy: viewHeight * 0.2 + rand() * viewHeight * 0.35,
      r: 0.7 + rand() * 0.7,
      o: 0.12 + rand() * 0.16,
    }));

    return (
      <svg
        className={`absolute inset-x-0 bottom-0 w-full pointer-events-none select-none ${className}`}
        viewBox={`0 0 ${totalWidth} ${viewHeight}`}
        preserveAspectRatio="xMidYMax slice"
        style={{ opacity, height: heightPx ? `${heightPx}px` : undefined }}
        aria-hidden="true"
      >
        <defs>
          <radialGradient id={gradId} cx="50%" cy="0%" r="75%">
            <stop offset="0%" stopColor="hsl(42 55% 88%)" stopOpacity="0.32" />
            <stop offset="100%" stopColor="hsl(42 55% 88%)" stopOpacity="0" />
          </radialGradient>
        </defs>

        {/* Halo de lumière en hauteur */}
        <rect x={0} y={0} width={totalWidth} height={viewHeight} fill={`url(#${gradId})`} />

        {columns.map(c => buildColumn(c.x, c.w, c.h, viewHeight, hue, baseLightness))}

        {/* Flashs de presse */}
        {flashes.map((f, i) => (
          <circle key={i} cx={f.cx} cy={f.cy} r={f.r} fill="white" opacity={f.o} />
        ))}

        {/* Sol réfléchissant */}
        <rect x={0} y={viewHeight - 2.2} width={totalWidth} height={2.2} fill={`hsl(${hue} 8% 12%)`} opacity={0.55} />
      </svg>
    );
  }

  // Variante par défaut : skyline générique simple (noms sans préfixe [Cité]/[Groupe])
  const baseLightness = 22 + rand() * 8;
  const tint = 205 + rand() * 30;
  const towerCount = 4;
  let x = 0;
  const towers: { x: number; w: number; h: number; lightness: number }[] = [];
  for (let i = 0; i < towerCount; i++) {
    const w = 16 + rand() * 8;
    const h = 30 + rand() * 34;
    towers.push({ x, w, h, lightness: baseLightness + (rand() - 0.5) * 6 });
    x += w + 2 + rand() * 3;
  }
  const totalWidth = x;

  return (
    <svg
      className={`absolute inset-x-0 bottom-0 w-full pointer-events-none select-none ${className}`}
      viewBox={`0 0 ${totalWidth} ${viewHeight}`}
      preserveAspectRatio="xMidYMax slice"
      style={{ opacity, height: heightPx ? `${heightPx}px` : undefined }}
      aria-hidden="true"
    >
      {towers.map(t => buildTower(rand, t.x, t.w, t.h, viewHeight, tint, t.lightness, 0))}
    </svg>
  );
};
