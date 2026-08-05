# encoding: UTF-8
# Roadside sign small feature inspired by the user's reference image.
# Queue this file into sketchup_bridge/commands while Codex SketchUp Bridge is listening.

module CodexRoadSignFeature_20260611
  extend self

  FRONT_Y = -0.22
  MAIN_Y = -0.10

  def m(value)
    CodexSUBridge.m(value)
  end

  def pt(x, y, z)
    CodexSUBridge.pt(x, y, z)
  end

  def mat(name, rgb)
    CodexSUBridge.material(name, rgb)
  end

  def box(name, ents, x, y, z, width, depth, height, material_name, rgb)
    CodexSUBridge.make_box(name, x, y, z, width, depth, height, material_name, rgb, ents)
  end

  def xz_prism(name, ents, coords, y, depth, material_name, rgb)
    group = ents.add_group
    group.name = name
    face = group.entities.add_face(coords.map { |xz| pt(xz[0], y, xz[1]) })
    raise "Could not create face for #{name}" unless face

    face.reverse! if face.normal.y < 0
    face.pushpull(m(depth))
    group.material = mat(material_name, rgb)
    group
  end

  def xz_beam(name, ents, x1, z1, x2, z2, thickness, depth, material_name, rgb, y = FRONT_Y)
    dx = x2.to_f - x1.to_f
    dz = z2.to_f - z1.to_f
    length = Math.sqrt(dx * dx + dz * dz)
    return nil if length <= 0.001

    nx = -dz / length * thickness / 2.0
    nz = dx / length * thickness / 2.0
    coords = [
      [x1 + nx, z1 + nz],
      [x2 + nx, z2 + nz],
      [x2 - nx, z2 - nz],
      [x1 - nx, z1 - nz]
    ]
    xz_prism(name, ents, coords, y, depth, material_name, rgb)
  end

  def disc_xz(name, ents, x, z, radius, depth, material_name, rgb, y = FRONT_Y, segments = 48)
    group = ents.add_group
    group.name = name
    edges = group.entities.add_circle(pt(x, y, z), Y_AXIS, m(radius), segments)
    face = group.entities.add_face(edges)
    raise "Could not create disc for #{name}" unless face

    face.reverse! if face.normal.y < 0
    face.pushpull(m(depth))
    group.material = mat(material_name, rgb)
    group
  end

  def add_raised_text(name, ents, text, x, z, height, material_name, rgb, bold = true)
    group = ents.add_group
    group.name = name
    font = text.bytesize == text.length ? 'Arial' : 'SimHei'
    ok = group.entities.add_3d_text(
      text,
      TextAlignCenter,
      font,
      bold,
      false,
      m(height),
      0.0,
      0.0,
      true,
      m(0.018)
    )
    group.material = mat(material_name, rgb)
    rotation = Geom::Transformation.rotation(ORIGIN, X_AXIS, 90.degrees)
    translation = Geom::Transformation.translation(Geom::Vector3d.new(m(x), m(FRONT_Y - 0.035), m(z)))
    group.transform!(translation * rotation)
    ok
  rescue StandardError => e
    CodexSUBridge.log("Text failed for #{name}: #{e.class}: #{e.message}") if CodexSUBridge.respond_to?(:log)
    nil
  end

  def lotus_petal(name, ents, x, z, scale, material_name, rgb)
    coords = [
      [x, z],
      [x + 0.20 * scale, z + 0.08 * scale],
      [x + 0.48 * scale, z + 0.05 * scale],
      [x + 0.28 * scale, z - 0.10 * scale],
      [x + 0.06 * scale, z - 0.08 * scale]
    ]
    xz_prism(name, ents, coords, FRONT_Y - 0.05, 0.035, material_name, rgb)
  end

  def run
    model = Sketchup.active_model
    root = model.active_entities.add_group
    root.name = '路牌小品 - 创建文明城市'
    ents = root.entities

    # Main palette
    gold = ['warm golden metal / timber', [210, 158, 70]]
    dark = ['dark charcoal roof metal', [48, 52, 45]]
    white = ['warm white sign panel', [246, 244, 232]]
    grey = ['dark engraved stone', [72, 73, 68]]
    pale_grey = ['soft icon grey', [186, 195, 190]]
    black = ['ink black lettering', [40, 40, 36]]
    red = ['red seal accent', [190, 36, 28]]
    green = ['lotus leaf green', [91, 146, 94]]
    pink = ['lotus pink', [236, 128, 156]]
    pale_pink = ['lotus pale pink', [255, 205, 216]]
    lawn = ['planting green', [72, 128, 63]]
    flower = ['magenta flower strip', [183, 49, 132]]

    # Ground and planted foreground, echoing the reference image base context.
    box('thin lawn ground plane', ents, -0.55, 0.28, -0.04, 4.3, 1.25, 0.04, lawn[0], lawn[1])
    box('front flower band', ents, -0.55, -0.42, -0.02, 4.3, 0.24, 0.055, flower[0], flower[1])

    # Dark stepped plinth.
    box('left low stone plinth', ents, -0.18, -0.18, 0.00, 1.72, 0.46, 0.42, grey[0], grey[1])
    box('right tall stone plinth', ents, 1.54, -0.18, 0.00, 1.46, 0.50, 0.68, grey[0], grey[1])
    16.times do |i|
      x = -0.02 + (i % 8) * 0.19
      z = 0.10 + (i / 8) * 0.15
      xz_prism("left plinth engraved mark #{i + 1}", ents, [[x, z], [x + 0.055, z + 0.015], [x + 0.045, z + 0.085], [x - 0.01, z + 0.065]], FRONT_Y - 0.02, 0.01, 'subtle stone engraving', [105, 106, 100])
    end
    24.times do |i|
      x = 1.72 + (i % 6) * 0.18
      z = 0.09 + (i / 6) * 0.13
      xz_prism("right plinth engraved mark #{i + 1}", ents, [[x, z], [x + 0.052, z + 0.015], [x + 0.044, z + 0.075], [x - 0.01, z + 0.060]], FRONT_Y - 0.02, 0.01, 'subtle stone engraving', [105, 106, 100])
    end

    # Main sign body with a slight raised right top profile.
    main_panel = [
      [1.56, 0.60], [2.80, 0.60], [2.80, 4.34], [2.96, 4.42],
      [2.70, 4.30], [2.70, 4.02], [1.56, 4.02]
    ]
    xz_prism('warm white vertical sign face with stepped shoulder', ents, main_panel, MAIN_Y, 0.20, white[0], white[1])
    box('left gold trim of main sign', ents, 1.49, FRONT_Y, 0.66, 0.08, 0.08, 3.55, gold[0], gold[1])
    box('right gold trim of main sign', ents, 2.79, FRONT_Y, 0.66, 0.08, 0.08, 3.52, gold[0], gold[1])

    # Right upper roof cap: gold curved eave with dark underside.
    xz_prism('right dark under-eave swoop', ents, [[1.42, 4.28], [2.78, 4.28], [3.10, 4.46], [3.02, 4.26], [2.78, 4.12], [1.42, 4.12]], FRONT_Y - 0.04, 0.34, dark[0], dark[1])
    xz_prism('right golden upturned roof cap', ents, [[1.43, 4.42], [2.82, 4.42], [3.15, 4.56], [2.95, 4.44], [1.43, 4.52]], FRONT_Y - 0.08, 0.23, gold[0], gold[1])
    5.times do |i|
      x = 1.72 + i * 0.26
      box("small gold roof tooth #{i + 1}", ents, x, FRONT_Y - 0.10, 4.36, 0.045, 0.08, 0.16, gold[0], gold[1])
    end

    # Left timber frame and black roof forms.
    box('tall left gold post', ents, 0.26, -0.08, 0.42, 0.12, 0.24, 4.63, gold[0], gold[1])
    box('middle gold post', ents, 1.18, -0.08, 0.42, 0.12, 0.24, 4.22, gold[0], gold[1])
    box('inner gold upright at panel edge', ents, 1.45, -0.07, 0.68, 0.08, 0.22, 3.55, gold[0], gold[1])
    xz_prism('top left dark gabled roof', ents, [[0.05, 4.88], [0.80, 5.42], [1.72, 5.10], [1.72, 4.92], [0.82, 5.18], [0.12, 4.70]], FRONT_Y - 0.08, 0.42, dark[0], dark[1])
    box('small roof ridge block', ents, 0.78, FRONT_Y - 0.09, 5.25, 0.16, 0.36, 0.28, dark[0], dark[1])
    xz_prism('lower left dark roof', ents, [[-0.10, 2.78], [0.70, 3.26], [1.34, 3.06], [1.34, 2.86], [0.72, 3.02], [-0.02, 2.56]], FRONT_Y - 0.08, 0.42, dark[0], dark[1])

    # Upper decorative lattice frame.
    box('lattice left stile', ents, 0.48, FRONT_Y - 0.01, 3.30, 0.07, 0.08, 1.54, gold[0], gold[1])
    box('lattice right stile', ents, 1.30, FRONT_Y - 0.01, 3.30, 0.07, 0.08, 1.54, gold[0], gold[1])
    box('lattice top rail', ents, 0.48, FRONT_Y - 0.01, 4.78, 0.89, 0.08, 0.07, gold[0], gold[1])
    box('lattice bottom rail', ents, 0.48, FRONT_Y - 0.01, 3.30, 0.89, 0.08, 0.07, gold[0], gold[1])
    [
      [0.55, 4.66, 1.25, 4.12],
      [0.55, 4.28, 0.92, 3.95],
      [0.70, 4.68, 0.82, 3.52],
      [0.95, 4.68, 1.08, 3.55],
      [1.25, 4.58, 0.66, 3.72],
      [0.60, 3.52, 1.30, 4.32],
      [0.86, 3.34, 1.34, 3.84],
      [1.10, 4.68, 1.34, 4.44]
    ].each_with_index do |line, i|
      xz_beam("abstract city lattice line #{i + 1}", ents, line[0], line[1], line[2], line[3], 0.045, 0.055, gold[0], gold[1])
    end

    # Circular public icon.
    disc_xz('gold circular medallion ring', ents, 0.58, 2.66, 0.38, 0.075, gold[0], gold[1], FRONT_Y - 0.06, 64)
    disc_xz('soft grey circular medallion face', ents, 0.58, 2.66, 0.27, 0.095, pale_grey[0], pale_grey[1], FRONT_Y - 0.09, 64)
    disc_xz('left white person head', ents, 0.50, 2.78, 0.045, 0.035, 'white icon figure', [255, 255, 250], FRONT_Y - 0.14, 18)
    disc_xz('right white person head', ents, 0.66, 2.78, 0.048, 0.035, 'white icon figure', [255, 255, 250], FRONT_Y - 0.14, 18)
    xz_beam('left white person body', ents, 0.50, 2.72, 0.50, 2.50, 0.065, 0.035, 'white icon figure', [255, 255, 250], FRONT_Y - 0.14)
    xz_beam('right white person body', ents, 0.66, 2.72, 0.66, 2.48, 0.070, 0.035, 'white icon figure', [255, 255, 250], FRONT_Y - 0.14)
    xz_beam('person shared base gesture', ents, 0.42, 2.56, 0.74, 2.56, 0.042, 0.035, 'white icon figure', [255, 255, 250], FRONT_Y - 0.14)

    # Lower slatted frame.
    box('slat top gold rail', ents, 0.34, FRONT_Y, 1.20, 0.88, 0.08, 0.08, gold[0], gold[1])
    6.times do |i|
      x = 0.42 + i * 0.14
      height = 0.82 + (i % 2) * 0.12
      box("lower vertical gold slat #{i + 1}", ents, x, FRONT_Y - 0.01, 0.42, 0.055, 0.075, height, gold[0], gold[1])
    end

    # Stylized lotus and leaf artwork on the main panel.
    disc_xz('green lotus leaf base', ents, 1.87, 2.10, 0.24, 0.025, green[0], green[1], FRONT_Y - 0.09, 28)
    9.times do |i|
      angle = i * Math::PI * 2.0 / 9.0
      disc_xz("lotus leaf small hole #{i + 1}", ents, 1.87 + Math.cos(angle) * 0.10, 2.10 + Math.sin(angle) * 0.07, 0.018, 0.014, 'leaf cut shadow', [55, 102, 64], FRONT_Y - 0.13, 10)
    end
    xz_beam('green lotus stem', ents, 1.72, 1.90, 2.02, 1.42, 0.035, 0.020, green[0], green[1], FRONT_Y - 0.10)
    lotus_petal('large pink lotus petal', ents, 1.62, 1.34, 1.30, pink[0], pink[1])
    lotus_petal('pale lotus petal left', ents, 1.48, 1.22, 0.95, pale_pink[0], pale_pink[1])
    lotus_petal('pale lotus petal right', ents, 1.85, 1.23, 1.05, pale_pink[0], pale_pink[1])
    xz_beam('lotus fine black accent 1', ents, 1.69, 1.88, 1.83, 1.72, 0.018, 0.015, black[0], black[1], FRONT_Y - 0.13)
    xz_beam('lotus fine black accent 2', ents, 1.80, 1.82, 1.96, 1.62, 0.014, 0.015, black[0], black[1], FRONT_Y - 0.13)

    # Main vertical text, small English line, and red seal accents.
    ['创', '建', '文', '明', '城', '市'].each_with_index do |char, i|
      add_raised_text("main black Chinese character #{char}", ents, char, 2.34, 3.16 - i * 0.34, 0.30, black[0], black[1], true)
    end
    add_raised_text('small English slogan', ents, 'CREATE CIVILIZED CITY', 1.77, 2.70, 0.095, black[0], black[1], false)
    disc_xz('upper red seal dot', ents, 1.67, 2.92, 0.035, 0.025, red[0], red[1], FRONT_Y - 0.12, 18)
    disc_xz('lower red seal dot', ents, 1.67, 2.77, 0.035, 0.025, red[0], red[1], FRONT_Y - 0.12, 18)
    xz_beam('red vertical seal stroke', ents, 1.67, 2.70, 1.67, 2.61, 0.032, 0.020, red[0], red[1], FRONT_Y - 0.12)

    # Octagonal window ornament near the upper right of the white panel.
    oct = []
    8.times do |i|
      angle = Math::PI / 8.0 + i * Math::PI * 2.0 / 8.0
      oct << [2.36 + Math.cos(angle) * 0.31, 3.67 + Math.sin(angle) * 0.31]
    end
    xz_prism('gold octagonal city window frame', ents, oct, FRONT_Y - 0.08, 0.035, gold[0], gold[1])
    disc_xz('pale octagonal window backing', ents, 2.36, 3.67, 0.235, 0.026, 'pale blue window backing', [204, 225, 222], FRONT_Y - 0.115, 8)
    5.times do |i|
      z = 3.52 + i * 0.07
      xz_beam("octagonal window horizontal bar #{i + 1}", ents, 2.18, z, 2.54, z, 0.018, 0.016, gold[0], gold[1], FRONT_Y - 0.145)
    end
    4.times do |i|
      x = 2.23 + i * 0.08
      xz_beam("octagonal window vertical bar #{i + 1}", ents, x, 3.48, x, 3.84, 0.016, 0.016, gold[0], gold[1], FRONT_Y - 0.145)
    end

    # A few side thickness hints so the object reads as a physical small feature.
    box('right side return shadow', ents, 2.86, 0.06, 0.66, 0.08, 0.16, 3.44, 'soft side shadow', [210, 205, 190])
    box('left rear frame depth hint', ents, 0.18, 0.08, 0.50, 0.12, 0.22, 2.24, gold[0], gold[1])

    CodexSUBridge.set_camera([4.3, -7.0, 3.25], [1.45, 0.02, 2.55])
  end
end

CodexRoadSignFeature_20260611.run

