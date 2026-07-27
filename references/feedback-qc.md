# Feedback And Quality Control

Use this when a SketchUp bridge can execute Ruby and return screenshots/reports. The goal is to catch issues a front-view-only process misses.

## Staged Feedback Protocol

When a `sketchup_bridge` exists, treat the bridge as a live modeling loop, not just a final renderer.

For complex models, execute small command files one at a time:

1. `00_datums`: optional axes, levels, guide planes, bounding boxes.
2. `01_site_base`: terrain, paving, plinths, pads, curbs.
3. `02_structure`: posts, walls, frames, beams, roofs.
4. `03_surfaces`: panels, facade planes, water planes, beds, deck surfaces.
5. `04_connections`: caps, shoes, brackets, trims, returns, overlaps.
6. `05_details`: screens, furniture, plants, text, reliefs, graphics.
7. `06_qc_repair`: gap repair, side returns, contact caps, standoffs, camera scenes.

Queue discipline:

- Queue only the next stage, then wait for `processed` or `failed`.
- Inspect SketchUp's live display or the returned report/images before writing the next stage.
- If the bridge stops moving files, leave the remaining stages unqueued.
- Do not hide multiple stages behind a single wrapper command.
- Do not make a stage command `load` another command file that immediately builds the whole model.

Stage sizing:

- Prefer visible, reviewable increments over one large command.
- A good stage changes one construction layer: massing, structure, openings, connections, details, or repair.
- Split dense detail work, repeated planting, furniture, text, or facade ornament into more stages when performance is uncertain.

Each step should be safe to rerun by deleting/replacing its own named group, and each step should leave the model intelligible if work stops there.

## Required Views

For any model beyond a rough massing, inspect:

- front/presentation view
- left side view
- right side view
- plan/top view
- axonometric overview
- close-up at one or two suspected connection nodes

If only one screenshot can be returned, choose axonometric for overview, then generate side views for QA when gaps are likely.

## Report Fields

When possible, write a text report with:

- step id and timestamp
- generated group names
- bounding box dimensions in meters
- entity counts by type
- screenshot paths
- warnings: floating candidates, large host offsets, missing support groups, z-fighting risks

## Visual Review Questions

Ask these after reading feedback:

- Does the model match the reference silhouette?
- Are the largest proportions plausible?
- Are supports visibly carrying the upper parts?
- Are panels framed or capped?
- Are front-facing details attached from the side?
- Are there large air gaps at bases, roofs, text, ornaments, rails, or screens?
- Are there accidental old models or default figures in the view?
- Is the camera hiding problems by viewing only from the front?

## Repair Patterns

Use a repair step instead of regenerating everything when possible:

- move hosted details closer to their host plane
- add rear spacer blocks behind medallions or signs
- add bottom/top/side trims that overlap panels
- add shoe plates under posts
- add brackets under cantilevered pieces
- add side returns to thin panels
- add rails that capture slats/lattice members
- add coping/caps over walls, basins, and seats

Make repair groups explicit, e.g. `06 contact caps and gap repair`, so users can inspect or delete them.
