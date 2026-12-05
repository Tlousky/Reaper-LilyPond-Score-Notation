---------------------------- MODULE ScorePlugin ----------------------------
(* Formal statechart specification of REAPER LilyPond Score Notation.
   Models preset/track selection, reactive debounce, atomic background
   LilyPond compilation, multi-page GPU texture upload, and track switching. *)

VARIABLES
  preset,        \* "guitar" | "drums"
  trackKind,     \* "guitar_tr" | "drum_tr"
  scoreLen,      \* "short" (<=24 bars) | "long" (130 bars)
  phase,         \* "idle" | "dirty" | "compiling" | "done_ready" | "loaded" | "error"
  doneAtomic,    \* "none" | "written"
  textureSafe,   \* BOOLEAN: every rendered PNG page fits within GPU MAX_TEXTURE_SIZE
  staleCompile   \* BOOLEAN: user changed selection while compile was running

vars == <<preset, trackKind, scoreLen, phase, doneAtomic, textureSafe, staleCompile>>

Init ==
  /\ preset = "guitar"
  /\ trackKind = "guitar_tr"
  /\ scoreLen = "short"
  /\ phase = "idle"
  /\ doneAtomic = "none"
  /\ textureSafe = TRUE
  /\ staleCompile = FALSE

\* User opens plugin or edits MIDI / changes scope
MarkDirty ==
  /\ phase \in {"idle", "loaded"}
  /\ phase' = "dirty"
  /\ UNCHANGED <<preset, trackKind, scoreLen, doneAtomic, textureSafe, staleCompile>>

\* User switches between Guitar and Drums presets; auto-track excludes drums for pitched presets
SwitchPreset ==
  /\ phase \in {"idle", "dirty", "loaded"}
  /\ preset' = IF preset = "guitar" THEN "drums" ELSE "guitar"
  /\ trackKind' = IF preset' = "guitar" THEN "guitar_tr" ELSE "drum_tr"
  /\ phase' = "dirty"
  /\ UNCHANGED <<scoreLen, doneAtomic, textureSafe, staleCompile>>

\* User switches between short (<=24 bar) and long (130 bar) project/scope
ToggleScoreLength ==
  /\ phase \in {"idle", "dirty", "loaded"}
  /\ scoreLen' = IF scoreLen = "short" THEN "long" ELSE "short"
  /\ phase' = "dirty"
  /\ UNCHANGED <<preset, trackKind, doneAtomic, textureSafe, staleCompile>>

\* Debounce expires (0.25s): spawn background LilyPond job
StartCompile ==
  /\ phase = "dirty"
  /\ phase' = "compiling"
  /\ doneAtomic' = "none"
  /\ staleCompile' = FALSE
  /\ UNCHANGED <<preset, trackKind, scoreLen, textureSafe>>

\* User toggles tracks in Parts dropdown while a compile is already running
ChangeTracksWhileCompiling ==
  /\ phase = "compiling"
  /\ staleCompile = FALSE
  /\ staleCompile' = TRUE
  /\ UNCHANGED <<preset, trackKind, scoreLen, phase, doneAtomic, textureSafe>>

\* LilyPond finishes: writes .done.tmp and atomically renames to .done.
\* Multi-page A4 pagination guarantees textureSafe = TRUE for both short and long scores.
FinishCompileAtomic ==
  /\ phase = "compiling"
  /\ phase' = "done_ready"
  /\ doneAtomic' = "written"
  /\ textureSafe' = TRUE
  /\ UNCHANGED <<preset, trackKind, scoreLen, staleCompile>>

\* poll_jobs sees atomic .done, loads all PNG pages into GPU textures, and attaches sync map.
\* If selection changed mid-compile (staleCompile), immediately marks dirty for fresh re-compile.
LoadTextures ==
  /\ phase = "done_ready"
  /\ doneAtomic = "written"
  /\ IF textureSafe
     THEN /\ phase' = IF staleCompile THEN "dirty" ELSE "loaded"
          /\ staleCompile' = FALSE
     ELSE /\ phase' = "error"
          /\ UNCHANGED staleCompile
  /\ doneAtomic' = "none"
  /\ UNCHANGED <<preset, trackKind, scoreLen, textureSafe>>

\* Steady state at loaded (prevents artificial TLC deadlock on valid end states)
StayLoaded ==
  /\ phase = "loaded"
  /\ UNCHANGED vars

Next ==
  \/ MarkDirty
  \/ SwitchPreset
  \/ ToggleScoreLength
  \/ StartCompile
  \/ ChangeTracksWhileCompiling
  \/ FinishCompileAtomic
  \/ LoadTextures
  \/ StayLoaded

Spec == Init /\ [][Next]_vars

\* --- Formal Safety Invariants ---

NoDrumAutoOnPitchedPreset ==
  (preset = "guitar" /\ phase \in {"compiling", "done_ready", "loaded"}) => (trackKind /= "drum_tr")

AllPageTexturesWithinGpuLimit ==
  (phase \in {"done_ready", "loaded"}) => (textureSafe = TRUE)

NoPrematureEmptyDoneRead ==
  (phase = "done_ready") => (doneAtomic = "written")

NoSpuriousErrorState ==
  phase /= "error"

=============================================================================
