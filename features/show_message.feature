Feature: Show messages in VS Code
  As a Ruby developer
  I want to show messages in VS Code from my Ruby application
  So that I can provide feedback to users

  Scenario: Show information message
    Given a VS Code client is configured
    And the VS Code extension is running
    When I call show_information_message with "Hello from Ruby"
    Then VS Code should display an information message
    And the message should contain "Hello from Ruby"

  Scenario: Show warning message with options
    Given a VS Code client is configured
    And the VS Code extension is running
    When I call show_warning_message with "Are you sure?" and options "Yes" and "No"
    Then VS Code should display a warning message
    And the message should have buttons "Yes" and "No"

  Scenario: Show error message
    Given a VS Code client is configured
    And the VS Code extension is running
    When I call show_error_message with "Something went wrong"
    Then VS Code should display an error message
    And the message should contain "Something went wrong"
