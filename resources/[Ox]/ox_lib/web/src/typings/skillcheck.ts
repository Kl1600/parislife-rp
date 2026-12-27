interface CustomGameDifficulty {
  areaSize: number;
  speedMultiplier: number;
}

export type GameDifficulty = 'easy' | 'medium' | 'hard' | CustomGameDifficulty;

export interface SkillCheckProps {
  targetStart: number;
  targetWidth: number;
  difficulty: GameDifficulty;
  keys?: string[];
  key: string;
}
