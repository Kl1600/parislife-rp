export const isGameEnv = () =>
  typeof (window as any).invokeNative === "function" || location.protocol === "nui:"

export const getResourceName = () => {
  try { return (window as any).GetParentResourceName
            ? (window as any).GetParentResourceName()
            : "resource" } catch { return "resource" }
}

const DEV_BASE = "http://localhost:5173/nui"

export async function fetchNui<T = any>(endpoint: string, data: any = {}): Promise<T> {
  const url = isGameEnv()
    ? `https://${getResourceName()}/${endpoint}`
    : `${DEV_BASE}/${endpoint}`

  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: JSON.stringify(data ?? {})
  })

  if (!res.ok) throw new Error(`[NUI] ${endpoint} -> ${res.status}`)
  // certains callbacks NUI renvoient rien → évite le .json() qui crash
  const text = await res.text()
  try { return JSON.parse(text) } catch { return undefined as unknown as T }
}
