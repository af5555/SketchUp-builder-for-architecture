# SketchUp Ruby Patterns

Use these implementation patterns when writing command scripts.

## Helpers

Prefer a small helper layer:

```ruby
INCHES_PER_METER = 39.37007874015748

def m(value)
  value.to_f * INCHES_PER_METER
end

def pt(x, y, z)
  Geom::Point3d.new(m(x), m(y), m(z))
end
```

Use meters in all design parameters. Convert only through `m`.

## Grouping

Group by construction stage and component:

```ruby
root = Sketchup.active_model.active_entities.add_group
root.name = 'project name'

stage = root.entities.add_group
stage.name = '02 structure'
```

For rerunnable steps, find and erase the previous same-named group before adding a replacement.

## Boxes And Prisms

Use rectangular boxes for robust early massing. Use prism helpers for shaped facades, roof eaves, screens, and landscape beds.

For a face extruded along height:

```ruby
face = group.entities.add_face(points)
raise 'Could not create face' unless face
face.reverse! if face.normal.z < 0
face.pushpull(m(height))
```

For front-facing decorative shapes, create the face in the XZ plane and extrude in Y. Check normal direction before `pushpull`.

## Materials

Create named materials once and reuse them. Use material names that explain role, not just color:

- `warm golden metal`
- `dark stone plinth`
- `white sign panel`
- `planting green`
- `water surface`
- `raised black text`

## Text

`entities.add_3d_text` can be useful for concept signage, but Chinese font availability varies. If text fails or looks wrong, use placeholder plaques or simple raised blocks and tell the user.

Text should be shallow raised relief on a host face. Avoid placing it far in front of panels.

## Bridge Execution

When a `sketchup_bridge` folder exists:

- write command `.rb` files into `sketchup_bridge/commands`
- read `sketchup_bridge/status.txt`
- read generated feedback images/reports when available
- move forward only after checking success or failure

Use unique filenames with timestamps. Do not overwrite user-created commands.

## Error Handling

Wrap large operations in SketchUp operations when working inside the plugin bridge if the bridge does not already do so. Let failing commands move to `failed` with logs when possible.

Keep repair scripts small and targeted so they can be rerun without rebuilding the entire model.

