class Api::V1::ComplaintsController < Api::V1::BaseController
  include ComplaintFilters
  rescue_from(BadFilter) { |error| render json: { error: error.message }, status: :unprocessable_content }

  def index
    scope = filtered_complaints
    render json: { total: scope.count, page: page_number, per_page: PER_PAGE, items: page_of(scope).map { |c|
      c.slice(:cfpb_id, :received_on, :state, :loan_type, :issue, :response, :answered_on_time)
       .merge(company: { id: c.company_id, name: c.company.name })
    } }
  end
end
