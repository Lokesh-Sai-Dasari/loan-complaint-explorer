namespace :complaints do
  desc "Load loan complaints. FROM=2023-09-01 TO=today by default; SMOKE=1 loads one week"
  task import: :environment do
    smoke = ENV["SMOKE"].present?
    from = Date.iso8601(ENV.fetch("FROM", smoke ? "2026-11-01" : "2023-09-01"))
    to = Date.iso8601(ENV.fetch("TO", smoke ? "2026-11-07" : Date.current.iso8601))
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = ComplaintImporter.new.import(from: from, to: to)
    puts "fetched #{result.fetched}, added #{result.added}, skipped #{result.skipped}, " \
         "#{(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round(1)} s; now #{Complaint.count} stored"
  end

  desc "Print the numbers used in RESULTS.md"
  task report: :environment do
    settled, late = Complaint.settled.count, Complaint.late.count
    puts "complaints #{Complaint.count} (#{Complaint.minimum(:received_on)} to #{Complaint.maximum(:received_on)}), " \
         "distinct ids #{Complaint.distinct.count(:cfpb_id)}, companies #{Company.count}"
    puts "settled #{settled}, late #{late} (#{(100.0 * late / settled).round(2)}%), companies with a late answer " \
         "#{Complaint.late.distinct.count(:company_id)}"
    ranked = CompanyRanking.call(limit: 100_000)
    perfect_score = ranked.select { |row| row.rate.late.positive? && row.rate.share == 1.0 }
    puts "companies with 100% late: #{perfect_score.size}, of which with 3 or fewer settled complaints: " \
         "#{perfect_score.count { |row| row.rate.settled <= 3 }}"
    by_late = ranked.sort_by { |row| -row.rate.late }
    puts "half of all late answers come from #{by_late.each_with_index.inject(0) { |sum, (row, i)|
      break i if sum >= late / 2.0
      sum + row.rate.late }} companies"
    ranked.first(5).each { |r| puts "  #{r.name}: #{r.rate.late}/#{r.rate.settled} late, low #{(100 * r.rate.low).round(1)}%" }
  end

  desc "Time the real searches with and without the indexes (indexes are put back afterwards)"
  task bench: :environment do
    company = Complaint.group(:company_id).order(count_all: :desc).count.keys[50]
    searches = { "one company" => { company_id: company }, "one state" => { state: "WY" },
                 "one month" => { from: Date.new(2025, 3, 1), to: Date.new(2025, 3, 31) } }
    time = lambda do
      searches.transform_values do |filters|
        runs = Array.new(101) do
          start = Process.clock_gettime(Process::CLOCK_MONOTONIC, :float_millisecond)
          Complaint.uncached { Complaint.search(**filters).limit(50).load }
          Process.clock_gettime(Process::CLOCK_MONOTONIC, :float_millisecond) - start
        end
        runs.sort[50].round(2)
      end
    end
    with = time.call
    connection = ActiveRecord::Base.connection
    without = nil
    connection.transaction do
      connection.indexes(:complaints).reject(&:unique).each { |i| connection.remove_index(:complaints, name: i.name) }
      without = time.call
      raise ActiveRecord::Rollback
    end
    searches.each_key { |name| puts "#{name}: #{without[name]} ms without indexes, #{with[name]} ms with (median of 101)" }
  end
end
