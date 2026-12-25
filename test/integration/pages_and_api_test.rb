require "test_helper"

class PagesAndApiTest < ActionDispatch::IntegrationTest
  def json = JSON.parse(response.body)

  test "the front page ranks companies" do
    get root_path
    assert_response :success
    assert_select "tbody tr:first-child td:first-child", "Slow Loans"
  end

  test "a company page shows its record" do
    get company_path(companies(:slow))
    assert_response :success
    assert_select "ol.bars li", 4
  end

  test "searching filters by state, date and lateness" do
    get complaints_path(state: "wi", from: "2026-02-01")
    assert_select "[role=status]", "3 complaints"
    get complaints_path(late: 1)
    assert_select "tbody tr", 1
  end

  test "a bad date is explained, not a crash" do
    get complaints_path(from: "yesterday")
    assert_response :unprocessable_content
    assert_select "[role=alert]", /must be a date/
  end

  test "a company name cannot inject HTML" do
    companies(:slow).update!(name: "<script>x</script>")
    get root_path
    assert_no_match "<script>x", response.body
  end

  test "the API returns pages, filters and errors as JSON" do
    get api_v1_complaints_path(state: "IL")
    assert_equal [ 2, 201 ], [ json["total"], json["items"].first["cfpb_id"] ]
    get api_v1_complaints_path(from: "2026-05-01", to: "2026-01-01")
    assert_response :unprocessable_content
    get api_v1_company_path(0)
    assert_response :not_found
  end

  test "listing complaints does not run one query per row" do
    queries = 0
    count = ->(*, payload) { queries += 1 unless payload[:name] == "SCHEMA" }
    ActiveSupport::Notifications.subscribed(count, "sql.active_record") { get api_v1_complaints_path }
    assert_operator queries, :<=, 3
  end
end
