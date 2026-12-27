// src/lib/useNuiEvent.ts
import { useEffect } from "react";

type Handler<T = any> = (data: T) => void;

export function useNuiEvent<T = any>(type: string, handler: Handler<T>) {
  useEffect(() => {
    const listener = (e: MessageEvent) => {
      const msg = e.data;
      if (!msg || typeof msg !== "object") return;
      if (msg.type !== type) return;
      handler(msg);
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, [type, handler]);
}
