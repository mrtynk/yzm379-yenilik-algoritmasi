module Yenilik
  DecisionResult = Data.define(:choice, :probabilities, :latency_ms) do
    def initialize(choice:, probabilities:, latency_ms:)
      normalized = probabilities.to_h { |key, value| [key.to_sym, Float(value)] }
      super(choice: choice.to_sym, probabilities: normalized.freeze, latency_ms: Float(latency_ms))
    end

    def ranked
      probabilities.sort_by { |_key, probability| -probability }
    end

    def confidence
      probabilities.fetch(choice)
    end
  end
end
