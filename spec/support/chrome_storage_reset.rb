require "capybara"
require "capybara/selenium/driver"
require "selenium-webdriver"

# After each browser test Capybara clears cookies and local storage with the
# DevTools command Storage.clearDataForOrigin and origin "*". Chrome 158 and
# later refuse "*" ("invalid argument: * is not a valid URL"), which fails the
# test that just finished. When Chrome refuses, clear the same data another
# way: all cookies, then the storage of the test server's own origin.
# Older Chrome versions still take the original path.
module ChromeStorageResetCompat
     private

     def execute_cdp(cmd, params = {})
          super
     rescue Selenium::WebDriver::Error::InvalidArgumentError
          raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

          super("Network.clearBrowserCookies")
          origin = Capybara.current_session.server&.base_url
          super(cmd, origin: origin, storageTypes: params[:storageTypes]) if origin
     end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetCompat)
