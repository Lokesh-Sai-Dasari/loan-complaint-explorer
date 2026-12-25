# Reads and checks the search filters, shared by the web page and the API.
module ComplaintFilters
  extend ActiveSupport::Concern

  PER_PAGE = 50

  class BadFilter < StandardError; end

  private

  def filtered_complaints
    from, to = date(:from), date(:to)
    raise BadFilter, "from must not be after to" if from && to && from > to

    Complaint.search(state: params[:state], issue: params[:issue], company_id: params[:company_id],
                     from: from, to: to, late: params[:late])
  end

  def page_number = [ params[:page].to_i, 1 ].max

  def page_of(scope) = scope.includes(:company).limit(PER_PAGE).offset((page_number - 1) * PER_PAGE)

  def date(name)
    params[name].presence && Date.iso8601(params[name])
  rescue Date::Error
    raise BadFilter, "#{name} must be a date such as 2026-01-31"
  end
end
