require 'test_helper'

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include Devise::Test::IntegrationHelpers

  Capybara.default_max_wait_time = 5

  driven_by :playwright,
            screen_size: [1400, 1400],
            options: {
              browser_type: :chromium,
              playwright_cli_executable_path: 'bin/playwright',
              args: ['--disable-ipc-flooding-protection'],
            }

  # Collect browser console errors/warnings and uncaught exceptions
  setup do
    @browser_messages = []

    page.driver.with_playwright_page do |playwright_page|
      playwright_page.on(
        'console',
        ->(message) do
          if %w[error warning].include?(message.type)
            @browser_messages << "[#{message.type}] #{message.text}"
          end
        end,
      )
      playwright_page.on(
        'pageerror',
        ->(error) { @browser_messages << "[pageerror] #{error.message}" },
      )
    end
  end

  teardown { assert_empty(@browser_messages) }
end
