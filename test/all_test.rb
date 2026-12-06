Dir[File.join(__dir__, "*_test.rb")].sort.each do |file|
  require file unless file.end_with?("all_test.rb")
end
