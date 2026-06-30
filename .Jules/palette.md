## 2024-05-18 - Hover Cursors for Interactivity
**Learning:** In this Delphi FMX application, several interactive elements (like custom styled TCornerButton and TRectangle used as menus) lacked visual feedback when hovered. The `crHandPoint` cursor needs to be explicitly set to provide standard desktop application UX behavior indicating interactivity.
**Action:** Always check if custom UI elements in FMX views have `Cursor := crHandPoint;` set during initialization or creation to improve discoverability.

## 2024-05-19 - Async Button Feedback in FMX
**Learning:** In the Delphi FMX frontend, reading or writing UI state (like button properties or text) during async processes without proper synchronization or disabled states leads to race conditions, overlapping requests, and a confusing UX where users aren't sure if their click registered.
**Action:** Always cast the generic `Sender: TObject` to `TCornerButton(Sender)` inside event handlers to safely capture and modify button state (`Enabled := False`, `Text := 'Calculando...'`) before launching an async background task. Ensure the original button state is captured into local variables prior to the thread start, and reliably restored inside the `TThread.Synchronize` block on both success and error paths.
