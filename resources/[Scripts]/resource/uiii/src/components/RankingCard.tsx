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

interface RankingCardProps {
  group: GroupData;
  selected?: boolean;
  onSelect?: () => void;
}

export const RankingCard = ({ group, selected = false, onSelect }: RankingCardProps) => {
  return (
    <button
      onClick={onSelect}
      className={`relative overflow-hidden w-full text-left rounded-lg border p-3.5 transition-all duration-150 flex items-center gap-4 ${
        selected
          ? "border-primary bg-primary/10 shadow-[var(--shadow-card)]"
          : "border-border bg-card/80 hover:bg-secondary/40 hover:border-primary/30 hover:shadow-[var(--shadow-card)]"
      }`}
    >
      <CityBackdrop
        seed={group.id}
        opacity={0.2}
        heightPx={58}
        variant={group.name.startsWith("[Cité]") ? "cite" : group.name.startsWith("[Groupe]") ? "groupe" : "default"}
      />

      <span className="relative z-10 font-mono text-xs font-semibold w-8 h-8 shrink-0 rounded-full bg-secondary/70 border border-border/70 flex items-center justify-center text-muted-foreground">
        {group.rank}
      </span>

      <span className="relative z-10 font-semibold flex-1 min-w-0 truncate">{group.name}</span>

      <div className="relative z-10 hidden md:flex gap-2.5 shrink-0">
        <div className="text-center min-w-[46px] bg-secondary/30 rounded-md py-1 px-1.5">
          <div className="font-mono text-xs font-bold text-neon-purple">{group.activities.drug}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">Drog.</div>
        </div>
        <div className="text-center min-w-[46px] bg-secondary/30 rounded-md py-1 px-1.5">
          <div className="font-mono text-xs font-bold text-neon-orange">{group.activities.atm}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">ATM</div>
        </div>
        <div className="text-center min-w-[46px] bg-secondary/30 rounded-md py-1 px-1.5">
          <div className="font-mono text-xs font-bold text-neon-cyan">{group.activities.burglary}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">Camb.</div>
        </div>
        <div className="text-center min-w-[46px] bg-secondary/30 rounded-md py-1 px-1.5">
          <div className="font-mono text-xs font-bold text-destructive">{group.activities.heist}</div>
          <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">Braq.</div>
        </div>
      </div>

      <div className="relative z-10 text-right shrink-0 w-24 border-l border-border/60 pl-3">
        <div className="font-mono font-bold text-score-color tracking-tight">{group.totalScore.toLocaleString("fr-FR")}</div>
        <div className="text-[8.5px] text-muted-foreground uppercase tracking-wide">points</div>
      </div>
    </button>
  );
};
