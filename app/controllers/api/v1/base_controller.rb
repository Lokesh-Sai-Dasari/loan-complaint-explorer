class Api::V1::BaseController < ActionController::API
  rescue_from(ActiveRecord::RecordNotFound) { render json: { error: "not found" }, status: :not_found }

  private

  def rate_json(rate)
    { settled: rate.settled, late: rate.late, late_share: rate.share.round(4), low: rate.low.round(4),
      high: rate.high.round(4) }
  end
end
