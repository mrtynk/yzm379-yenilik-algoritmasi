require_relative "test_helper"
require "yenilik/decision_result"
require "yenilik/scorecard"

class ScorecardTest < Minitest::Test
  def setup
    @scorecard = Yenilik::Scorecard.new
    @model = Yenilik::DecisionResult.new(
      choice: :onbellekleme,
      probabilities: { onbellekleme: 0.80, paralellestirme: 0.15, other: 0.05 },
      latency_ms: 172.4
    )
  end

  def test_top_choice_has_no_penalty
    result = @scorecard.evaluate(step: "Cozum", user_choice: :onbellekleme, model_result: @model)

    assert_equal 0, result.penalty
    refute result.fail_closed
  end

  def test_second_choice_has_two_point_penalty
    result = @scorecard.evaluate(step: "Cozum", user_choice: :paralellestirme, model_result: @model)

    assert_equal 2, result.penalty
  end

  def test_other_adds_fail_closed_penalty
    result = @scorecard.evaluate(step: "Cozum", user_choice: :other, model_result: @model)

    assert result.fail_closed
    assert_equal 7, result.penalty
  end

  def test_total_never_becomes_negative
    result = Yenilik::Scorecard::Result.new(step: "x", user_choice: :x, model_result: @model, penalty: 120, fail_closed: false)

    assert_equal 0, @scorecard.total([result])
  end

  def test_badges
    assert_equal "TRIZ Mimari", @scorecard.badge(95)
    assert_equal "Celiski Avcisi", @scorecard.badge(80)
    assert_equal "Hiz Ciragi", @scorecard.badge(65)
    assert_equal "Insan Incelemesi Gerekli", @scorecard.badge(40)
  end
end
