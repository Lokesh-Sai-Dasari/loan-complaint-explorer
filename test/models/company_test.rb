require "test_helper"

class CompanyTest < ActiveSupport::TestCase
  test "open complaints do not count as answered on time" do
    assert_equal [ 1, 1 ], [ companies(:slow).late_rate.late, companies(:slow).late_rate.settled ]
  end

  test "months without complaints show as zero" do
    assert_equal [ 1, 0, 0, 1 ], companies(:slow).monthly_counts.values
  end

  test "ranking agrees with the figures on each company" do
    rows = CompanyRanking.call
    assert_equal [ "Slow Loans", "Steady Loans" ], rows.map(&:name)
    rows.each { |row| assert_equal Company.find(row.id).late_rate, row.rate }
  end
end
