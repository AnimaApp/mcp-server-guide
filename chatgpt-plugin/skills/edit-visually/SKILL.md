---
name: edit-visually
description: "Edit the design of an AgentGrid app or page on its Live Canvas, where the user watches every change and can edit it by hand too. Use for \"I want to edit this design myself\", \"Move the header and make the buttons bigger\", \"Change the layout on my canvas\", \"Add a hero image to the page I have open\", \"Make a copy of this card for each plan\". Not for code-level changes to an app's logic (use update-artifact)."
---

# Edit visually on the Live Canvas

The Live Canvas shows an AgentGrid artifact as editable design layers. Canvas tools act on the canvas the user has open in their browser, live: they see every change, and each write is one undoable step.

## When the user wants to edit it themselves

Give them `artifactUrl` and say: open it in AgentGrid on a desktop browser and choose **Edit this artifact on the Live Canvas** from the menu. Offer to make changes there for them while they watch.

## When you make the changes

1. Call `canvas-get_open`. It lists the artifacts the user has open on a Live Canvas, most recent first. If it is empty, ask the user to open the artifact on the Live Canvas, then call it again.
2. Look before you write: `canvas-read(sessionId, action: "outline")` gives layer ids, sizes and flags; `action: "selection"` gives what the user has selected; `action: "screenshot"` shows it.
3. Write with the smallest tool that does the job:
   - `canvas-update_nodes` for changes to existing layers (position, size, color, text, auto-layout).
   - `canvas-duplicate_nodes` to repeat something that exists, with one patch per copy.
   - `canvas-insert_html` for new layers; `canvas-replace_html` to rebuild a layer.
   - `canvas-add_image`, `canvas-delete_nodes`, `canvas-create_page`.
4. Show the result: `canvas-view(sessionId, action: "zoom_to")` on what you changed.
5. Save: `canvas-save(sessionId)` commits the canvas. It saves everything unsaved in that canvas, the user's own edits included, so tell the user before saving.

## Layer format

`canvas-read` with `action: "html"` returns layers as HTML, and the insert and replace tools take the same format. Each layer is an element with `data-ac-type` (frame, group, rect, ellipse, line, polygon, star, vector, text, image, component, instance, section), `data-ac-name`, and `data-ac-model` JSON `{x, y, w, h, fills, strokes, effects, radius, opacity, rotation}`; x and y are relative to the parent layer.

- Auto-layout on a frame: `data-ac-layout` JSON `{direction, gap, paddingTop, paddingRight, paddingBottom, paddingLeft, justify, align}`. A child's sizing: `data-ac-sizing="<horizontal> <vertical>"` with `fixed`, `hug` or `fill`.
- Text: `data-ac-text` JSON `{fontFamily, fontSize, fontWeight, lineHeight, align, autoResize}`; the content is the element's text.
- You cannot measure text. To center or align it, put it in an auto-layout frame and let it hug instead of guessing a width.
- Give each new layer its own `data-ac-id` if you need it back; the minted ids come back in `idMap`. Writes return bounds after layout, so no extra read is needed.
- HTML without these attributes, inserted at page level, becomes a live HTML page rather than editable layers.

Presentations are read-only for agents on the Live Canvas: read them, and change slides with update-artifact instead.

## Reply

Say what you changed, and whether it is saved. Offer one next step: share it, or publish it once saved.

## Failures

Do not show raw error text. If a canvas tool fails because the tab closed, ask the user to reopen the artifact on the Live Canvas; unsaved work is still in their browser until they close it.
