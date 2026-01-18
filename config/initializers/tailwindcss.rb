# Configure Tailwind CSS paths through environment variables
ENV["TAILWINDCSS_INPUT_PATH"] ||= Rails.root.join("app/assets/stylesheets/application.tailwind.css").to_s
ENV["TAILWINDCSS_OUTPUT_PATH"] ||= Rails.root.join("app/assets/builds/application.css").to_s

