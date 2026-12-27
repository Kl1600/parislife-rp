import { Card } from "@/components/ui/card";

interface StatsOverviewProps {
  totalGroups: number;
  totalActivities: number;
  topGroup: string;
}

export const StatsOverview = ({ totalGroups, totalActivities, topGroup }: StatsOverviewProps) => {
  return (
    <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
      <Card className="p-6 bg-gradient-dark border border-neon-purple/20">
        <div className="text-center">
          <div className="text-3xl font-bold text-neon-purple mb-2">{totalGroups}</div>
          <div className="text-muted-foreground">Groupes Actifs</div>
        </div>
      </Card>
      
      <Card className="p-6 bg-gradient-dark border border-neon-cyan/20">
        <div className="text-center">
          <div className="text-3xl font-bold text-neon-cyan mb-2">{totalActivities}</div>
          <div className="text-muted-foreground">Activités Total</div>
        </div>
      </Card>
      
      <Card className="p-6 bg-gradient-dark border border-neon-orange/20">
        <div className="text-center">
          <div className="text-xl font-bold text-neon-orange mb-2">{topGroup}</div>
          <div className="text-muted-foreground">Groupe #1</div>
        </div>
      </Card>
    </div>
  );
};