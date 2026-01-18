Rails.application.config.assets.css_compressor = nil
Rails.application.config.assets.js_compressor = nil
Rails.application.config.assets.enabled = true
Rails.application.config.assets.paths << Rails.root.join("app", "assets", "builds")
