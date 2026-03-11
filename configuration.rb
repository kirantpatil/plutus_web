# frozen_string_literal: true

module PlutusWeb
  class << self
    attr_accessor :configuration
  end

  def self.configure
    self.configuration ||= Configuration.new
    yield(configuration)
  end

  class Configuration
    # Authentication: set to a lambda that returns true/false.
    # Called inside PlutusWeb::ApplicationController before every action.
    #
    # Example (Devise):
    #   PlutusWeb.configure do |config|
    #     config.authenticate = ->(controller) { controller.current_user&.admin? }
    #   end
    #
    # Example (HTTP Basic):
    #   PlutusWeb.configure do |config|
    #     config.authenticate = ->(controller) {
    #       controller.authenticate_or_request_with_http_basic("Accounts") do |u, p|
    #         u == "admin" && p == ENV["PLUTUS_PASSWORD"]
    #       end
    #     }
    #   end
    attr_accessor :authenticate

    # Number of entries per page (uses Kaminari)
    attr_accessor :entries_per_page

    # Currency symbol shown in views
    attr_accessor :currency_symbol

    # Currency unit label
    attr_accessor :currency_unit

    # Application name shown in nav
    attr_accessor :app_name

    # Whether PlutusTally extensions are available
    attr_accessor :plutus_tally_enabled

    # Layout to use (defaults to plutus_web/application)
    attr_accessor :layout

    def initialize
      @authenticate          = nil          # no auth by default — override in initializer
      @entries_per_page      = 25
      @currency_symbol       = "₹"
      @currency_unit         = "INR"
      @app_name              = "Accounts"
      @plutus_tally_enabled  = defined?(PlutusTally)
      @layout                = "plutus_web/application"
    end
  end
end
