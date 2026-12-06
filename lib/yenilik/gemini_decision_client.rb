require "json"
require "net/http"
require "uri"
require_relative "decision_result"

module Yenilik
  class GeminiDecisionClient
    ENDPOINT = URI("https://generativelanguage.googleapis.com/v1beta/decisions")
    MODEL = "gemini-decision-1"

    def initialize(api_key: ENV.fetch("GEMINI_API_KEY"), http: Net::HTTP)
      @api_key = api_key
      @http = http
    end

    def choose(input:, instruction:, options:)
      started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      response = post_json(request_body(input:, instruction:, options:))
      latency_ms = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1_000
      parse(response, latency_ms:)
    end

    private

    def request_body(input:, instruction:, options:)
      {
        model: MODEL,
        input: input,
        questions: {
          decision: {
            type: "choice",
            instructions: instruction,
            criteria: options.transform_keys(&:to_s)
          }
        }
      }
    end

    def post_json(body)
      request = Net::HTTP::Post.new(ENDPOINT)
      request["Content-Type"] = "application/json"
      request["x-goog-api-key"] = @api_key
      request.body = JSON.generate(body)
      response = @http.start(ENDPOINT.host, ENDPOINT.port, use_ssl: true, open_timeout: 5, read_timeout: 15) do |connection|
        connection.request(request)
      end
      raise "Decision API HTTP #{response.code}: #{safe_error(response.body)}" unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body)
    rescue Net::OpenTimeout, Net::ReadTimeout, SocketError => e
      raise "Decision API baglanti hatasi: #{e.class}"
    end

    def parse(payload, latency_ms:)
      answer = payload.fetch("answers").fetch("decision")
      DecisionResult.new(
        choice: answer.fetch("choice"),
        probabilities: answer.fetch("probabilities"),
        latency_ms:
      )
    rescue KeyError, TypeError, ArgumentError => e
      raise "Decision API yanit semasi gecersiz: #{e.message}"
    end

    def safe_error(body)
      parsed = JSON.parse(body)
      parsed.dig("error", "message") || "ayrinti yok"
    rescue JSON::ParserError
      "ayrinti okunamadi"
    end
  end
end
