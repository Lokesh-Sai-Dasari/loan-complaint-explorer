class CompaniesController < ApplicationController
  def index
    @companies = CompanyRanking.call
  end

  def show
    @company = Company.find(params[:id])
    @months = @company.monthly_counts
    @issues = @company.complaints.group(:issue).order(count_all: :desc).limit(5).count
  end
end
