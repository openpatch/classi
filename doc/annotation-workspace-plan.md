# Annotation workspace and lesson results

Proposed feature plan. The first classroom release should let a teacher show
student work, mark it up, keep an editable copy if desired and produce a file
for manual LMS upload. Everything should work offline.

## Current implementation

- Open a PDF, PNG or JPEG attachment and choose **Annotate**. Use the hand
  to pan and zoom, then select the pen, highlighter or eraser. The eraser
  cuts through strokes or removes whole ones, chosen beside it. It has its
  own size, and a circle shows where it will erase.
  Undo and redo follow edits across pages.
- New pen strokes round small corners and respond to stylus pressure when
  available. Flip a compatible pen or hold its primary barrel button to
  erase. Enable **Stylus mode** (offered when a stylus is first detected,
  remembered per device) so the pen draws with the current tool while
  fingers pan and zoom like the hand tool. Without it, switch to the hand
  tool to navigate with touch. The mouse wheel scrolls and Ctrl+wheel zooms
  with any tool.
- **Shapes** draws lines, arrows, rectangles and ellipses by dragging. Nearly
  level or diagonal lines, squares and circles snap. Holding the pen or
  highlighter still for a moment at the end of a stroke straightens a line;
  a large freehand rectangle or ellipse becomes a clean one. The first undo
  brings the freehand stroke back. Shapes are saved as ordinary strokes.
- **Pointer** leaves a red trail that fades by itself and is never saved.
- Choose **Insert image** for PNG, JPEG or WebP files, or paste a clipboard
  image with Ctrl+V (⌘V on Mac). The file picker opens on the main window.
  The new image is selected: drag it to move it or drag the corner handle
  to resize it. Select the pen to write over it. Classi stores a still PNG up to 1800 pixels on the
  longer side in the editable copy and includes it in flattened exports.
- **Select** picks up strokes and images: tap one, or draw a lasso around
  strokes. Drag the selection to move it, drag its corner handle to resize
  it, tap a color to recolor its strokes, or use Delete and Ctrl+D (also
  in the popup). **Vertical space** pushes everything that starts below
  the pointer down, or pulls it up when dragging upwards.
- One slim bar of icons spans the lower edge: tools first, then a gap, then
  undo, pages and menus. Narrow windows split it into two rows. The bar has
  its own space and never covers the page.
- Pressing a tool selects it and opens its settings above the button: colors,
  line widths, shapes or eraser modes. Drawing or pressing the tool again
  closes them. A line under the pen, highlighter and shape icons shows the
  color. With **Select**, colors and actions appear once something is selected.
- **More → Large controls for the board** enlarges the icons, by default in
  the separate window. The bar can move to the left or right edge if the
  window is tall enough. **Hide tools** leaves a single button that brings
  it back. Size and position are remembered per device; choices made in the
  separate window are stored when the drawing returns to Classi.
- **New page** in the bar shows the papers to choose from, with the one used
  last highlighted. The page number opens pictures of all pages with their
  annotations.
- The pin beside the colors keeps the current color in the bar. A pinned
  color is one tap away with every tool. Pins are remembered per device.
- Separate windows follow the theme and title bar colors of the main window.
- Two fingers always pan and zoom: a second finger drops the stroke the
  first finger started. A flat hand or fist erases with its contact size
  on boards whose touch driver reports contact sizes (not every board
  does); in stylus mode only a hand that lands flat erases.
- PDFs show previous/next page (by row in two columns), the page number
  (tap for pictures of all pages) beside the tools, and fit to width under **More**. The page
  menu inserts boards, moves pages, clears a page's annotations or removes
  a page from the copy. Page changes share the ink undo history. Removed
  pages keep their ink and stable number, so undo restores them.
- In Lesson Mode, open the attachments folder and choose **Whiteboard**.
  In a PDF or whiteboard, **Insert page after current page** adds a blank,
  squared, ruled or dotted landscape page after the page in view.
- Choose **Show two columns** under **More** to annotate consecutive
  pages side by side. With the hand tool, tap a worksheet and choose **Add
  whiteboard beside this page**. The worksheet moves to the left and the new
  board appears on the right. Paste targets the last page touched in the
  current row. The separate window keeps your layout. Editable copies keep
  board pairings, which appear when you switch back to two columns. Single
  column view and PDF export keep the original page order with boards at
  the end.
- The download button exports all PDF pages as a flattened PDF, or a single
  image as a PNG. Desktop uses Save as and mobile opens the share sheet.
  The original stays unchanged. Exported PDF pages are raster images and
  lose searchable text.
- **Save editable copy in Classi** creates a second attachment in the same
  location. New whiteboards belong to the current lesson. Look for the pen
  icon to reopen a copy. Use the existing attachment edit action to rename it.
  The editor autosaves after a short pause and flushes pending changes when
  you go back. Closing without saving a new drawing leaves no editable copy.
