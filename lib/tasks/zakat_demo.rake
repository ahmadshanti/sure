namespace :zakat do
  desc "Load the zakat demo (idempotent): a Maliki user with a broken, a finalized and a running hawl"
  task demo: :environment do
    generator = Demo::ZakatGenerator.new(held: ENV["ZAKAT_DEMO_HELD"] == "1").generate!
    puts "Zakat demo ready. Log in as #{Demo::ZakatGenerator::EMAIL} or #{Demo::ZakatGenerator::START_EMAIL} / #{Demo::ZakatGenerator::PASSWORD}"
    generator.summary.each { |line| puts "  #{line}" }
  end

  namespace :demo do
    desc "Load the zakat demo with the gold price missing for the latest due date"
    task held: :environment do
      generator = Demo::ZakatGenerator.new(held: true).generate!
      puts "Zakat demo ready (price held). Log in as #{Demo::ZakatGenerator::EMAIL} or #{Demo::ZakatGenerator::START_EMAIL} / #{Demo::ZakatGenerator::PASSWORD}"
      generator.summary.each { |line| puts "  #{line}" }
    end
  end
end
