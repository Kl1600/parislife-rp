import { Trophy, Map, Pill, Landmark, KeyRound, Bomb, Car, ArrowRight, Skull } from "lucide-react";
import { CityBackdrop } from "./CityBackdrop";
import { availableTerritories } from "./TerritoriesManager";

interface GroupData {
  id: number;
  name: string;
  rank: number;
  totalScore: number;
  activities: {
    drug: number;
    atm: number;
    burglary: number;
    heist: number;
    gofast: number;
  };
  leader: string;
  territories: string[];
}

interface HomeOverviewProps {
  groups: GroupData[];
  totalTerritorySlots: number;
  onNavigate: (tab: "ranking" | "territories" | "missions") => void;
}

export const HomeOverview = ({ groups, totalTerritorySlots, onNavigate }: HomeOverviewProps) => {
  const leader = groups[0] ?? null;

  const totals = groups.reduce(
    (acc, g) => {
      acc.drug += g.activities.drug;
      acc.atm += g.activities.atm;
      acc.burglary += g.activities.burglary;
      acc.heist += g.activities.heist;
      acc.gofast += g.activities.gofast;
      acc.score += g.totalScore;
      return acc;
    },
    { drug: 0, atm: 0, burglary: 0, heist: 0, gofast: 0, score: 0 }
  );

  const controlledCount = groups.reduce((sum, g) => sum + g.territories.length, 0);
  const freeCount = Math.max(totalTerritorySlots - controlledCount, 0);

  const controlledIds = new Set(groups.flatMap(g => g.territories));
  const freeZones = availableTerritories.filter(t => !controlledIds.has(t.id));

  const activityCards = [
    { label: "Drogue", value: totals.drug, icon: Pill, color: "text-neon-purple" },
    { label: "ATM", value: totals.atm, icon: Landmark, color: "text-neon-orange" },
    { label: "Cambriolage", value: totals.burglary, icon: KeyRound, color: "text-neon-cyan" },
    { label: "Braquage", value: totals.heist, icon: Bomb, color: "text-destructive" },
    { label: "Gofast", value: totals.gofast, icon: Car, color: "text-primary" },
  ];

  return (
    <div className="max-w-4xl mx-auto">
      <div className="relative overflow-hidden rounded-xl border border-border mb-10 py-10 px-4 text-center bg-gradient-to-b from-card/60 to-card/20">
        <CityBackdrop seed="menu-illegal-accueil" opacity={0.5} heightPx={110} />
        <div className="absolute inset-x-0 top-0 h-8 bg-gradient-to-b from-background/60 to-transparent pointer-events-none" />
        <div className="relative z-10">
          <Skull className="w-10 h-10 mx-auto mb-3 text-[hsl(var(--tier-gold))]" />
          <h2 className="text-2xl font-bold mb-2 drop-shadow-[0_1px_4px_rgba(0,0,0,0.7)]">Bienvenue dans le Menu Illégal</h2>
          <p className="text-sm text-muted-foreground max-w-md mx-auto">
            Suivez le classement des cités/groupes, gérez vos revendications
            et gardez un œil sur les activités criminelles de la ville.
          </p>
        </div>
      </div>

      {/* Stats clés */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-10">
        <div className="rounded-lg border border-border bg-card/80 p-4 text-center">
          <div className="font-mono text-xl font-bold">{groups.length}</div>
          <div className="text-[10px] uppercase tracking-wide text-muted-foreground mt-1">Groupes actifs</div>
        </div>
        <div className="rounded-lg border border-border bg-card/80 p-4 text-center">
          <div className="font-mono text-xl font-bold text-primary">{controlledCount}</div>
          <div className="text-[10px] uppercase tracking-wide text-muted-foreground mt-1">Revendications prises</div>
        </div>
        <div className="rounded-lg border border-border bg-card/80 p-4 text-center">
          <div className="font-mono text-xl font-bold text-muted-foreground">{freeCount}</div>
          <div className="text-[10px] uppercase tracking-wide text-muted-foreground mt-1">Revendications libres</div>
        </div>
        <div className="rounded-lg border border-border bg-card/80 p-4 text-center">
          <div className="font-mono text-xl font-bold text-score-color">{totals.score.toLocaleString("fr-FR")}</div>
          <div className="text-[10px] uppercase tracking-wide text-muted-foreground mt-1">Points cumulés</div>
        </div>
      </div>

      {/* En tête du classement */}
      {leader && (
        <button
          onClick={() => onNavigate("ranking")}
          className="w-full text-left rounded-xl border border-[hsl(var(--tier-gold))]/40 bg-gradient-to-r from-[hsl(var(--tier-gold))]/10 to-transparent p-5 mb-10 flex items-center gap-4 hover:from-[hsl(var(--tier-gold))]/16 transition-colors group"
        >
          <div className="text-4xl">
            <Skull
              className="w-9 h-9 text-[hsl(var(--tier-gold))]"
              style={{ filter: "drop-shadow(0 0 10px rgba(220,38,38,0.55))" }}
            />
          </div>
          <div className="flex-1 min-w-0">
            <div className="text-[10px] uppercase tracking-wide text-muted-foreground mb-0.5">Actuellement en tête</div>
            <div className="text-lg font-bold text-[hsl(var(--tier-gold))] truncate">{leader.name}</div>
          </div>
          <div className="text-right">
            <div className="font-mono text-xl font-bold text-[hsl(var(--tier-gold))]">
              {leader.totalScore.toLocaleString("fr-FR")}
            </div>
            <div className="text-[9px] uppercase text-muted-foreground">points</div>
          </div>
          <ArrowRight className="w-4 h-4 text-muted-foreground group-hover:translate-x-1 transition-transform shrink-0" />
        </button>
      )}

      {/* Zones libres */}
      {freeZones.length > 0 && (
        <>
          <div className="mb-4 flex items-center justify-between">
            <div className="text-[11px] font-semibold uppercase tracking-[0.1em] text-muted-foreground">
              Revendications libres
            </div>
            <span className="text-[10px] font-mono text-neon-cyan">{freeZones.length} disponible{freeZones.length !== 1 ? "s" : ""}</span>
          </div>
          <button
            onClick={() => onNavigate("territories")}
            className="w-full mb-10 rounded-xl border border-border bg-card/80 p-4 hover:border-primary/30 transition-colors text-left"
          >
            <div className="flex flex-wrap gap-2">
              {freeZones.map(zone => {
                const Icon = zone.icon;
                return (
                  <span
                    key={zone.id}
                    className="flex items-center gap-1.5 text-xs bg-secondary/50 border border-border/60 rounded-full px-3 py-1.5"
                  >
                    <Icon className="w-3.5 h-3.5 text-neon-cyan" />
                    {zone.name}
                  </span>
                );
              })}
            </div>
          </button>
        </>
      )}

      {/* Activités de la ville */}
      <div className="mb-4 text-[11px] font-semibold uppercase tracking-[0.1em] text-muted-foreground">
        Activités de la ville
      </div>
      <div className="grid grid-cols-2 md:grid-cols-5 gap-3 mb-10">
        {activityCards.map(({ label, value, icon: Icon, color }) => (
          <div key={label} className="rounded-lg border border-border bg-card/80 p-4 text-center">
            <Icon className={`w-5 h-5 mx-auto mb-2 ${color}`} />
            <div className={`font-mono text-lg font-bold ${color}`}>{value}</div>
            <div className="text-[9px] uppercase tracking-wide text-muted-foreground mt-1">{label}</div>
          </div>
        ))}
      </div>

      {/* Accès rapide */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <button
          onClick={() => onNavigate("ranking")}
          className="rounded-xl border border-border bg-card/80 p-5 text-left hover:border-primary/40 hover:bg-secondary/30 transition-colors flex items-center gap-4 group"
        >
          <span className="w-11 h-11 rounded-lg bg-primary/15 flex items-center justify-center shrink-0">
            <Trophy className="w-5 h-5 text-primary" />
          </span>
          <div className="flex-1">
            <div className="font-semibold">Classement</div>
            <div className="text-xs text-muted-foreground">Voir qui domine les rues</div>
          </div>
          <ArrowRight className="w-4 h-4 text-muted-foreground group-hover:translate-x-1 transition-transform" />
        </button>

        <button
          onClick={() => onNavigate("territories")}
          className="rounded-xl border border-border bg-card/80 p-5 text-left hover:border-primary/40 hover:bg-secondary/30 transition-colors flex items-center gap-4 group"
        >
          <span className="w-11 h-11 rounded-lg bg-primary/15 flex items-center justify-center shrink-0">
            <Map className="w-5 h-5 text-primary" />
          </span>
          <div className="flex-1">
            <div className="font-semibold">Revendications</div>
            <div className="text-xs text-muted-foreground">Attaquer ou consulter les revendications</div>
          </div>
          <ArrowRight className="w-4 h-4 text-muted-foreground group-hover:translate-x-1 transition-transform" />
        </button>

        <button
          onClick={() => onNavigate("missions")}
          className="rounded-xl border border-border bg-card/80 p-5 text-left hover:border-primary/40 hover:bg-secondary/30 transition-colors flex items-center gap-4 group"
        >
          <span className="w-11 h-11 rounded-lg bg-primary/15 flex items-center justify-center shrink-0">
            <Bomb className="w-5 h-5 text-primary" />
          </span>
          <div className="flex-1">
            <div className="font-semibold">Missions</div>
            <div className="text-xs text-muted-foreground">Toutes les activités illégales</div>
          </div>
          <ArrowRight className="w-4 h-4 text-muted-foreground group-hover:translate-x-1 transition-transform" />
        </button>
      </div>
    </div>
  );
};
