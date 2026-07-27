---
name: sketchup-arch-landscape-modeling
description: Generate, iterate, and quality-check SketchUp models for architecture and landscape design using Ruby scripts, image/text intent interpretation, construction constraints, component templates, staged live bridge execution, and multi-view feedback. Use when Codex needs to build or revise SketchUp architectural/landscape models from reference images, sketches, site plans, dimensions, design descriptions, or requests involving buildings, facades, courtyards, parks, plazas, streetscapes, signage, pavilions, pergolas, walls, terrain, planting, water features, furniture, or other built-environment elements.
---

# SketchUp Architecture And Landscape Modeling

## Core Rule

Model like a builder, not like a collage tool.

Before generating visible detail, define datums, support logic, host surfaces, attachment offsets, overlaps, and component names. Every visible element must be one of:

- structural or load-bearing
- a hosted surface or enclosure
- an attached trim, cap, rail, infill, panel, decal, relief, or fixture
- contextual landscape/site material

Avoid free-floating geometry unless it is intentionally suspended and has a modeled hanger, bracket, cable, spacer, or standoff.

## Workflow

1. Parse the reference and user intent.
   - Identify object type, scale, main viewpoint, primary forms, structural supports, panels, openings, ornament, materials, and site context.
   - If dimensions are missing, choose plausible meters-based assumptions and state them briefly.

2. Create a modeling contract before coding.
   - Set units in meters.
   - Define axes, front/back direction, ground level, base/top levels, panel thicknesses, facade planes, and major component groups.
   - Define anchor relationships such as `post.bottom = plinth.top`, `sign.face = frame.inner_plane`, `text.y = host.face_y - relief_depth`, `trim overlaps panel edge by 20mm`.

3. Use live staged bridge execution when available.
   - If a local `sketchup_bridge/commands` folder exists, non-trivial models MUST be built through multiple small Ruby command files, one visible stage at a time.
   - Do not queue a full model script that builds site, structure, openings, details, landscape, cameras, and export/save in one pass unless the user explicitly asks for a single batch or the object is very small.
   - After each command, wait for the bridge to move it to `processed` or `failed`, then inspect the live SketchUp result or available feedback before queuing the next command.
   - If a command remains in `commands`, the bridge status stops updating, or SketchUp appears unstable, stop queuing new work and report the stage that last completed.

4. Build in construction order, one stage per command.
   - `00_datums`: axes, levels, bounding boxes, rough reference guides.
   - `01_site_base`: terrain, paving, plinths, pads, retaining edges.
   - `02_structure`: major walls, columns, frames, beams, roofs.
   - `03_surfaces`: facade panels, glazing host planes, deck surfaces, beds.
   - `04_connections`: caps, shoes, trims, returns, brackets, overlap lips.
   - `05_details`: screens, furniture, plants, lights, signage, text, reliefs.
   - `06_qc_repair`: gap repair, side returns, contact caps, standoffs, camera scenes.
   - Ornament and text remain last, always attached to a host or supported by spacers.

5. Keep every stage rerunnable and local.
   - Each command should delete/replace only its own named stage group.
   - Each command should leave the model in a useful visible state if execution stops there.
   - Do not `load` or depend on another command file that has top-level side effects such as `run_all`; shared helpers must define methods only.
   - Avoid bundling save/export operations with geometry-building commands; perform them only after the live model is stable or when explicitly requested.

6. If no bridge is available, create a `.rb` script and explain how to run it in SketchUp.
   - Still structure the script as stage methods so it can later be split into bridge commands.

## Required Checks

Run these checks mentally and, when the bridge supports it, with feedback images/reports:

- no unsupported floating objects
- base/support contact is visible from side views
- hosted details touch, overlap, recess into, or have standoffs from their host
- roofs, beams, signs, and panels have thickness and side returns
- frames cover panel edges instead of merely sitting beside them
- no obvious gaps at plinth/post/panel/roof junctions
- no z-fighting from coplanar faces
- model reads correctly from front, both sides, top/plan, and axon views
- groups are named by component and stage
- materials distinguish structure, surface, trim, ornament, planting, water, and ground

## Reference Loading

Load only the reference needed for the current task:

- Read `references/modeling-constraints.md` when generating or fixing geometry that must not detach, float, gap, or z-fight.
- Read `references/component-patterns.md` when choosing architecture/landscape component templates and anchor rules.
- Read `references/feedback-qc.md` when using staged bridge execution, screenshots, reports, or model QA loops.
- Read `references/sketchup-ruby-patterns.md` when writing reusable Ruby helper code or command scripts.

## Output Standards

For code, prefer parameterized Ruby helpers over one-off coordinate piles. Use meters in the design contract, convert to SketchUp inches at the boundary, group related geometry, and name objects clearly.

For user communication, report assumptions, the current stage, what was generated, what feedback showed, and the next correction. Keep model-quality issues visible; do not hide gaps or detached components behind a good front-view screenshot.
