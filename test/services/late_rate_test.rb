require "test_helper"

class LateRateTest < ActiveSupport::TestCase
  test "matches a published Wilson interval" do
    rate = LateRate.new(late: 10, settled: 100) # known answer: 5.5% to 17.4%
    assert_in_delta 0.055, rate.low, 0.001
    assert_in_delta 0.174, rate.high, 0.001
  end

  test "a long record outranks a single late answer" do
    assert_operator LateRate.new(late: 60, settled: 100).low, :>, LateRate.new(late: 1, settled: 1).low
  end

  test "no settled complaints means nothing is known" do
    rate = LateRate.new(late: 0, settled: 0)
    assert_equal [ 0.0, 0.0, 1.0 ], [ rate.share, rate.low, rate.high ]
  end
end
