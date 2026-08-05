# frozen_string_literal: true

require 'sketchup.rb'

module CodexSUBridge
  EXTENSION_NAME = 'Codex SketchUp Bridge'
  VERSION = '0.1.0'
  BRIDGE_ROOT = 'C:/Users/AFU/Documents/New project/sketchup_bridge'
  COMMAND_DIR = File.join(BRIDGE_ROOT, 'commands')
  PROCESSED_DIR = File.join(BRIDGE_ROOT, 'processed')
  FAILED_DIR = File.join(BRIDGE_ROOT, 'failed')
  LOG_DIR = File.join(BRIDGE_ROOT, 'logs')
  LOG_FILE = File.join(LOG_DIR, 'bridge.log')
  STATUS_FILE = File.join(BRIDGE_ROOT, 'status.txt')
  INCHES_PER_METER = 39.37007874015748
  TIMER_SECONDS = 1.0

  SAMPLE_COMMAND = <<~RUBY
    # Sample command generated for Codex SketchUp Bridge.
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
      CodexSUBridge.make_cylinder("pergola column \#{i + 1}A", x, 2.1, 0.12, 0.16, 2.7, 24, 'dark timber', [82, 62, 45], ents)
      CodexSUBridge.make_cylinder("pergola column \#{i + 1}B", x, 5.1, 0.12, 0.16, 2.7, 24, 'dark timber', [82, 62, 45], ents)
      CodexSUBridge.make_box("pergola beam \#{i + 1}", x - 0.18, 1.85, 2.82, 0.36, 3.5, 0.22, 'dark timber', [82, 62, 45], ents)
    end
    CodexSUBridge.make_box('long timber beam west', 2.8, 1.8, 2.95, 14.2, 0.24, 0.24, 'dark timber', [82, 62, 45], ents)
    CodexSUBridge.make_box('long timber beam east', 2.8, 5.25, 2.95, 14.2, 0.24, 0.24, 'dark timber', [82, 62, 45], ents)

    [[3.0, 11.0], [6.0, 10.2], [14.0, 10.8], [17.0, 9.6]].each_with_index do |xy, index|
      x, y = xy
      CodexSUBridge.make_cylinder("tree trunk \#{index + 1}", x, y, 0.12, 0.13, 1.4, 16, 'trunk brown', [101, 74, 48], ents)
      CodexSUBridge.make_cylinder("tree canopy \#{index + 1}", x, y, 1.5, 0.95, 0.8, 32, 'soft green', [87, 138, 92], ents)
    end

    CodexSUBridge.set_camera([24, -18, 12], [9.5, 7, 1.2])
  RUBY

  class << self
    def start
      ensure_dirs
      return UI.messagebox('Codex Bridge is already listening.') if running?

      @file_states = {}
      @timer_id = UI.start_timer(TIMER_SECONDS, true) { tick }
      log("Started v#{VERSION}. Watching #{COMMAND_DIR}")
      write_status('running')
      UI.messagebox("Codex Bridge started.\n\nWatching:\n#{COMMAND_DIR}")
    end

    def stop
      unless running?
        write_status('stopped')
        return UI.messagebox('Codex Bridge is not running.')
      end

      UI.stop_timer(@timer_id)
      @timer_id = nil
      log('Stopped.')
      write_status('stopped')
      UI.messagebox('Codex Bridge stopped.')
    end

    def running?
      !@timer_id.nil?
    end

    def tick
      return if @executing

      @executing = true
      ensure_dirs
      command_files.each do |path|
        next unless command_ready?(path)

        execute_file(path)
      end
    rescue StandardError => e
      log_error('Timer error', e)
      write_status("timer_error: #{e.class}: #{e.message}")
    ensure
      @executing = false
    end

    def command_files
      Dir.glob(File.join(COMMAND_DIR, '*.rb')).select { |path| File.file?(path) }.sort
    end

    def command_ready?(path)
      @file_states ||= {}
      stat = File.stat(path)
      signature = [stat.size, stat.mtime.to_f]
      previous = @file_states[path]
      @file_states[path] = signature
      previous == signature
    rescue StandardError => e
      log_error("Could not inspect #{path}", e)
      false
    end

    def execute_file(path)
      basename = File.basename(path)
      model = Sketchup.active_model
      operation_started = false

      log("Executing #{basename}")
      write_status("executing: #{basename}")
      model.start_operation("Codex Bridge: #{basename}", true)
      operation_started = true

      code = File.read(path)
      TOPLEVEL_BINDING.eval(code, path)

      model.commit_operation
      operation_started = false
      moved_to = move_to(PROCESSED_DIR, path)
      @file_states.delete(path) if @file_states
      log("Finished #{basename}; moved to #{moved_to}")
      write_status("finished: #{basename}")
    rescue Exception => e
      model.abort_operation if operation_started
      moved_to = safe_move_to_failed(path)
      @file_states.delete(path) if @file_states
      log_error("Failed #{basename}; moved to #{moved_to}", e)
      write_status("failed: #{basename}: #{e.class}: #{e.message}")
      UI.messagebox("Codex Bridge command failed:\n#{basename}\n\n#{e.class}: #{e.message}")
    end

    def queue_sample
      ensure_dirs
      path = File.join(COMMAND_DIR, "#{timestamp}_sample_courtyard.rb")
      File.open(path, 'w') { |file| file.write(SAMPLE_COMMAND) }
      log("Queued sample command #{path}")
      UI.messagebox("Sample command queued.\n\nIf the bridge is running, SketchUp will execute it in a moment.")
    end

    def open_commands_folder
      ensure_dirs
      UI.openURL(file_url(COMMAND_DIR))
    end

    def open_log_file
      ensure_dirs
      UI.openURL(file_url(LOG_FILE))
    end

    def ensure_dirs
      [BRIDGE_ROOT, COMMAND_DIR, PROCESSED_DIR, FAILED_DIR, LOG_DIR].each do |dir|
        Dir.mkdir(dir) unless Dir.exist?(dir)
      end
    end

    def write_status(status)
      ensure_dirs
      File.open(STATUS_FILE, 'w') do |file|
        file.puts(status)
        file.puts(Time.now.strftime('%Y-%m-%d %H:%M:%S'))
      end
    rescue StandardError
      nil
    end

    def log(message)
      ensure_dirs
      File.open(LOG_FILE, 'a') do |file|
        file.puts("[#{Time.now.strftime('%Y-%m-%d %H:%M:%S')}] #{message}")
      end
    rescue StandardError
      nil
    end

    def log_error(context, error)
      trace = error.backtrace ? error.backtrace.first(8).join("\n") : ''
      log("#{context}: #{error.class}: #{error.message}\n#{trace}")
    end

    def safe_move_to_failed(path)
      move_to(FAILED_DIR, path)
    rescue StandardError => e
      log_error("Could not move failed command #{path}", e)
      path
    end

    def move_to(directory, path)
      ensure_dirs
      target = unique_path(File.join(directory, File.basename(path)))
      File.rename(path, target)
      target
    end

    def unique_path(path)
      return path unless File.exist?(path)

      ext = File.extname(path)
      base = path[0...-ext.length]
      index = 1
      loop do
        candidate = "#{base}_#{index}#{ext}"
        return candidate unless File.exist?(candidate)

        index += 1
      end
    end

    def timestamp
      Time.now.strftime('%Y%m%d_%H%M%S')
    end

    def file_url(path)
      "file:///#{path.tr('\\', '/').gsub(' ', '%20')}"
    end

    def m(value)
      value.to_f * INCHES_PER_METER
    end

    def pt(x, y, z = 0)
      Geom::Point3d.new(m(x), m(y), m(z))
    end

    def material(name, rgb = nil)
      mats = Sketchup.active_model.materials
      mat = mats[name] || mats.add(name)
      mat.color = Sketchup::Color.new(*rgb) if rgb
      mat
    end

    def make_box(name, x, y, z, width, depth, height, material_name = nil, rgb = nil, entities = nil)
      entities ||= Sketchup.active_model.active_entities
      group = entities.add_group
      group.name = name
      points = [
        pt(x, y, z),
        pt(x + width, y, z),
        pt(x + width, y + depth, z),
        pt(x, y + depth, z)
      ]
      face = group.entities.add_face(points)
      raise "Could not create face for #{name}" unless face

      face.reverse! if face.normal.z < 0
      face.pushpull(m(height))
      group.material = material(material_name, rgb) if material_name
      group
    end

    def make_wall(name, x1, y1, x2, y2, height, thickness, material_name = nil, rgb = nil, entities = nil)
      dx = x2.to_f - x1.to_f
      dy = y2.to_f - y1.to_f
      length = Math.sqrt(dx * dx + dy * dy)
      raise "Wall #{name} has zero length" if length <= 0.0001

      nx = -dy / length * thickness.to_f / 2.0
      ny = dx / length * thickness.to_f / 2.0
      points = [
        [x1 + nx, y1 + ny],
        [x2 + nx, y2 + ny],
        [x2 - nx, y2 - ny],
        [x1 - nx, y1 - ny]
      ]
      make_prism_from_2d_points(name, points, 0, height, material_name, rgb, entities)
    end

    def make_prism_from_2d_points(name, points_2d, z, height, material_name = nil, rgb = nil, entities = nil)
      entities ||= Sketchup.active_model.active_entities
      group = entities.add_group
      group.name = name
      points = points_2d.map { |xy| pt(xy[0], xy[1], z) }
      face = group.entities.add_face(points)
      raise "Could not create face for #{name}" unless face

      face.reverse! if face.normal.z < 0
      face.pushpull(m(height))
      group.material = material(material_name, rgb) if material_name
      group
    end

    def make_cylinder(name, x, y, z, radius, height, segments = 24, material_name = nil, rgb = nil, entities = nil)
      entities ||= Sketchup.active_model.active_entities
      group = entities.add_group
      group.name = name
      edges = group.entities.add_circle(pt(x, y, z), Z_AXIS, m(radius), segments.to_i)
      face = group.entities.add_face(edges)
      raise "Could not create cylinder face for #{name}" unless face

      face.reverse! if face.normal.z < 0
      face.pushpull(m(height))
      group.material = material(material_name, rgb) if material_name
      group
    end

    def set_camera(eye, target, up = [0, 0, 1])
      view = Sketchup.active_model.active_view
      view.camera = Sketchup::Camera.new(
        pt(eye[0], eye[1], eye[2]),
        pt(target[0], target[1], target[2]),
        Geom::Vector3d.new(up[0], up[1], up[2])
      )
      view.zoom_extents
    end
  end

  unless file_loaded?(__FILE__)
    menu = UI.menu('Extensions').add_submenu(EXTENSION_NAME)
    menu.add_item('Start Listening') { CodexSUBridge.start }
    menu.add_item('Stop Listening') { CodexSUBridge.stop }
    menu.add_separator
    menu.add_item('Queue Sample Courtyard') { CodexSUBridge.queue_sample }
    menu.add_item('Open Commands Folder') { CodexSUBridge.open_commands_folder }
    menu.add_item('Open Bridge Log') { CodexSUBridge.open_log_file }
    file_loaded(__FILE__)
  end
end
