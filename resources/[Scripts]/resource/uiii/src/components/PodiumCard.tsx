import { Card } from "@/components/ui/card";
import { Skull } from "lucide-react";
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
  territories: string[];
}

interface PodiumCardProps {
  group: GroupData;
  selected?: boolean;
  onSelect?: () => void;
}

const tierClass = (rank: number) => (rank === 1 ? "tier-1" : rank === 2 ? "tier-2" : rank === 3 ? "tier-3" : "");
const tierText = (rank: number) =>
  rank === 1 ? "text-[hsl(var(--tier-gold))]" :
  rank === 2 ? "text-[hsl(var(--tier-silver))]" :
  rank === 3 ? "text-[hsl(var(--tier-bronze))]" : "text-foreground";
const medal = (rank: number) => (rank === 2 ? "🥈" : rank === 3 ? "🥉" : "🏅");

export const PodiumCard = ({ group, selected = false, onSelect }: PodiumCardProps) => {
  const isFirst = group.rank === 1;

  return (
    <button
      onClick={onSelect}
      className={`flex flex-col items-center animate-slide-up text-left group ${isFirst ? "" : "mt-7"}`}
      style={{ animationDelay: `${group.rank * 0.08}s` }}
    >
      <Card
        className={`
          ${isFirst ? "w-56 py-7" : "w-48 py-5"}
          bg-gradient-to-b from-card to-card/70 border-t-[3px] border-x border-b
          transition-all duration-200 ease-out
          ${tierClass(group.rank)}
          ${selected
            ? "border-x-primary border-b-primary ring-2 ring-primary/30 shadow-[var(--shadow-card-hover)]"
            : "border-x-border border-b-border shadow-[var(--shadow-card)] group-hover:shadow-[var(--shadow-card-hover)] group-hover:-translate-y-1"}
          px-4 relative overflow-hidden
        `}
      >
        {isFirst && (
          <div
            className="pointer-events-none absolute -top-10 left-1/2 -translate-x-1/2 w-40 h-40 rounded-full blur-2xl opacity-25"
            style={{ background: "hsl(var(--tier-gold))" }}
          />
        )}

        <CityBackdrop
          seed={group.id}
          opacity={isFirst ? 0.42 : 0.32}
          heightPx={isFirst ? 150 : 120}
          variant={group.name.startsWith("[Cité]") ? "cite" : group.name.startsWith("[Groupe]") ? "groupe" : "default"}
        />
        <div className="absolute inset-x-0 top-0 h-9 bg-gradient-to-b from-card via-card/70 to-transparent pointer-events-none" />

        <div className="absolute top-2.5 right-2.5 font-mono text-[10px] font-semibold px-1.5 py-0.5 rounded bg-black/25 text-muted-foreground tracking-wide">
          #{group.rank}
        </div>

        <div className="text-center mb-3 relative z-10">
          {isFirst ? (
            <Skull
              className="w-10 h-10 mx-auto mb-2 text-[hsl(var(--tier-gold))]"
              style={{ filter: "drop-shadow(0 0 10px rgba(220,38,38,0.55))" }}
            />
          ) : (
            <div className="text-3xl mb-2 drop-shadow-sm">{medal(group.rank)}</div>
          )}
          <h3 className={`font-bold leading-tight ${isFirst ? "text-xl" : "text-base"} ${tierText(group.rank)} drop-shadow-[0_1px_3px_rgba(0,0,0,0.8)]`}>
            {group.name}
          </h3>
        </div>

        <div className="text-center border-t border-dashed border-border/80 pt-3 relative z-10 bg-card/55 backdrop-blur-[2px] -mx-4 px-4 pb-0.5 rounded-b">
          <div className={`font-mono font-bold tracking-tight ${isFirst ? "text-[26px]" : "text-xl"} ${tierText(group.rank)}`}>
            {group.totalScore.toLocaleString("fr-FR")}
          </div>
          <div className="text-[9px] uppercase tracking-[0.12em] text-muted-foreground mt-0.5">points</div>
        </div>
      </Card>

      <div
        className="mt-3 grid grid-cols-2 gap-1.5"
        style={{ width: isFirst ? "14rem" : "12rem" }}
      >
        <div className="bg-secondary/50 rounded-md p-1.5 text-center border border-border/50">
          <div className="text-xs font-bold font-mono text-neon-purple">{group.activities.drug}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">Drogue</div>
        </div>
        <div className="bg-secondary/50 rounded-md p-1.5 text-center border border-border/50">
          <div className="text-xs font-bold font-mono text-neon-orange">{group.activities.atm}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">ATM</div>
        </div>
        <div className="bg-secondary/50 rounded-md p-1.5 text-center border border-border/50">
          <div className="text-xs font-bold font-mono text-neon-cyan">{group.activities.burglary}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">Cambriolage</div>
        </div>
        <div className="bg-secondary/50 rounded-md p-1.5 text-center border border-border/50">
          <div className="text-xs font-bold font-mono text-destructive">{group.activities.heist}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">Braquage</div>
        </div>
      </div>
    </button>
  );
};
