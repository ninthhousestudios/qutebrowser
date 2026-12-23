Feature: Unloading and loading tabs
  Tests for :tab-unload, :tab-load, and session.lazy_restore.

  Background:
    Given I clean up open tabs

  ## :tab-unload

  Scenario: Unloading a tab shows a placeholder
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    Then the page should contain the plaintext "Test title"
    And the page should contain the plaintext "/data/title.html"

  Scenario: Unloading a tab whose URL has multiple query parameters
    When I open data/title.html?first=1&second=2
    And I run :tab-unload
    And I wait until the placeholder is loaded
    Then the page should contain the plaintext "/data/title.html?first=1&second=2"

  Scenario: Unloading a data: URL keeps the URL out of the placeholder
    When I open data:text/html,<title>Datatitle</title>payload
    And I run :tab-unload
    And I wait until the placeholder is loaded
    Then the page should contain the plaintext "Datatitle"
    And the page should not contain the plaintext "payload"

  Scenario: Unloading an already unloaded tab
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I run :tab-unload
    Then the message "Tab is already unloaded" should be shown

  Scenario: Unloading another tab with a count
    When I open data/title.html
    And I open data/hello.txt in a new tab
    And I run :tab-unload with count 1
    And I wait until the placeholder is loaded
    Then the page should contain the plaintext "Hello World!"

  Scenario: Saving a session with an unloaded tab
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    Then the session should look like:
      """
      windows:
        - tabs:
          - active: true
            history:
            - url: about:blank
            - active: true
              url: http://localhost:*/data/title.html
              title: Test title
      """

  ## :tab-load

  Scenario: Loading an unloaded tab
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I run :tab-load
    And I wait until data/title.html is loaded
    # No about:blank or qute://unloaded entries left behind
    Then the session should look like:
      """
      windows:
        - tabs:
          - active: true
            history:
            - active: true
              url: http://localhost:*/data/title.html
              title: Test title
      """

  Scenario: Loading a tab which is not unloaded
    When I open data/title.html
    And I run :tab-load
    Then the message "Tab is already loaded" should be shown

  Scenario: Loading another tab with a count
    When I open data/title.html
    And I open data/hello.txt in a new tab
    And I run :tab-unload with count 1
    And I wait until the placeholder is loaded
    And I run :tab-load with count 1
    Then data/title.html should be loaded

  Scenario: Unloading a tab again after loading it
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I run :tab-load
    And I wait until data/title.html is loaded
    And I run :tab-unload
    And I wait until the placeholder is loaded
    Then the page should contain the plaintext "Test title"

  Scenario: Reloading an unloaded tab restores it
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I run :reload
    And I wait until data/title.html is loaded
    And I run :tab-load
    Then the message "Tab is already loaded" should be shown

  Scenario: Pinned tabs stay pinned
    When I open data/title.html
    And I run :tab-pin
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I run :tab-load
    And I wait until data/title.html is loaded
    Then the session should look like:
      """
      windows:
        - tabs:
          - history:
            - active: true
              pinned: true
              url: http://localhost:*/data/title.html
      """

  Scenario: Saving a session after navigating away from an unloaded tab
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I open data/numbers/1.txt
    And I open data/hello.txt in a new tab
    Then the session should look like:
      """
      windows:
        - tabs:
          - history:
            - {}
            - active: true
              url: http://localhost:*/data/numbers/1.txt
          - active: true
      """

  Scenario: Loading a tab after navigating away from the placeholder
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I open data/hello.txt
    And I run :tab-load
    Then the message "Tab is already loaded" should be shown

  Scenario: Unloading a tab again after navigating away from the placeholder
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I open data/hello.txt
    And I run :tab-unload
    And I wait until the placeholder is loaded
    Then the page should contain the plaintext "/data/hello.txt"

  Scenario: Going back to the placeholder and loading the tab
    When I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I open data/hello.txt
    And I run :back
    And I wait until the placeholder is loaded
    And I run :tab-load
    Then data/title.html should be loaded

  Scenario: Starting a download from an unloaded tab keeps it unloaded
    When I set downloads.location.prompt to true
    And I open data/title.html
    And I run :tab-unload
    And I wait until the placeholder is loaded
    And I open data/downloads/download.bin without waiting
    And I wait for "Asking question *" in the log
    And I run :mode-leave
    And I run :tab-load
    Then data/title.html should be loaded

  ## session.lazy_restore

  Scenario: Saving a session before loading a lazily restored tab
    When I open data/title.html
    And I open data/hello.txt in a new tab
    And I run :session-save lazy
    And I wait for the message "Saved session lazy."
    And I set session.lazy_restore to true
    And I run :session-load --clear lazy
    And I wait until the placeholder is loaded
    And I wait until data/hello.txt is loaded
    Then the session should look like:
      """
      windows:
        - tabs:
          - history:
            - url: about:blank
            - active: true
              url: http://localhost:*/data/title.html
          - history:
            - active: true
              url: http://localhost:*/data/hello.txt
      """

  Scenario: Restoring a session lazily
    When I open data/title.html
    And I open data/hello.txt in a new tab
    And I run :session-save lazy
    And I wait for the message "Saved session lazy."
    And I set session.lazy_restore to true
    And I run :session-load --clear lazy
    And I wait until the placeholder is loaded
    And I wait until data/hello.txt is loaded
    # The first tab is focused, but wasn't the active one, so it's not loaded yet
    And I run :tab-load
    Then data/title.html should be loaded
