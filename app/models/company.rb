class Company < ApplicationRecord
  has_many :complaints, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true

  def late_rate
    @late_rate ||= LateRate.new(late: complaints.late.count, settled: complaints.settled.count)
  end

  # { Date => count } for every month from the first complaint to the last, with zeros filled in.
  def monthly_counts
    counts = complaints.group("strftime('%Y-%m-01', received_on)").count.transform_keys { |day| Date.parse(day) }
    return {} if counts.empty?

    month, last = counts.keys.minmax
    filled = {}
    while month <= last
      filled[month] = counts.fetch(month, 0)
      month = month.next_month
    end
    filled
  end
end
