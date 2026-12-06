require_relative "test_helper"
require "yenilik/catalog"

class CatalogTest < Minitest::Test
  def test_every_problem_has_a_contradiction_set_and_other
    Yenilik::Catalog::PROBLEMS.each_key do |problem|
      assert_includes Yenilik::Catalog.contradictions_for(problem), :other
    end
  end

  def test_every_contradiction_has_solution_candidates_and_other
    Yenilik::Catalog::CONTRADICTIONS.each_value do |contradictions|
      contradictions.each_key do |contradiction|
        assert_includes Yenilik::Catalog.solutions_for(contradiction), :other
      end
    end
  end

  def test_unknown_problem_fails_closed
    assert_raises(KeyError) { Yenilik::Catalog.contradictions_for(:uydurma) }
  end
end
