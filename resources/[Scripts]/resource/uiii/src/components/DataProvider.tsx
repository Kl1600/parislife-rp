// src/components/DataProvider.tsx
import { createContext, useContext, useEffect, useMemo, useState, useCallback } from "react"
import { fetchNui } from "./fetchNui"
import { useNuiEvent } from "./useNuiEvent"

export interface GroupData {
  id: number;
  name: string;
  rank: number;
  totalScore: number;
  activities: { drug: number; atm: number; burglary: number; heist: number; gofast: number };
  leader: string;
  memberCount: number;
  territories: string[];
}

export interface PlayerInfo {
  firstname: string;
  lastname: string;
  jobLabel: string;
  gradeLabel: string;
}

interface DataCtx {
  uiOpen: boolean;
  groups: GroupData[];
  playerInfo: PlayerInfo | null;
  cooldowns: Record<string, number>; // point_id -> unix timestamp (secondes) de fin de cooldown
  blanchimentDismantled: Record<string, number>; // point_id -> Date.now() (ms) de fin de démantèlement
  // actions UI → Lua
  myGroupId: number | null; // ID du groupe de l'utilisateur courant
  dropTerritoryAsk: (groupId: number, territoryId: string) => Promise<void>;
  requestAssignTerritory: (groupId: number, territoryId: string) => Promise<void>;
  requestSetGroups: (groups: GroupData[]) => Promise<void>;
  requestWaypoint: (territoryId: string) => Promise<void>;
  requestInfoWaypoint: (x: number, y: number, label: string) => Promise<void>;
  // helpers UI
  closeUI: () => void;         // 👈 exposé pour fermer depuis n'importe où
  openUI: () => void;          // (optionnel) ouvrir depuis n'importe où
}

const DataContext = createContext<DataCtx | null>(null)
export const useData = () => useContext(DataContext)!;

const CLOSE_KEYS = new Set<KeyboardEvent["key"]>(["Escape", "Backspace"]);

const DataProvider = ({ children }: { children: React.ReactNode }) => {
  const [uiOpen, setUiOpen] = useState(false);
  const [groups, setGroups] = useState<GroupData[]>([]);
  const [myGroupId, setMyGroupId] = useState<number | null>(null);
  const [playerInfo, setPlayerInfo] = useState<PlayerInfo | null>(null);
  const [cooldowns, setCooldowns] = useState<Record<string, number>>({});
  const [blanchimentDismantled, setBlanchimentDismantled] = useState<Record<string, number>>({});

  // 👉 DEBUG : forcer ouvert en mode dev
  useEffect(() => {
    if (process.env.NODE_ENV === "development") {
      setUiOpen(true);
      setPlayerInfo({
        firstname: "John",
        lastname: "Doe",
        jobLabel: "La Sombra",
        gradeLabel: "Boss",
      });
      setGroups([
        {
          id: 1,
          name: "Debug Gang",
          rank: 1,
          totalScore: 9999,
          activities: { drug: 50, atm: 30, burglary: 10, heist: 5, gofast: 0 },
          leader: "Dev Leader",
          memberCount: 8,
          territories: ["territory_1", "territory_2"],
        },
        {
          id: 2,
          name: "Team Rocket",
          rank: 2,
          totalScore: 5000,
          activities: { drug: 25, atm: 10, burglary: 5, heist: 2, gofast:0 },
          leader: "Jessie",
          memberCount: 5,
          territories: [],
        },
        {
          id: 3,
          name: "Coyote Club",
          rank: 3,
          totalScore: 3000,
          activities: { drug: 15, atm: 5, burglary: 2, heist: 1, gofast:0 },
          leader: "Wile E.",
          memberCount: 4,
          territories: ["territory_3"],
        },
        {
          id: 4,
          name: "Debug LowRank",
          rank: 4,
          totalScore: 1000,
          activities: { drug: 5, atm: 2, burglary: 1, heist: 0, gofast:0 },
          leader: "Nobody",
          memberCount: 2,
          territories: [],
        }
      ]);
    }
  }, []);


  useNuiEvent<{ value: boolean }>("ui:setOpen", (msg) => setUiOpen(!!msg.value));
  useNuiEvent<{ groups: GroupData[], myGroupId?: number | null }>("groups:set", (msg) => {
    if (Array.isArray(msg.groups)) {
      setGroups(msg.groups);
      if (typeof msg.myGroupId !== "undefined") {
        setMyGroupId(msg.myGroupId);
      }
    }
  });
  useNuiEvent<{ info: PlayerInfo }>("player:set", (msg) => {
    if (msg.info) setPlayerInfo(msg.info);
  });
  useNuiEvent<{ cooldowns: Record<string, number> }>("territories:cooldowns", (msg) => {
    if (msg.cooldowns) setCooldowns(msg.cooldowns);
  });
  useNuiEvent<{ pointId: string; durationSec: number }>("blanchiment:dismantled", (msg) => {
    if (msg.pointId && msg.durationSec) {
      setBlanchimentDismantled(prev => ({ ...prev, [msg.pointId]: Date.now() + msg.durationSec * 1000 }));
    }
  });


  const closeUI = useCallback(() => {
    setUiOpen(false);
    fetchNui("ui:close");
  }, []);

  const openUI = useCallback(() => setUiOpen(true), []);

  useEffect(() => {
    if (!uiOpen) return;

    const onKeyDown = (e: KeyboardEvent) => {
      if (CLOSE_KEYS.has(e.key)) {
        e.preventDefault();
        fetchNui("ui:close");
        closeUI();
      }
    };

    document.addEventListener("keydown", onKeyDown);
    return () => document.removeEventListener("keydown", onKeyDown);
  }, [uiOpen, closeUI]);

  useNuiEvent<{ group: GroupData }>("groups:updateOne", (msg) => {
    const g = msg.group;
    if (!g || typeof g.id !== "number") return;
    setGroups(prev => {
      const idx = prev.findIndex(x => x.id === g.id);
      if (idx === -1) return [...prev, g];
      const copy = prev.slice();
      copy[idx] = g;
      return copy;
    });
  });

  const dropTerritoryAsk = useCallback(async (groupId: number, territoryId: string) => {
    await fetchNui("territories/drop", { groupId, territoryId });
  }, []);

  const requestAssignTerritory = useCallback(async (groupId: number, territoryId: string) => {
    await fetchNui("territories/assign", { groupId, territoryId });
  }, []);

  const requestSetGroups = useCallback(async (groups: GroupData[]) => {
    await fetchNui("groups/setAll", { groups });
  }, []);

  const requestWaypoint = useCallback(async (territoryId: string) => {
    await fetchNui("territories/waypoint", { territoryId });
  }, []);

  const requestInfoWaypoint = useCallback(async (x: number, y: number, label: string) => {
    await fetchNui("informations/waypoint", { x, y, label });
  }, []);

  const value = useMemo(() => ({
    uiOpen,
    groups,
    playerInfo,
    cooldowns,
    blanchimentDismantled,
    requestAssignTerritory,
    dropTerritoryAsk,
    requestSetGroups,
    requestWaypoint,
    requestInfoWaypoint,
    closeUI,
    openUI,
    myGroupId,
  }), [uiOpen, groups, playerInfo, cooldowns, blanchimentDismantled, requestAssignTerritory, dropTerritoryAsk, requestSetGroups, requestWaypoint, requestInfoWaypoint, closeUI, openUI, myGroupId]);

  return <DataContext.Provider value={value}>{children}</DataContext.Provider>
}

export default DataProvider;
