require "test_helper"

class ComplaintImporterTest < ActiveSupport::TestCase
  # Stands in for the real client, so tests never use the network.
  class FakeClient
    attr_reader :windows

    def initialize(records) = (@records, @windows = records, [])

    def between(first, last)
      @windows << [ first, last ]
      @records.select { |r| r["date_received"].blank? || Date.parse(r["date_received"]).between?(first, last) }
    end
  end

  def record(id, date: "2026-05-03", **changes)
    { "complaint_id" => id.to_s, "company" => "New  Lender", "date_received" => "#{date}T10:00:00.000Z",
      "state" => "WI", "issue" => "Getting the loan", "sub_product" => "Installment loan",
      "company_response" => "In progress", "timely" => "Yes" }.merge(changes.transform_keys(&:to_s))
  end

  def import(records, from: "2026-05-01", to: "2026-05-31")
    ComplaintImporter.new(client: FakeClient.new(records)).import(from: Date.parse(from), to: Date.parse(to))
  end

  test "stores complaints and creates each company once" do
    assert_difference("Company.count", 1) { assert_equal 2, import([ record(1), record(2) ]).added }
    assert_equal "New Lender", Complaint.find_by!(cfpb_id: 1).company.name
  end

  test "running twice adds nothing and picks up a changed response" do
    import([ record(1) ])
    again = import([ record(1, company_response: "Closed with explanation", timely: "No") ])
    assert_equal 0, again.added
    assert_equal [ "Closed with explanation", false ], Complaint.find_by!(cfpb_id: 1).values_at(:response, :answered_on_time)
  end

  test "skips and counts records with no company" do
    result = import([ record(1), record(2, company: nil) ])
    assert_equal [ 2, 1, 1 ], [ result.fetched, result.added, result.skipped ]
  end

  test "covers every day once, month by month" do
    client = FakeClient.new([])
    ComplaintImporter.new(client: client).import(from: Date.new(2026, 1, 15), to: Date.new(2026, 3, 4))
    days = client.windows.flat_map { |first, last| (first..last).to_a }
    assert_equal (Date.new(2026, 1, 15)..Date.new(2026, 3, 4)).to_a, days
  end
end
