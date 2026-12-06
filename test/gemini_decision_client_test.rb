require_relative "test_helper"
require "yenilik/gemini_decision_client"

class GeminiDecisionClientTest < Minitest::Test
  Response = Data.define(:body, :code) do
    def is_a?(klass)
      klass == Net::HTTPSuccess
    end
  end

  class FakeConnection
    attr_reader :last_request

    def initialize(response)
      @response = response
    end

    def request(request)
      @last_request = request
      @response
    end
  end

  class FakeHttp
    attr_reader :connection

    def initialize(response)
      @connection = FakeConnection.new(response)
    end

    def start(*)
      yield connection
    end
  end

  def test_parses_choice_probabilities_without_network
    body = JSON.generate(answers: { decision: { choice: "hiz", probabilities: { hiz: 0.8, other: 0.2 } } })
    http = FakeHttp.new(Response.new(body:, code: "200"))
    client = Yenilik::GeminiDecisionClient.new(api_key: "fake-test-key", http:)

    result = client.choose(input: "yavas", instruction: "sec", options: { hiz: "Hiz", other: "Diger" })

    assert_equal :hiz, result.choice
    assert_in_delta 0.8, result.confidence
    assert_operator result.latency_ms, :>=, 0
    refute_includes http.connection.last_request.body, "fake-test-key"
    assert_equal "fake-test-key", http.connection.last_request["x-goog-api-key"]
  end

  def test_missing_answer_fails_loudly
    http = FakeHttp.new(Response.new(body: JSON.generate(answers: {}), code: "200"))
    client = Yenilik::GeminiDecisionClient.new(api_key: "fake", http:)

    error = assert_raises(RuntimeError) do
      client.choose(input: "x", instruction: "x", options: { a: "A", other: "Diger" })
    end
    assert_match(/semasi gecersiz/, error.message)
  end
end