- Schema 40 adds a nullable versioned JSON field to the encrypted attachment
  row. Copies share the original encrypted media and keep their own ink and
  appended board templates. Boards keep stable page numbers after the source
  pages; `order` lists the shown pages in display order (format version 2,
  written only when pages were inserted, moved or removed). Deleting the original leaves the
  copies usable.
  Undo history lasts only for the current editing session. A stale save
  reports a conflict and leaves the drawing available for export.
- On desktop, select **Open in separate window** in the annotation toolbar.
  Drag the editor onto an extended display or share that window alone. The
  main window returns to the underlying lesson or library. Use **Blank board**
  and **Resume board** on the laptop. Select **Bring back to Classi** or close
  the editor window to return with the current drawing and undo history.
  Classi supports one detached editor at a time alongside the exam preview.
- Save important work before locking Classi, changing libraries or quitting.
  These actions close the detached editor and can discard unsaved strokes.
  Camera capture and privacy masks are still planned.

## Classroom workflow

1. Open **Present and annotate** beside the attachments action in Lesson Mode.
   On desktop, optionally choose **Open in separate window** to keep the
   seating plan visible and interactive on the laptop.
   Start on a blank screen. Choose a PDF, image, camera or whiteboard.
   Also offer **Annotate** in the PDF and image attachment viewer.
2. Open a worksheet, import a scan, or preview a document camera. For live
   input, freeze the frame before drawing. The paper can then be removed.
   Review the page privately and crop or mask names before showing it.
3. Draw, pan, zoom and switch pages. Keep the current capture as a page,
   resume the camera for another solution, or insert a whiteboard page.
   Never silently replace a marked-up page when resuming live view.
4. Save an editable document to the current lesson, group, student or general
   library. A temporary session can also be exported or discarded without
   saving. Ask before discarding unsaved work.
5. Choose **Export lesson results**, select and order pages, preview exactly
   what will be shared, and save a PDF. Upload the file manually.

## Workspace behavior

- Keep the page central, with a collapsible toolbar, page counter, thumbnails,
  undo and redo. Provide full screen, fit page, fit width and a quick blank
  screen action. After blanking, require an explicit action to resume.
- Start with pen, translucent highlighter, whole-stroke eraser, color and
  thickness. Support mouse, stylus and touch. In pen-only mode, fingers
  navigate. Offer an explicit draw mode for touch-only devices. Test pressure
  and palm rejection on hardware before promising support.
- Support blank, ruled, squared and dotted pages. Allow inserting, duplicating,
  rotating, reordering and removing pages without changing the source.
- Accept PDF, PNG and JPEG files from scanner software through the existing
  file picker. Treat a scanner that produces files separately from a camera
  that streams video. Direct scanner drivers and wireless phone streaming
  are outside the first release.
- For cameras, provide device selection, live preview, freeze, rotate, crop,
  keep, retake and resume. Capture stills only. Stop streaming on lock,
  backgrounding, disconnect and exit. Keep existing pages on camera failure.
  Offer file import when a camera is unavailable or permission is denied.

## Optional desktop windows (first desktop release)

Share window creation, focus, full screen, return and lock handling between
the annotation editor and the exam PDF viewer. Keep in-app viewing available.
Treat grading documents as private. Never reuse a presentation window or its
remembered display position for an exam preview.

### Exam PDF preview while grading

- Offer **Open in separate window** from the exam PDF preview and directly
  from the grading screen's rubric and solution actions. Support the task
  sheet from the exam overview through the same `openExamDocument` flow.
- Open a read-only, resizable preview on the teacher's display. Allow it to
  sit beside the points grid or move to a second private monitor. Keep the
  grading form active and preserve pending scores and keyboard focus on return.
- Keep the preview on the same page and zoom while moving between students
  taking the same paper. If the paper or variant changes, clear the old
  reference and offer the matching PDF. Never leave a stale solution visible
  when the new document is missing.
- Closing the preview leaves grading open. Hide private PDFs on lock and
  close them on library switch or sign-out. Verify that opening a solution
  during a smartboard session leaves the shared content unchanged.

### Smartboard annotation window

- Keep the embedded editor as the default. Offer **Open in separate window**
  at launch and **Move to separate window** during editing. Open a movable,
  independently resizable editor that can go full screen on the smartboard.
  The teacher can also share just this window through a screen-sharing tool.
  Mirroring the whole laptop display would expose Lesson Mode.
- Keep Lesson Mode open and interactive on the laptop. Preserve the selected
  lesson, seating plan and scroll position. Taking attendance or recording a
  grade must leave the board unchanged. Switching focus between Classi
  windows must not count as leaving the app or interrupt a live camera.
- Allow drawing, erasing, undo, zoom and page navigation directly on the
  smartboard. A board that only receives a video feed needs a separate input
  device for drawing. Keep private navigation, file selection, save and export
  dialogs on the laptop. Use a neutral window title and show only pages
  selected for presentation. Preview new captures on the laptop first.
- Provide **Blank board**, **Resume** and **Bring back** in the main window.
  Keep a single editing session and one owner for persistence. Moving the
  editor must retain pending edits, undo history, current page and zoom.
  Closing the board window returns the workspace to the laptop without
  closing Lesson Mode or discarding work.
