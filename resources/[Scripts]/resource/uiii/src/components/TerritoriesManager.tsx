import { useEffect, useState } from "react";
import { Badge } from "@/components/ui/badge";
import {
  MapPin, Users, Landmark, KeyRound, Clock, Navigation,
  Snowflake, FlaskConical, Leaf, Gem, CircleDot, Package, Crosshair, Target, Bomb,
} from "lucide-react";
import { useData } from "@/components/DataProvider";

// Liste finale — chaque item a sa propre icône distincte (pas juste une par catégorie)
export const availableTerritories = [
  { id: "coke_drugs", name: "Coke", type: "drogue" as const, icon: Snowflake },
  { id: "meth_drugs", name: "Meth", type: "drogue" as const, icon: FlaskConical },
  { id: "weed_drugs", name: "Weed", type: "drogue" as const, icon: Leaf },
  { id: "crack_drugs", name: "Crack", type: "drogue" as const, icon: Gem },

  { id: "bank_atm", name: "Boîter ATM", type: "atm" as const, icon: Landmark },
  { id: "rich_district", name: "Kit de crochetage", type: "cambriolage" as const, icon: KeyRound },

  { id: "ammo_pistolet", name: "Munitions Pistolet", type: "munitions" as const, icon: CircleDot },
  { id: "ammo_lourdes", name: "Munitions Lourdes", type: "munitions" as const, icon: Package },

  { id: "rev_pistolet", name: "Revendication Pistolet", type: "armes" as const, icon: Crosshair },
  { id: "rev_sns", name: "Revendication SNS", type: "armes" as const, icon: Target },
  { id: "rev_c4", name: "Revendication C4", type: "armes" as const, icon: Bomb },
];

type TerritoryType = "drogue" | "blanchiment" | "cambriolage" | "atm" | "gofast" | "munitions" | "armes";

// Catégories groupées par section d'affichage : les types qui n'ont qu'une
// seule zone chacun (blanchiment/atm/cambriolage) sont réunis dans une même
// section au lieu d'avoir chacun leur propre en-tête quasi vide.
// extraIds permet de rattacher un item précis à une section même s'il n'est
// pas du bon type (ex: rev_c4 est de type "armes" mais affiché dans Divers).
const sections: { label: string; types: TerritoryType[]; extraIds?: string[] }[] = [
  { label: "Drogue", types: ["drogue"] },
  { label: "Armes", types: ["armes"] },
  { label: "Munitions", types: ["munitions"] },
  { label: "Divers", types: ["blanchiment", "atm", "cambriolage"], extraIds: ["rev_c4"] },
];

function formatRemaining(totalSeconds: number): string {
  const d = Math.floor(totalSeconds / 86400);
  const h = Math.floor((totalSeconds % 86400) / 3600);
  const m = Math.floor((totalSeconds % 3600) / 60);
  const s = Math.floor(totalSeconds % 60);
  if (d > 0) return `${d}j ${h}h`;
  if (h > 0) return `${h}h ${String(m).padStart(2, "0")}m`;
  return `${String(m).padStart(2, "0")}m ${String(s).padStart(2, "0")}s`;
}

function useNowSeconds(): number {
  const [now, setNow] = useState(() => Math.floor(Date.now() / 1000));
  useEffect(() => {
    const id = setInterval(() => setNow(Math.floor(Date.now() / 1000)), 1000);
    return () => clearInterval(id);
  }, []);
  return now;
}

