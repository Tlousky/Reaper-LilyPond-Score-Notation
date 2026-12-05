export const title = "REAPER LilyPond Score Notation Lifecycle (Fixed)";

export const state = (v) => {
  if (v.phase === "idle") return "Idle";
  if (v.phase === "dirty") return v.scoreLen === "long" ? "Waiting to engrave (130 bars)" : "Waiting to engrave";
  if (v.phase === "compiling") return v.staleCompile ? "Engraving (selection changed)" : "Engraving in LilyPond";
  if (v.phase === "done_ready") return v.staleCompile ? "PNG pages ready (stale)" : "PNG pages ready";
  if (v.phase === "loaded") return v.scoreLen === "long" ? "Multi-page score displayed" : "Score displayed";
  return "Render error";
};

export const group = (v) => {
  if (v.phase === "idle" || v.phase === "dirty") return "Pending";
  if (v.phase === "compiling" || v.phase === "done_ready") return "Engraving";
  if (v.phase === "loaded") return "Ready";
  return "Error";
};

export const colors = {
  Pending: "orange",
  Engraving: "blue",
  Ready: "teal",
  Error: "pink",
};

export const step = (action, from, to) => {
  if (action === "StayLoaded") return null;
  if (action === "MarkDirty") return "MIDI or scope changes";
  if (action === "SwitchPreset") return "you switch instrument preset";
  if (action === "ToggleScoreLength") return to.scoreLen === "long" ? "you load a 130-bar track" : "you load a short track";
  if (action === "StartCompile") return "debounce ends, LilyPond starts";
  if (action === "ChangeTracksWhileCompiling") return "you toggle tracks mid-compile";
  if (action === "FinishCompileAtomic") return "LilyPond writes atomic .done and A4 PNG pages";
  if (action === "LoadTextures") {
    if (from.staleCompile) return "pages load, then re-engrave for new selection";
    return "GPU loads PNG pages and syncs playhead";
  }
  return action;
};