- Blank on lock or display disconnect, stop live capture and require explicit
  resume. Test reconnects, changes in display scaling and application shutdown
  with unsaved edits. Verify private dialogs never appear on the board.

## Data and rendering

- Build one Flutter editor for all sources. Start with pdfrx page overlays
  for PDFs and a shared CustomPainter for ink. Validate mixed page navigation
  early. A shared page list with individually rendered PDF pages is a fallback
  if the viewer cannot interleave captures and whiteboards.
- Store points in unrotated page coordinates with page dimensions, tool,
  color, width and optional pressure. Map through a single invertible transform
  for crop, rotation, zoom and pan. Reuse the page geometry for export.
  Render only visible pages and bound the decoded image cache.
- Keep source bytes immutable. A saved workspace owns an ordered list of
  pages. Each page refers to a source and page number or a whiteboard
  template, plus its transform, masks and editable strokes. Use a versioned
  format with stable page identifiers. Keep independent workspaces for
  different groups using the same worksheet.
- Reuse Classi's encrypted attachment store for imported and captured media.
  Keep workspace metadata and page edits in the encrypted Drift database.
  Reuse attachment scope conventions, including group and date for lessons.
  Keep source references independent of the original attachment's lifetime.
  Test deletion and cleanup so removing a worksheet cannot break a saved
  lesson or retain orphaned student data.
- Temporary sessions stay in memory until Save. Explain that closing or
  crashing can lose unsaved work. Once saved, autosave changed pages after
  completed edits, flush on navigation and show pending or failed saves.
  Large sessions should prompt to save before exhausting memory.
- Include schema migrations, indexes, update timestamps, backup, restore
  and sync registration. Test concurrent edits on two devices. Preserve a
  recoverable copy for competing same-page edits and resolve order conflicts
  without losing pages. Verify referenced files after restore and sync.

## Export contract

- Default to one flattened PDF with visible annotations, all current pages
  selected and a preview. Allow selected pages from multiple lesson documents,
  manual ordering, a filename and a quality setting. Never automatically
  include student records or every file attached to a lesson.
- Offer PNG and clipboard copy for a single page. Provide Save as and native
  Share where supported. Keep the existing original-file export separate.
  No LMS accounts, APIs, course mapping or automatic uploads.
- For the first release, render each page into a fresh image before PDF
  assembly. Apply crop and opaque privacy masks to the output pixels, exclude
  hidden content, and omit source files, text layers, metadata and Classi
  records. Masks remain active even when ordinary ink is hidden. Explain
  that the original remains accessible inside Classi. A pen stroke or
  highlighter is not a privacy mask.
- Raster output loses selectable text. Compare handwriting readability,
  output size and peak memory on long documents before choosing defaults.
  Render pages sequentially, support cancellation, clean temporary files and
  clearly flag that shared files leave Classi's encrypted storage.

## Delivery sequence and acceptance checks

| Phase | Deliverable | Ready when |
| --- | --- | --- |
| 0 | Hardware and rendering prototype | Prototype two independent windows on the teaching OS. Test smartboard input, focus changes, lock and camera or scanner. Ink stays aligned on a rotated PDF after zooming, and a sample export matches the screen. |
| 0a | Shared desktop window support and exam preview | Open a rubric beside grading, enter points and advance to another student without losing the PDF position. Test variant changes, lock and closing the preview. |
| 1a | Temporary editor | Import a scanned image or PDF, mark it up, undo, add a board page and export a flattened PDF or PNG offline. |
| 1b | Optional smartboard window | Draw on the full-screen board while updating attendance from the laptop seating plan. Verify privacy, blanking, disconnect and return with undo intact. |
| 2 | Editable library documents | Save from Lesson Mode, reopen, edit and restore from backup. Two groups can annotate the same source independently. |
| 3 | Camera and presentation | Freeze two solutions, annotate each, resume live view and recover from unplugging the camera. Verify full screen, blanking and lock behavior. |
| 4 | Lesson results and release testing | Combine selected mixed pages, reorder, preview, save, share and copy. Verify masks, file size, readability and no private metadata in an independent viewer. |
| 5 | Follow-up improvements | Prioritize side-by-side comparison, perspective correction, brightness controls, shapes, text and lasso selection based on classroom trials. |

For a file-producing scanner, phases 1a through 2 already support classroom use.
For a live document camera, validate capture in phase 0 and bring phase 3
forward if live presentation is the primary workflow.

Add unit tests for transforms, stroke history, serialization, migrations and
export selection. Add widget tests for tool switching, gestures, save errors
and discard prompts. Run physical-device checks on Android, Linux, Windows
and macOS, recording which camera, clipboard, sharing and display capabilities
work on each. Include localization, accessible controls and keyboard shortcuts.

## Decisions for the prototype

- Identify the actual scanner or camera model, connection and teaching OS.
- Check whether the board uses an extended desktop or single-window casting,
  and whether touch and pen events reach the teaching computer. Validate
  window creation and input routing on Linux, Windows and macOS.
- Collect representative worksheets and an acceptable upload size. Use them
  to set export resolution and decide whether preserving PDF text is worth
  a later export path for unmasked pages.
