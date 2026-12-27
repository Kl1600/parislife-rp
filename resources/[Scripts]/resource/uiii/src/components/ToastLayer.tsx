import { useEffect, useState } from "react";
import { AlertTriangle, Info, X } from "lucide-react";
import { useNuiEvent } from "./useNuiEvent";

interface Toast {
  id: number;
  message: string;
  variant: "danger" | "info";
  exiting: boolean;
}

const DISPLAY_MS = 10000; // reste visible au moins 10 secondes
const EXIT_MS = 300; // durée de l'animation de sortie

let toastIdCounter = 0;

export const ToastLayer = () => {
  const [toasts, setToasts] = useState<Toast[]>([]);

  useNuiEvent<{ message: string; variant?: "danger" | "info" }>("notification:show", (msg) => {
    if (!msg.message) return;
    const id = ++toastIdCounter;
    setToasts(prev => [...prev, { id, message: msg.message, variant: msg.variant || "info", exiting: false }]);
  });

  const dismiss = (id: number) => {
    // Déclenche l'animation de sortie, puis retire réellement l'élément
    // une fois l'animation terminée (au lieu de le faire disparaître d'un coup).
    setToasts(prev => prev.map(t => (t.id === id ? { ...t, exiting: true } : t)));
    setTimeout(() => {
      setToasts(prev => prev.filter(t => t.id !== id));
    }, EXIT_MS);
  };

  useEffect(() => {
    const freshToasts = toasts.filter(t => !t.exiting);
    if (freshToasts.length === 0) return;

    const timers = freshToasts.map(t =>
      setTimeout(() => dismiss(t.id), DISPLAY_MS)
    );
    return () => timers.forEach(clearTimeout);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [toasts.map(t => t.id).join(",")]);

  if (toasts.length === 0) return null;

  return (
    <div className="fixed top-14 left-1/2 -translate-x-1/2 z-[9999] flex flex-col items-center gap-2.5 pointer-events-none">
      {toasts.map(toast => (
        <div
          key={toast.id}
          className={`pointer-events-auto max-w-md w-max flex items-start gap-3 rounded-xl border bg-background/95 backdrop-blur-md px-4 py-3 shadow-2xl duration-300 ${
            toast.exiting
              ? "animate-out fade-out slide-out-to-top-3 zoom-out-95"
              : "animate-in fade-in slide-in-from-top-4 zoom-in-95"
          } ${
            toast.variant === "danger"
              ? "border-destructive/40 shadow-destructive/10"
              : "border-primary/40 shadow-primary/10"
          }`}
        >
          <span
            className={`flex items-center justify-center w-8 h-8 rounded-full shrink-0 ${
              toast.variant === "danger" ? "bg-destructive/15" : "bg-primary/15"
            }`}
          >
            {toast.variant === "danger" ? (
              <AlertTriangle className="w-4 h-4 text-destructive" />
            ) : (
              <Info className="w-4 h-4 text-primary" />
            )}
          </span>

          <span className="text-sm text-foreground leading-snug pt-1.5">{toast.message}</span>

          <button
            onClick={() => dismiss(toast.id)}
            className="ml-1 mt-1.5 text-muted-foreground hover:text-foreground transition-colors shrink-0"
          >
            <X className="w-3.5 h-3.5" />
          </button>
        </div>
      ))}
    </div>
  );
};
