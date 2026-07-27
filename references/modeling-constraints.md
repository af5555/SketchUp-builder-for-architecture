# Modeling Constraints

Use these constraints before and during SketchUp Ruby generation. They prevent the common failure where a front view looks correct but side views reveal floating, detached, or paper-thin objects.

## Datum Contract

Define these values early:

- `unit`: meters for design parameters; convert to SketchUp internal inches only in helper functions.
- `ground_z`: usually `0.0`.
- `front_y`: the presentation face direction.
- `host_face_y`: the front face plane of a panel, wall, sign, or facade.
- `base_top_z`: top of plinth, curb, podium, deck, or terrain pad.
- `panel_back_y`, `panel_front_y`, `panel_thickness`.
- `overlap`: default 0.02m to 0.05m for trim/caps.
- `clearance`: default 0.005m to 0.02m only where intentional.

## Attachment Rules

Do not place decorative geometry by visual coordinates alone. Give it a host:

- Text or raised graphics: attach to host face with shallow relief, e.g. `y = host_front_y - relief_depth`; add backing or emboss thickness.
- Flat signs: frame or standoff to a post/wall; avoid a free panel with no brackets.
- Plaques and medallions: add rear spacer, mounting plate, or recessed pocket.
- Planting illustrations or reliefs: put on a backing plaque, raised relief, or carved face.
- Roofs and beams: overlap or socket into posts by at least 20mm visually.
- Railings and slats: bottom rail touches base or has shoe plates; top rail captures slats.
- Panels in frames: frame overlaps panel edges, not just parallel beside them.
- Paving: tiles sit on a slab or terrain plane; water sits in a basin with wall thickness.

## Contact And Overlap

Use overlaps to avoid hairline visual gaps:

- vertical post bottom extends 10mm into plinth or has a shoe plate
- wall bottom extends 10mm below finished ground or has a base cap
- frame trims overlap panel edge by 20mm to 50mm
- roof cap overlaps support line by 30mm to 100mm
- raised text relief is 10mm to 30mm thick and starts at the host face

SketchUp does not require boolean union for all details, but the model should read as assembled. Overlap is often better than exact face-to-face contact for concept models.

## Anti-Gap Checklist

Check these from side and axon views:

- Are columns visibly seated on base objects?
- Does every facade panel have thickness or side returns?
- Does every front ornament touch a host surface or have a modeled spacer?
- Are roof and beam elements inserted into or capped over posts?
- Are open screens held by a perimeter frame?
- Are thin edge faces hidden by trims/caps where needed?
- Are texts and signs too far in front of the backing plane?

## Anti-Z-Fighting Rules

Avoid placing two faces exactly coplanar:

- For decals/relief, offset by 5mm to 20mm or give real relief thickness.
- For paving patterns, recess grooves or raise lines; do not draw coplanar colored faces.
- For panel seams, use shallow grooves/cuts or trim strips.

