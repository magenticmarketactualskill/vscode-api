# frozen_string_literal: true

Given("a VS Code client is configured") do
  @client = VSCode::Client.new(host: "127.0.0.1", port: 7659)
end

Given("the VS Code extension is running") do
  # Mock the VS Code extension HTTP endpoint
  stub_request(:post, "http://127.0.0.1:7659/")
    .to_return(status: 200, body: {
      jsonrpc: "2.0",
      result: { selectedItem: "OK" },
      id: 1
    }.to_json, headers: { "Content-Type" => "application/json" })
end

When("I call show_information_message with {string}") do |message|
  @result = @client.window.show_information_message(message)
end

When("I call show_warning_message with {string} and options {string} and {string}") do |message, option1, option2|
  @result = @client.window.show_warning_message(message, option1, option2)
  @options = [option1, option2]
end

When("I call show_error_message with {string}") do |message|
  @result = @client.window.show_error_message(message)
end

Then("VS Code should display an information message") do
  expect(WebMock).to have_requested(:post, "http://127.0.0.1:7659/")
    .with { |req|
      body = JSON.parse(req.body)
      body["method"] == "window.showInformationMessage"
    }
end

Then("VS Code should display a warning message") do
  expect(WebMock).to have_requested(:post, "http://127.0.0.1:7659/")
    .with { |req|
      body = JSON.parse(req.body)
      body["method"] == "window.showWarningMessage"
    }
end

Then("VS Code should display an error message") do
  expect(WebMock).to have_requested(:post, "http://127.0.0.1:7659/")
    .with { |req|
      body = JSON.parse(req.body)
      body["method"] == "window.showErrorMessage"
    }
end

Then("the message should contain {string}") do |expected_message|
  expect(WebMock).to have_requested(:post, "http://127.0.0.1:7659/")
    .with { |req|
      body = JSON.parse(req.body)
      body["params"]["message"] == expected_message
    }
end

Then("the message should have buttons {string} and {string}") do |button1, button2|
  expect(WebMock).to have_requested(:post, "http://127.0.0.1:7659/")
    .with { |req|
      body = JSON.parse(req.body)
      items = body["params"]["items"]
      items.include?(button1) && items.include?(button2)
    }
end
