// import { useEffect, useState } from "react";
// import { Banknote, Navigation, ShieldAlert, Lock } from "lucide-react";
// import { useData } from "@/components/DataProvider";

// // Points recensés dans cet onglet — pour l'instant uniquement le blanchiment
// // (esx_labo/shared/config.lua). À compléter au fur et à mesure que d'autres
// // points illégaux sont ajoutés (labos, entrepôts, etc.).
// const illegalPoints = [
//   {
//     id: "blanchiment_1",
//     name: "Point de blanchiment",
//     description: "Convertit l'argent sale en argent propre, moyennant une taxe. Zone de non-droit : le kill y est autorisé.",
//     icon: Banknote,
//     color: "text-neon-cyan",
//     coords: { x: 551.185303, y: -2043.131226 },
//   },
//   {
//     id: "blanchiment_2",
//     name: "Point de blanchiment",
//     description: "Deuxième point de blanchiment disponible. Mêmes règles que le premier.",
//     icon: Banknote,
//     color: "text-neon-cyan",
//     coords: { x: 2193.312012, y: 5596.781250 },
//   },
// ];

// function formatRemaining(ms: number): string {
//   const totalSeconds = Math.max(0, Math.floor(ms / 1000));
//   const h = Math.floor(totalSeconds / 3600);
//   const m = Math.floor((totalSeconds % 3600) / 60);
//   if (h > 0) return `${h}h ${String(m).padStart(2, "0")}m`;
//   return `${m}m`;
// }

// function useNowMs(): number {
//   const [now, setNow] = useState(() => Date.now());
//   useEffect(() => {
//     const id = setInterval(() => setNow(Date.now()), 1000);
//     return () => clearInterval(id);
//   }, []);
//   return now;
// }

// export const InformationsManager = () => {
//   const { requestInfoWaypoint, blanchimentDismantled } = useData();
//   const now = useNowMs();

//   return (
//     <div className="max-w-3xl mx-auto space-y-6">
//       <div>
//         <h2 className="text-lg font-bold mb-1.5">Points d'intérêt illégaux</h2>
//         <p className="text-sm text-muted-foreground leading-relaxed">
//           Cet onglet regroupe les différents points liés aux activités illégales de la ville
//           (blanchiment, laboratoires, etc.), en dehors du système de revendications. Utilisez le
//           bouton GPS pour vous y rendre directement.
//         </p>
//       </div>

//       <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
//         {illegalPoints.map(point => {
//           const Icon = point.icon;
//           const dismantledUntil = blanchimentDismantled[point.id];
//           const remaining = dismantledUntil ? dismantledUntil - now : 0;
//           const isDismantled = remaining > 0;

//           return (
//             <div
//               key={point.id}
//               className={`rounded-lg border p-4 transition-all ${
//                 isDismantled
//                   ? "border-destructive/30 bg-destructive/5"
//                   : "border-border bg-card/80 hover:border-primary/30 hover:shadow-[var(--shadow-card)]"
//               }`}
//             >
//               <div className="flex items-start gap-3 mb-3">
//                 <span className="w-10 h-10 rounded-lg bg-secondary/60 border border-border/60 flex items-center justify-center shrink-0">
//                   <Icon className={`w-5 h-5 ${isDismantled ? "text-destructive" : point.color}`} />
//                 </span>
//                 <div className="min-w-0">
//                   <h3 className="font-semibold text-sm leading-tight">{point.name}</h3>
//                   <p className="text-xs text-muted-foreground mt-1 leading-relaxed">
//                     {point.description}
//                   </p>
//                 </div>
//               </div>

//               {isDismantled && (
//                 <div className="mb-3 rounded-md border border-destructive/30 bg-destructive/10 px-3 py-2 flex items-center gap-2 text-xs text-destructive font-medium">
//                   <Lock className="w-3.5 h-3.5 shrink-0" />
//                   Démantelé — accessible à nouveau dans {formatRemaining(remaining)}
//                 </div>
//               )}

//               <button
//                 onClick={() => requestInfoWaypoint(point.coords.x, point.coords.y, point.name)}
//                 className="w-full rounded-md border border-border/70 text-muted-foreground hover:text-primary hover:border-primary/40 text-xs font-medium py-1.5 transition-colors flex items-center justify-center gap-1.5"
//               >
//                 <Navigation className="w-3.5 h-3.5" />
//                 Position GPS
//               </button>
//             </div>
//           );
//         })}
//       </div>

//       <div className="rounded-lg border border-amber-500/30 bg-amber-500/10 px-4 py-2.5 text-xs text-amber-300 flex items-center gap-2">
//         <ShieldAlert className="w-3.5 h-3.5 shrink-0" />
//         Ces points sont gérés par des scripts externes au menu illégal — les informations ici
//         sont uniquement indicatives.
//       </div>
//     </div>
//   );
// };