export const TerritoriesManager = () => {
  const { groups, requestAssignTerritory, dropTerritoryAsk, myGroupId, cooldowns, requestWaypoint } = useData();
  const [busy, setBusy] = useState(false);
  const now = useNowSeconds();

  const getTypeColor = (t: TerritoryType) =>
    t === "drogue" ? "bg-neon-purple/15 text-neon-purple border-neon-purple/30" :
      t === "blanchiment" ? "bg-neon-cyan/15 text-neon-cyan border-neon-cyan/30" :
        t === "cambriolage" ? "bg-neon-orange/15 text-neon-orange border-neon-orange/30" :
          t === "gofast" ? "bg-destructive/15 text-destructive border-destructive/30" :
            t === "munitions" ? "bg-red-500/15 text-red-400 border-red-500/30" :
              t === "armes" ? "bg-amber-500/15 text-amber-400 border-amber-500/30" :
                "bg-muted text-muted-foreground";

  const getTypeIcon = (t: TerritoryType) =>
    t === "drogue" ? "💊" : t === "blanchiment" ? "💸" : t === "cambriolage" ? "🔓" : t === "gofast" ? "🏎️" : t === "munitions" ? "🔫" : t === "armes" ? "🔫" : "🏧";

  const getTerritoryController = (territoryId: string) =>
    groups.find(g => g.territories.includes(territoryId));

  const assignTerritoryFor = async (territoryId: string) => {
    setBusy(true);
    try {
      await requestAssignTerritory(0 as unknown as number, territoryId);
    } finally {
      setBusy(false);
    }
  };

  const dropTerritory = async (groupId: number, territoryId: string) => {
    setBusy(true);
    try {
      await dropTerritoryAsk(groupId, territoryId);
    } finally {
      setBusy(false);
    }
  };

  const goToWaypoint = (territoryId: string) => {
    requestWaypoint(territoryId);
  };

  return (
    <div className="space-y-8">
      <div className="rounded-lg border border-amber-500/30 bg-amber-500/10 px-4 py-2.5 text-xs text-amber-300 flex items-center gap-2">
        <Users className="w-3.5 h-3.5 shrink-0" />
        Seul le <span className="font-semibold">lead (boss)</span> peut lancer une attaque, accompagné de son équipe.
      </div>

      <div>
        <div className="mb-3 text-[11px] font-semibold uppercase tracking-wide text-muted-foreground">
          Zones disponibles
        </div>

        <div className="space-y-6">
          {sections.map(section => {
            const otherExtraIds = new Set(
              sections.filter(s => s !== section).flatMap(s => s.extraIds ?? [])
            );
            const items = availableTerritories.filter(t =>
              section.extraIds?.includes(t.id) ||
              (section.types.includes(t.type) && !otherExtraIds.has(t.id))
            );
            if (items.length === 0) return null;
            const isSingleType = section.types.length === 1;
            return (
              <div key={section.label}>
                <div className="mb-2.5 flex items-center gap-2">
                  {isSingleType && <span className="text-base">{getTypeIcon(section.types[0])}</span>}
                  <span
                    className={
                      isSingleType
                        ? `text-[10px] font-semibold uppercase tracking-[0.08em] px-2 py-0.5 rounded border ${getTypeColor(section.types[0])}`
                        : "text-[10px] font-semibold uppercase tracking-[0.08em] px-2 py-0.5 rounded border bg-secondary/60 text-muted-foreground border-border"
                    }
                  >
                    {section.label}
                  </span>
                  <div className="h-px flex-1 bg-border" />
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
                  {items.map(territory => {
                    const controller = getTerritoryController(territory.id);
                    const WatermarkIcon = territory.icon;
                    return (
                      <div
                        key={territory.id}
                        className="relative overflow-hidden rounded-lg border border-border bg-card/80 p-4 hover:border-primary/30 hover:shadow-[var(--shadow-card)] transition-all duration-150"
                      >
                        <WatermarkIcon
                          className={`absolute -right-4 -bottom-4 w-24 h-24 rotate-[-12deg] pointer-events-none ${getTypeColor(territory.type).split(" ")[1]}`}
                          style={{ opacity: 0.08 }}
                        />

                        <div className="relative z-10 flex items-start justify-between mb-3">
                          <div className="flex items-center gap-2.5">
                            <span className="w-9 h-9 rounded-lg bg-secondary/60 border border-border/60 flex items-center justify-center shrink-0">
                              <territory.icon className={`w-4.5 h-4.5 ${getTypeColor(territory.type).split(" ")[1]}`} />
                            </span>
                            <h4 className="font-semibold text-sm leading-tight">{territory.name}</h4>
                          </div>
                          <MapPin className="w-4 h-4 text-muted-foreground/60 shrink-0" />
                        </div>

                        {controller ? (
                          <div className="relative z-10 bg-secondary/50 rounded-md p-3">
                            <div className="flex items-center gap-2 mb-1 text-xs text-muted-foreground">
                              <Users className="w-3.5 h-3.5" />
                              Contrôlé par
                            </div>
                            <div className="flex items-center gap-2">
                              <Badge variant="outline" className="text-[10px] font-mono">#{controller.rank}</Badge>
                              <span className="text-sm text-primary font-semibold">{controller.name}</span>
                            </div>
                            {(() => {
                              const cooldownUntil = cooldowns[territory.id];
                              const remaining = cooldownUntil ? cooldownUntil - now : 0;
                              if (remaining > 0) {
                                return (
                                  <div className="mt-2 pt-2 border-t border-border/60 flex items-center gap-1.5 text-[11px] font-mono text-amber-400">
                                    <Clock className="w-3 h-3" />
                                    Attaquable dans {formatRemaining(remaining)}
                                  </div>
                                );
                              }
                              return (
                                <div className="mt-2 pt-2 border-t border-border/60 text-[11px] text-neon-cyan">
                                  <div className="font-semibold">Attaquable dès maintenant !</div>
                                  <div className="text-muted-foreground mt-0.5">
                                    Forme ton équipe avec le lead, et rends toi directement !
                                  </div>
                                </div>
                              );
                            })()}
                          </div>
                        ) : (
                          <div className="relative z-10 bg-secondary/30 rounded-md p-3 text-center">
                            <div className="mb-2 text-xs text-muted-foreground">Revendication libre</div>
                            <button
                              className="w-full rounded-md bg-primary/15 hover:bg-primary/30 text-primary text-sm font-medium py-1.5 transition-colors disabled:opacity-50"
                              disabled={busy}
                              onClick={() => assignTerritoryFor(territory.id)}
                            >
                              {busy ? "Attribution..." : "Prendre la zone"}
                            </button>
                          </div>
                        )}

                        <button
                          onClick={() => goToWaypoint(territory.id)}
                          className="relative z-10 w-full mt-2 rounded-md border border-border/70 text-muted-foreground hover:text-primary hover:border-primary/40 text-xs font-medium py-1.5 transition-colors flex items-center justify-center gap-1.5"
                        >
                          <Navigation className="w-3.5 h-3.5" />
                          Position GPS
                        </button>
                      </div>
                    );
                  })}
                </div>
              </div>
            );
          })}
        </div>
      </div>

      <div>
        <div className="mb-3 text-[11px] font-semibold uppercase tracking-wide text-muted-foreground">
          Revendications par groupe
        </div>
        <div className="space-y-3">
          {groups.map(group => (
            <div key={group.id} className="rounded-lg border border-border bg-card p-4">
              <div className="flex items-center justify-between mb-3">
                <div className="flex items-center gap-3">
                  <Badge className="text-xs font-mono font-bold px-2 py-0.5 bg-secondary text-foreground">
                    #{group.rank}
                  </Badge>
                  <h4 className="font-semibold">{group.name}</h4>
                </div>
                <Badge variant="outline" className="text-xs text-primary border-primary/30">
                  {group.territories.length} revendication{group.territories.length !== 1 ? "s" : ""}
                </Badge>
              </div>

              {group.territories.length > 0 ? (
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-2">
                  {group.territories.map(territoryId => {
                    const territory = availableTerritories.find(t => t.id === territoryId);
                    if (!territory) return null;
                    return (
                      <div key={territoryId} className="bg-secondary/40 rounded-md p-2 flex items-center gap-2">
                        <territory.icon className={`w-4 h-4 shrink-0 ${getTypeColor(territory.type).split(" ")[1]}`} />
                        <div className="flex-1 min-w-0">
                          <p className="text-xs font-medium truncate">{territory.name}</p>
                          <Badge className={`text-[9px] ${getTypeColor(territory.type)}`}>
                            {territory.type}
                          </Badge>
                        </div>
                      </div>
                    );
                  })}
                </div>
              ) : (
                <div className="text-center py-3 text-muted-foreground">
                  <MapPin className="w-6 h-6 mx-auto mb-1 opacity-50" />
                  <p className="text-xs">Aucune revendication contrôlée</p>
                </div>
              )}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
