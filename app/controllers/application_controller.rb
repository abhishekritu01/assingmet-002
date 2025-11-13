# frozen_string_literal: true

class ApplicationController < ActionController::Base
  def index
    render plain: "Invoice and Payment Rails API is running!\n\n" \
                  "Use Rails console to test:\n" \
                  "  docker-compose exec web rails console\n\n" \
                  "Or visit http://localhost:3000"
  end
end

