require_relative "catalog"
require_relative "gemini_decision_client"
require_relative "scorecard"

module Yenilik
  class CLI
    CYAN = "\e[36m"
    GREEN = "\e[32m"
    YELLOW = "\e[33m"
    RESET = "\e[0m"

    def initialize(input: $stdin, output: $stdout, client: GeminiDecisionClient.new)
      @input = input
      @output = output
      @client = client
      @scorecard = Scorecard.new
    end

    def run
      banner
      loop do
        run_round
        break unless yes?("Yeni bir senaryo denemek ister misin? (e/h): ")
      end
    rescue KeyError => e
      @output.puts "#{YELLOW}Eksik ortam degiskeni: #{e.key}. README kurulumunu izleyin.#{RESET}"
      2
    rescue RuntimeError => e
      @output.puts "#{YELLOW}Karar modeli calistirilamadi: #{e.message}#{RESET}"
      2
    end

    private

    def run_round
      intent = ask("\n1) Yazilim muhendisligi niyetini veya problemini yaz: ")

      problem = select("\n2) Iyilestirilecek problemi sec", Catalog::PROBLEMS)
      model_problem = decide(intent, "Niyeti en iyi aciklayan yazilim muhendisligi problemini sec.", Catalog::PROBLEMS)

      contradictions = Catalog.contradictions_for(problem)
      contradiction = select("\n3a) Bu problemi cozerken ne bozulur?", contradictions)
      model_contradiction = decide(context(intent, problem), "Cozum sirasinda en olasi negatif etkiyi sec.", contradictions)

      solutions = Catalog.solutions_for(contradiction)
      solution = select("\n3b) Celiskiyi asacak TRIZ cozumunu sec", solutions)
      model_solution = decide(context(intent, problem, contradiction), "Celiskiyi en iyi asan cozum desenini sec.", solutions)

      results = [
        @scorecard.evaluate(step: "Problem", user_choice: problem, model_result: model_problem),
        @scorecard.evaluate(step: "Celiski", user_choice: contradiction, model_result: model_contradiction),
        @scorecard.evaluate(step: "Cozum", user_choice: solution, model_result: model_solution)
      ]
      print_scorecard(results)
    end

    def decide(input, instruction, options)
      @client.choose(input:, instruction:, options:)
    end

    def select(title, options)
      @output.puts title
      entries = options.to_a
      entries.each_with_index { |(_key, label), index| @output.puts format("  %d. %s", index + 1, label) }
      loop do
        raw = ask("Secimin (1-#{entries.length}): ")
        index = Integer(raw, exception: false)
        return entries.fetch(index - 1).first if index && index.between?(1, entries.length)

        @output.puts "Gecerli bir sira numarasi gir."
      end
    end

    def print_scorecard(results)
      score = @scorecard.total(results)
      @output.puts "\n#{CYAN}┌────────────────── YENILIK KARNESI ──────────────────┐#{RESET}"
      results.each do |result|
        ranked = result.model_result.ranked
        top, second = ranked.first(2)
        warning = result.fail_closed ? " | FAIL-CLOSED: insan analizi" : ""
        @output.puts format(
          "%-8s Model %5.1f%% %-22s | 2. %5.1f%% %-18s | Sen: %-16s | -%d%s",
          result.step,
          top.fetch(1) * 100,
          top.fetch(0),
          second.fetch(1) * 100,
          second.fetch(0),
          result.user_choice,
          result.penalty,
          warning
        )
        @output.puts format("         Canli Decision API suresi: %.1f ms", result.model_result.latency_ms)
      end
      total_latency = results.sum { |result| result.model_result.latency_ms }
      @output.puts "#{GREEN}Puan: #{score}/100 | Rozet: #{@scorecard.badge(score)}#{RESET}"
      @output.puts format("Toplam 3 karar suresi: %.1f ms", total_latency)
      @output.puts "Not: Generative LLM karsilastirmasi dersin 5–11 sn referansidir; bu satir canli LLM olcumu degildir."
      @output.puts "└───────────────────────────────────────────────────────┘"
    end

    def context(intent, problem, contradiction = nil)
      parts = ["Niyet: #{intent}", "Problem: #{Catalog::PROBLEMS.fetch(problem)}"]
      parts << "Negatif etki: #{Catalog.contradictions_for(problem).fetch(contradiction)}" if contradiction
      parts.join("\n")
    end

    def ask(prompt)
      @output.print prompt
      value = @input.gets
      raise "Girdi sonlandi" unless value

      value.strip
    end

    def yes?(prompt)
      ask(prompt).downcase.start_with?("e")
    end

    def banner
      @output.puts "#{CYAN}Yazilim Muhendisligi icin Yenilik Algoritmasi#{RESET}"
      @output.puts "Insan sezgisi + System 1 karar modeli + TRIZ"
    end
  end
end
