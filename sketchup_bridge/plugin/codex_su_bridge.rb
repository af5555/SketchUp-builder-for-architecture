# frozen_string_literal: true

require 'sketchup.rb'
require 'extensions.rb'

module CodexSUBridge
  unless defined?(EXTENSION)
    EXTENSION = SketchupExtension.new(
      'Codex SketchUp Bridge',
      'codex_su_bridge/main'
    )
    EXTENSION.description = 'Watches a local command folder and executes Codex-generated SketchUp Ruby scripts.'
    EXTENSION.version = '0.1.0'
    EXTENSION.creator = 'OpenAI Codex'

    Sketchup.register_extension(EXTENSION, true)
  end
end

