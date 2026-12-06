require_relative "test_helper"
require "stringio"
require "yenilik/cli"

class CLITest < Minitest::Test
  class FakeClient
    def initialize
      @calls = 0
    end

    def choose(options:, **)
      @calls += 1
      probabilities = options.keys.each_with_index.to_h do |key, index|
        [key, index.zero? ? 0.70 : 0.30 / (options.length - 1)]
      end
      Yenilik::DecisionResult.new(choice: options.keys.first, probabilities:, latency_ms: 100 + @calls)
    end
  end

  def test_complete_round_prints_scorecard_and_latency_without_network
    input = StringIO.new("Kod inceleme kuyrugu buyudu\n3\n2\n1\nh\n")
    output = StringIO.new

    status = Yenilik::CLI.new(input:, output:, client: FakeClient.new).run

    assert_nil status
    assert_includes output.string, "YENILIK KARNESI"
    assert_includes output.string, "Canli Decision API suresi"
    assert_includes output.string, "Puan:"
    assert_includes output.string, "Generative LLM karsilastirmasi"
  end
end
