module Yenilik
  class Scorecard
    Result = Data.define(:step, :user_choice, :model_result, :penalty, :fail_closed)

    def evaluate(step:, user_choice:, model_result:)
      rank = model_result.ranked.map(&:first).index(user_choice)
      penalty = rank ? rank * 2 : 8
      fail_closed = user_choice == :other || model_result.choice == :other
      penalty += 3 if fail_closed
      Result.new(step:, user_choice:, model_result:, penalty:, fail_closed:)
    end

    def total(results)
      [100 - results.sum(&:penalty), 0].max
    end

    def badge(score)
      case score
      when 90.. then "TRIZ Mimari"
      when 75..89 then "Celiski Avcisi"
      when 60..74 then "Hiz Ciragi"
      else "Insan Incelemesi Gerekli"
      end
    end
  end
end
