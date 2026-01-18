# config/tailwind.config.rb
module Tailwind
  module_function

  def config
    {
      # Where to look for your Tailwind CSS files
      content: [
        "./app/views/**/*.html.erb",
        "./app/helpers/**/*.rb",
        "./app/javascript/**/*.js"
      ],
      
      # Files to watch for changes
      source_paths: [
        Rails.root.join("app/assets/stylesheets/application.tailwind.css")
      ]
    }
  end
end
