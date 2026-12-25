require "test_helper"

class CfpbClientTest < ActiveSupport::TestCase
  def client_answering(body)
    CfpbClient.new.tap { |client| client.define_singleton_method(:get) { |_uri| body.to_json } }
  end

  test "returns the complaints inside the reply" do
    body = { hits: { total: { value: 1 }, hits: [ { _source: { complaint_id: "1" } } ] } }
    assert_equal [ { "complaint_id" => "1" } ], client_answering(body).between("2026-01-01", "2026-01-31")
  end

  test "refuses a window with more results than one page can hold" do
    body = { hits: { total: { value: 10_001 }, hits: [] } }
    assert_raises(CfpbClient::TooManyResults) { client_answering(body).between("2026-01-01", "2026-01-31") }
  end
end
