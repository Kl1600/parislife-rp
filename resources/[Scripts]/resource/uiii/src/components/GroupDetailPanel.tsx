import { Badge } from "@/components/ui/badge";
import { MapPin, User, Users, ShieldCheck, Skull } from "lucide-react";
import { CityBackdrop } from "./CityBackdrop";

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
  memberCount: number;
  territories: string[];
}

interface GroupDetailPanelProps {
  group: GroupData | null;
  onViewTerritories: () => void;
}

const medal = (rank: number) => (rank === 2 ? "🥈" : rank === 3 ? "🥉" : "🏅");

const tierGradient = (rank: number) =>
  rank === 1 ? "from-[hsl(var(--tier-gold))]/25 to-[hsl(var(--tier-gold))]/5 border-[hsl(var(--tier-gold))]/40" :
  rank === 2 ? "from-[hsl(var(--tier-silver))]/25 to-[hsl(var(--tier-silver))]/5 border-[hsl(var(--tier-silver))]/40" :
  rank === 3 ? "from-[hsl(var(--tier-bronze))]/25 to-[hsl(var(--tier-bronze))]/5 border-[hsl(var(--tier-bronze))]/40" :
  "from-primary/20 to-primary/5 border-primary/30";

export const GroupDetailPanel = ({ group, onViewTerritories }: GroupDetailPanelProps) => {
  return (
    <aside className="w-[280px] shrink-0 border-l border-border flex flex-col bg-sidebar-panel/60">
      <div className="px-4 py-3.5 border-b border-border text-xs font-semibold uppercase tracking-wide text-muted-foreground flex items-center gap-2">
        <ShieldCheck className="w-3.5 h-3.5" />
        Détails du groupe
      </div>

      {!group ? (
        <div className="flex-1 flex flex-col items-center justify-center text-sm text-muted-foreground p-6 text-center gap-2">
          <div className="w-12 h-12 rounded-full border border-dashed border-border flex items-center justify-center text-lg opacity-60">
            ?
          </div>
          Sélectionnez un groupe pour voir ses détails
        </div>
      ) : (
        <div className="flex-1 overflow-y-auto p-4 animate-slide-up">
          <div
            className={`h-24 rounded-xl bg-gradient-to-b border flex items-center justify-center mb-4 shadow-[var(--shadow-card)] relative overflow-hidden ${tierGradient(group.rank)}`}
          >
            <CityBackdrop
              seed={group.id}
              opacity={0.45}
              className="h-full"
              variant={group.name.startsWith("[Cité]") ? "cite" : group.name.startsWith("[Groupe]") ? "groupe" : "default"}
            />
            {group.rank === 1 ? (
              <Skull
                className="relative z-10 w-11 h-11 text-[hsl(var(--tier-gold))]"
                style={{ filter: "drop-shadow(0 0 10px rgba(220,38,38,0.55))" }}
              />
            ) : (
              <span className="relative z-10 text-5xl">{medal(group.rank)}</span>
            )}
          </div>
          <h3 className="text-base font-bold text-center mb-0.5">{group.name}</h3>
          <p className="text-[11px] text-center text-muted-foreground mb-5">
            {group.name.startsWith("[Cité]") ? "Cité" : "Groupe"}
          </p>

          <div className="space-y-3">
            <div>
              <div className="text-[10px] uppercase tracking-wide text-muted-foreground mb-1.5">Rang actuel</div>
              <div className="rounded-md border border-border bg-background/60 px-3 py-2 text-sm flex items-center justify-between">
                <span className="font-medium">Rang #{group.rank}</span>
                <Badge variant="outline" className="font-mono text-[10px] text-score-color border-score-color/30">
                  {group.totalScore.toLocaleString("fr-FR")} pts
                </Badge>
              </div>
            </div>

            <div>
              <div className="text-[10px] uppercase tracking-wide text-muted-foreground mb-1.5">Leader</div>
              <div className="rounded-md border border-border bg-background/60 px-3 py-2 text-sm flex items-center gap-2">
                <User className="w-3.5 h-3.5 text-muted-foreground" />
                {group.leader}
              </div>
            </div>

            <div>
              <div className="text-[10px] uppercase tracking-wide text-muted-foreground mb-1.5">Membres</div>
              <div className="rounded-md border border-border bg-background/60 px-3 py-2 text-sm flex items-center gap-2">
                <Users className="w-3.5 h-3.5 text-muted-foreground" />
                {group.memberCount}
              </div>
            </div>

            <div>
              <div className="text-[10px] uppercase tracking-wide text-muted-foreground mb-1.5">Revendications contrôlées</div>
              <button
                onClick={onViewTerritories}
                className="w-full rounded-md border border-border bg-background/60 px-3 py-2 text-sm flex items-center justify-between hover:border-primary/50 hover:bg-primary/5 transition-colors text-left group"
              >
                <span className="flex items-center gap-2">
                  <MapPin className="w-3.5 h-3.5 text-muted-foreground" />
                  {group.territories.length} zone{group.territories.length !== 1 ? "s" : ""}
                </span>
                <span className="text-primary text-xs opacity-0 group-hover:opacity-100 transition-opacity">Voir →</span>
              </button>
            </div>

            <div>
              <div className="text-[10px] uppercase tracking-wide text-muted-foreground mb-1.5">Activités</div>
              <div className="grid grid-cols-2 gap-2">
                <div className="rounded-md border border-border bg-background/60 p-2.5 text-center">
                  <div className="font-mono text-sm font-bold text-neon-purple">{group.activities.drug}</div>
                  <div className="text-[9px] uppercase text-muted-foreground tracking-wide">Drogue</div>
                </div>
                <div className="rounded-md border border-border bg-background/60 p-2.5 text-center">
                  <div className="font-mono text-sm font-bold text-neon-orange">{group.activities.atm}</div>
                  <div className="text-[9px] uppercase text-muted-foreground tracking-wide">ATM</div>
                </div>
                <div className="rounded-md border border-border bg-background/60 p-2.5 text-center">
                  <div className="font-mono text-sm font-bold text-neon-cyan">{group.activities.burglary}</div>
                  <div className="text-[9px] uppercase text-muted-foreground tracking-wide">Cambriolage</div>
                </div>
                <div className="rounded-md border border-border bg-background/60 p-2.5 text-center">
                  <div className="font-mono text-sm font-bold text-destructive">{group.activities.heist}</div>
                  <div className="text-[9px] uppercase text-muted-foreground tracking-wide">Braquage</div>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}
    </aside>
  );
};
