# frozen_string_literal: true

namespace :app do
  desc "Start app directly (local Ruby/Node via bin/dev)"
  task :start do
    exec "bin/dev"
  end

  desc "Start app with Docker Compose (all services)"
  task :start_docker do
    exec "docker compose up --build"
  end
end
