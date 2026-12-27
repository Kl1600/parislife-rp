// src/pages/index.tsx
import { useEffect, useMemo, useRef, memo, useState } from "react";
import { RankingCard } from "../components/RankingCard";
import { PodiumCard } from "../components/PodiumCard";
import { TerritoriesManager } from "../components/TerritoriesManager";
import { GroupDetailPanel } from "../components/GroupDetailPanel";
import { HomeOverview } from "../components/HomeOverview";
import { MissionsManager } from "../components/MissionsManager";
import { InformationsManager } from "../components/InformationsManager";
import { useData } from "../components/DataProvider";
import { useVirtualizer } from "@tanstack/react-virtual";
import { Home, Trophy, Map, Crosshair, Info } from "lucide-react";

const TOTAL_TERRITORY_SLOTS = 11;

const Index = () => {
  const [tab, setTab] = useState<"home" | "ranking" | "territories" | "missions" | "informations">("home");
  const [selectedGroupId, setSelectedGroupId] = useState<number | null>(null);
  const { uiOpen, groups, playerInfo, closeUI } = useData();

  // Toujours revenir à l'accueil à chaque ouverture du menu
  useEffect(() => {
    if (uiOpen) setTab("home");
  }, [uiOpen]);

  const sorted = useMemo(() => [...groups].sort((a, b) => a.rank - b.rank), [groups]);
  const sidebarSorted = useMemo(() => {
    const categoryOf = (name: string) =>
      name.startsWith("[Cité]") ? 0 : name.startsWith("[Groupe]") ? 1 : 2;
    return [...groups].sort((a, b) => {
      const catDiff = categoryOf(a.name) - categoryOf(b.name);
      if (catDiff !== 0) return catDiff;
      return b.territories.length - a.territories.length;
    });
  }, [groups]);
  const topThree = sorted.slice(0, 3);
  const remainingGroups = useMemo(() => sorted.slice(3), [sorted]);
  const selectedGroup = useMemo(
    () => sorted.find(g => g.id === selectedGroupId) ?? null,
    [sorted, selectedGroupId]
  );

  const parentRef = useRef<HTMLDivElement>(null);
  const rowVirtualizer = useVirtualizer({
    count: remainingGroups.length,
    getScrollElement: () => parentRef.current,
    estimateSize: () => 160,
    overscan: 5,
    getItemKey: i => remainingGroups[i]?.id ?? i,
    measureElement: (el) => el.getBoundingClientRect().height,
  });

  useEffect(() => {
    if (tab === "ranking") requestAnimationFrame(() => rowVirtualizer.measure());
  }, [tab, rowVirtualizer, remainingGroups.length]);

  const navItems = [
    { id: "home" as const, label: "Accueil", icon: Home },
    { id: "ranking" as const, label: "Classement", icon: Trophy },
    { id: "territories" as const, label: "Revendications", icon: Map },
    { id: "missions" as const, label: "Missions", icon: Crosshair },
    { id: "informations" as const, label: "Informations", icon: Info },
  ];

  return uiOpen ? (
    <div
      className="absolute top-1/2 left-1/2 w-[78%] h-[75vh] max-h-[75vh] transform -translate-x-1/2 -translate-y-1/2 bg-background border border-border rounded-lg shadow-2xl overflow-hidden flex flex-col"
      style={{ transform: "translate3d(-50%, -50%, 0)", backfaceVisibility: "hidden" }}
      onClick={(e) => e.stopPropagation()}
    >
      {/* Barre supérieure */}
      <div className="h-12 shrink-0 flex items-center gap-3 px-4 border-b border-border bg-sidebar-panel relative">
        <span className="relative flex h-2 w-2">
          <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-primary opacity-60" />
          <span className="relative inline-flex rounded-full h-2 w-2 bg-primary" />
        </span>
        <span className="text-sm font-bold tracking-wide">
          MENU <span className="font-normal text-muted-foreground">ILLÉGAL</span>
        </span>
        <div className="flex-1" />
        <button
          className="w-7 h-7 flex items-center justify-center rounded text-muted-foreground hover:text-destructive hover:bg-destructive/10 transition-colors"
          onClick={closeUI}
        >
          ✕
        </button>
        <div className="absolute bottom-0 left-0 right-0 h-px bg-gradient-to-r from-primary/40 via-transparent to-transparent" />
      </div>

      <div className="flex-1 flex min-h-0">
        {/* Sidebar */}
        <nav className="w-[200px] shrink-0 border-r border-border bg-sidebar-panel p-3 flex flex-col gap-1 overflow-y-auto">
          <div className="px-2 pb-3 mb-2 border-b border-border/60">
            <div className="text-sm font-semibold truncate">
              {playerInfo ? `${playerInfo.firstname} ${playerInfo.lastname}` : "—"}
            </div>
            <div className="text-[10px] text-muted-foreground truncate mt-0.5">
              {playerInfo ? [playerInfo.jobLabel, playerInfo.gradeLabel].filter(Boolean).join(" · ") : ""}
            </div>
          </div>
          {navItems.map(item => {
            const Icon = item.icon;
            const active = tab === item.id;
            return (
              <button
                key={item.id}
                onClick={() => setTab(item.id)}
                className={`flex items-center gap-2.5 px-3 py-2 rounded-md text-sm transition-all text-left border-l-2 ${
                  active
                    ? "bg-primary/15 text-primary border-primary"
                    : "text-muted-foreground border-transparent hover:bg-secondary/60 hover:text-foreground"
                }`}
              >
                <span className={`w-6 h-6 rounded-md flex items-center justify-center ${active ? "bg-primary/20" : "bg-secondary/50"}`}>
                  <Icon className="w-3.5 h-3.5" />
                </span>
                {item.label}
              </button>
            );
          })}

          {tab === "ranking" && (
            <>
              <div className="text-[10px] font-semibold tracking-wide uppercase text-muted-foreground px-2 pt-5 pb-2 border-t border-border/60 mt-3">
                Revendications tenues
              </div>
              {sidebarSorted.map((g) => (
                <div key={g.id} className="flex items-center justify-between px-2 py-1.5 text-xs text-muted-foreground rounded hover:bg-secondary/40 transition-colors">
                  <span className="flex items-center gap-2 truncate">
                    <span
                      className="w-1.5 h-1.5 rounded-full shrink-0"
                      style={{ background: g.rank === 1 ? "hsl(var(--tier-gold))" : g.rank === 2 ? "hsl(var(--tier-silver))" : g.rank === 3 ? "hsl(var(--tier-bronze))" : "hsl(var(--muted-foreground))" }}
                    />
                    <span className="truncate">{g.name}</span>
                  </span>
                  <span className="font-mono text-[10px] text-foreground/70">{g.territories.length}</span>
                </div>
              ))}
            </>
          )}
        </nav>

        {/* Contenu central */}
        <div className="flex-1 min-w-0 flex flex-col app-surface">
          <div className="px-4 py-3 border-b border-border text-sm font-semibold text-muted-foreground flex items-center gap-2 bg-background/40 backdrop-blur-sm">
            {tab === "home" ? (
              <>🕶️ Accueil</>
            ) : tab === "ranking" ? (
              <>🏆 Classement Illégal</>
            ) : tab === "territories" ? (
              <>🗺️ Revendications</>
            ) : tab === "missions" ? (
              <>🎯 Missions & activités illégales</>
            ) : (
              <>ℹ️ Points d'intérêt illégaux</>
            )}
          </div>

          <div className="flex-1 overflow-y-auto p-5">
            {tab === "home" ? (
              <HomeOverview groups={sorted} totalTerritorySlots={TOTAL_TERRITORY_SLOTS} onNavigate={setTab} />
            ) : tab === "missions" ? (
              <MissionsManager />
            ) : tab === "informations" ? (
              <InformationsManager />
            ) : tab === "ranking" ? (
              <>
                <div className="mb-4 text-[11px] font-semibold uppercase tracking-[0.1em] text-muted-foreground">
                  Top 3
                </div>
                <div className="flex justify-center items-end gap-6 mb-12 flex-wrap">
                  {topThree[1] && (
                    <PodiumCard
                      group={topThree[1]}
                      selected={selectedGroupId === topThree[1].id}
                      onSelect={() => setSelectedGroupId(topThree[1].id)}
                    />
                  )}
                  {topThree[0] && (
                    <PodiumCard
                      group={topThree[0]}
                      selected={selectedGroupId === topThree[0].id}
                      onSelect={() => setSelectedGroupId(topThree[0].id)}
                    />
                  )}
                  {topThree[2] && (
                    <PodiumCard
                      group={topThree[2]}
                      selected={selectedGroupId === topThree[2].id}
                      onSelect={() => setSelectedGroupId(topThree[2].id)}
                    />
                  )}
                </div>

                {remainingGroups.length > 0 && (
                  <>
                    <div className="mb-3 text-[11px] font-semibold uppercase tracking-[0.1em] text-muted-foreground">
                      Classement complet
                    </div>
                    <div
                      ref={parentRef}
                      className="max-w-3xl mx-auto"
                      style={{ height: "50vh", overflow: "auto", contain: "strict" }}
                    >
                      <div style={{ height: `${rowVirtualizer.getTotalSize()}px`, width: "100%", position: "relative" }}>
                        {rowVirtualizer.getVirtualItems().map((virtualRow) => {
                          const group = remainingGroups[virtualRow.index];
                          return (
                            <div
                              key={group.id}
                              ref={el => { if (el) rowVirtualizer.measureElement(el); }}
                              data-index={virtualRow.index}
                              className="py-1.5"
                              style={{
                                position: "absolute",
                                top: 0, left: 0, width: "100%",
                                height: `${virtualRow.size}px`,
                                transform: `translateY(${virtualRow.start}px)`,
                              }}
                            >
                              <RankingCard
                                group={group}
                                selected={selectedGroupId === group.id}
                                onSelect={() => setSelectedGroupId(group.id)}
                              />
                            </div>
                          );
                        })}
                      </div>
                    </div>
                  </>
                )}
              </>
            ) : (
              <TerritoriesManager />
            )}
          </div>
        </div>

        {/* Panneau de détail (uniquement sur l'onglet classement) */}
        {tab === "ranking" && (
          <GroupDetailPanel
            group={selectedGroup}
            onViewTerritories={() => setTab("territories")}
          />
        )}
      </div>
    </div>
  ) : null;
};

export default memo(Index);
