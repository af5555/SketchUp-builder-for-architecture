# Sample command for Codex SketchUp Bridge.
# Copy this file into ../commands while SketchUp bridge is listening.

root = Sketchup.active_model.active_entities.add_group
root.name = 'Codex demo - courtyard'
ents = root.entities

CodexSUBridge.make_box('paving base', 0, 0, 0, 20, 14, 0.12, 'warm concrete', [188, 180, 164], ents)
CodexSUBridge.make_box('reflecting pool', 7.2, 4.4, 0.13, 5.6, 3.2, 0.08, 'water blue', [78, 143, 176], ents)

CodexSUBridge.make_wall('north low wall', 0, 14, 20, 14, 1.4, 0.24, 'light plaster', [230, 226, 216], ents)
CodexSUBridge.make_wall('west low wall', 0, 0, 0, 14, 1.1, 0.24, 'light plaster', [230, 226, 216], ents)
CodexSUBridge.make_wall('east seat wall', 20, 1.2, 20, 12.8, 0.55, 0.45, 'stone grey', [142, 146, 145], ents)

4.times do |i|
  x = 3.2 + i * 4.5
  CodexSUBridge.make_cylinder("pergola column #{i + 1}A", x, 2.1, 0.12, 0.16, 2.7, 24, 'dark timber', [82, 62, 45], ents)
  CodexSUBridge.make_cylinder("pergola column #{i + 1}B", x, 5.1, 0.12, 0.16, 2.7, 24, 'dark timber', [82, 62, 45], ents)
  CodexSUBridge.make_box("pergola beam #{i + 1}", x - 0.18, 1.85, 2.82, 0.36, 3.5, 0.22, 'dark timber', [82, 62, 45], ents)
end
CodexSUBridge.make_box('long timber beam west', 2.8, 1.8, 2.95, 14.2, 0.24, 0.24, 'dark timber', [82, 62, 45], ents)
CodexSUBridge.make_box('long timber beam east', 2.8, 5.25, 2.95, 14.2, 0.24, 0.24, 'dark timber', [82, 62, 45], ents)

[[3.0, 11.0], [6.0, 10.2], [14.0, 10.8], [17.0, 9.6]].each_with_index do |xy, index|
  x, y = xy
  CodexSUBridge.make_cylinder("tree trunk #{index + 1}", x, y, 0.12, 0.13, 1.4, 16, 'trunk brown', [101, 74, 48], ents)
  CodexSUBridge.make_cylinder("tree canopy #{index + 1}", x, y, 1.5, 0.95, 0.8, 32, 'soft green', [87, 138, 92], ents)
end

CodexSUBridge.set_camera([24, -18, 12], [9.5, 7, 1.2])

