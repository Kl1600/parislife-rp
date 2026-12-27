import { Gem, ShoppingBag, Landmark, Pill, KeyRound, Ship, Car } from "lucide-react";

interface Mission {
  id: string;
  label: string;
  points: number;
  category: "Braquage" | "Trafic" | "GoFast";
  icon: typeof Gem;
  color: string;
}

// Reprend Config.PointsCollect de config.lua
const missions: Mission[] = [
  { id: "config_bijouterie", label: "Braquage de bijouterie", points: 50, category: "Braquage", icon: Gem, color: "text-neon-orange" },
  { id: "braquage_fleeca", label: "Braquage Fleeca", points: 50, category: "Braquage", icon: Landmark, color: "text-neon-orange" },
  { id: "braquage_superette", label: "Braquage LTD", points: 5, category: "Braquage", icon: ShoppingBag, color: "text-neon-orange" },
  { id: "braquage_atm", label: "Braquage ATM", points: 5, category: "Braquage", icon: Landmark, color: "text-neon-orange" },
  { id: "vente_drogue", label: "Vente de drogue", points: 2, category: "Trafic", icon: Pill, color: "text-neon-purple" },
  { id: "cambriolage", label: "Cambriolage", points: 3, category: "Trafic", icon: KeyRound, color: "text-neon-cyan" },
  { id: "gofast_bateau", label: "Go Fast Bateau", points: 10, category: "GoFast", icon: Ship, color: "text-primary" },
  { id: "gofast_voiture", label: "Go Fast Voiture", points: 5, category: "GoFast", icon: Car, color: "text-primary" },
];

const categories: Mission["category"][] = ["Braquage", "Trafic", "GoFast"];

const categoryBadge: Record<Mission["category"], string> = {
  Braquage: "bg-neon-orange/15 text-neon-orange border-neon-orange/30",
  Trafic: "bg-neon-purple/15 text-neon-purple border-neon-purple/30",
  GoFast: "bg-primary/15 text-primary border-primary/30",
};

export const MissionsManager = () => {
  return (
    <div className="space-y-8 max-w-4xl mx-auto">
      <div className="text-center mb-2">
        <p className="text-sm text-muted-foreground">
          Toutes les activités illégales disponibles en ville et les points qu'elles rapportent à votre groupe ou cité.
        </p>
      </div>

      {categories.map(category => {
        const items = missions.filter(m => m.category === category);
        return (
          <div key={category}>
            <div className="mb-3 flex items-center gap-2">
              <div className="text-[11px] font-semibold uppercase tracking-[0.1em] text-muted-foreground">
                {category}
              </div>
              <div className="h-px flex-1 bg-border" />
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
              {items.map(mission => {
                const Icon = mission.icon;
                return (
                  <div
                    key={mission.id}
                    className="relative overflow-hidden rounded-lg border border-border bg-card/80 p-4 flex items-center gap-3 hover:border-primary/30 hover:shadow-[var(--shadow-card)] transition-all"
                  >
                    <Icon
                      className={`absolute -right-4 -bottom-4 w-24 h-24 rotate-[-12deg] pointer-events-none ${mission.color}`}
                      style={{ opacity: 0.08 }}
                    />
                    <span className="relative z-10 w-11 h-11 rounded-lg bg-secondary/60 border border-border/60 flex items-center justify-center shrink-0">
                      <Icon className={`w-5 h-5 ${mission.color}`} />
                    </span>
                    <div className="relative z-10 flex-1 min-w-0">
                      <div className="font-semibold text-sm truncate">{mission.label}</div>
                      <span className={`inline-block text-[9px] mt-1 px-1.5 py-0.5 rounded border ${categoryBadge[mission.category]}`}>
                        {mission.category}
                      </span>
                    </div>
                    <div className="relative z-10 text-right shrink-0">
                      <div className="font-mono font-bold text-score-color">+{mission.points}</div>
                      <div className="text-[8.5px] uppercase text-muted-foreground tracking-wide">points</div>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        );
      })}
    </div>
  );
};
