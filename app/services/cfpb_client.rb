require "net/http"

# Reads the Consumer Financial Protection Bureau's public complaint database. No key is needed.
class CfpbClient
  URL = "https://www.consumerfinance.gov/data-research/consumer-complaints/search/api/v1/".freeze
  PRODUCT = "Payday loan, title loan, personal loan, or advance loan".freeze
  PAGE = 10_000
  # Timeouts and 5xx errors may pass; a 4xx error means the request itself is wrong.
  RETRYABLE = [ Net::OpenTimeout, Net::ReadTimeout, Errno::ECONNRESET, Net::HTTPFatalError ].freeze

  class TooManyResults < StandardError; end

  # Raw complaint hashes received between two dates, inclusive.
  def between(first, last, tries: 3)
    uri = URI(URL)
    uri.query = URI.encode_www_form(product: PRODUCT, date_received_min: first, date_received_max: last,
                                    size: PAGE, no_aggs: true, sort: "created_date_asc")
    hits = JSON.parse(get(uri)).fetch("hits")
    # Never lose complaints without noticing: a window with more than one page of results must be made smaller.
    raise TooManyResults, "#{first} to #{last}" if hits.dig("total", "value") > PAGE

    hits.fetch("hits").map { |hit| hit.fetch("_source") }
  rescue *RETRYABLE
    raise if (tries -= 1).zero?

    sleep 2
    retry
  end

  private

  def get(uri)
    request = Net::HTTP::Get.new(uri, "Accept" => "application/json", "User-Agent" => "loan-complaint-explorer/1.0")
    reply = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 120) { |http| http.request(request) }
    reply.value # raises on an error status
    reply.body
  end
end
