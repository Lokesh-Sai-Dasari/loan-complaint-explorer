class ComplaintsController < ApplicationController
  include ComplaintFilters

  def index
    @issues = Complaint.distinct.order(:issue).pluck(:issue)
    scope = filtered_complaints
    @total = scope.count
    @complaints = page_of(scope)
    @page = page_number
  rescue BadFilter => error
    @error, @total, @complaints, @page = error.message, 0, [], 1
    render :index, status: :unprocessable_content
  end
end
