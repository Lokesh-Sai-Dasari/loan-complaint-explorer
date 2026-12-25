class Api::V1::CompaniesController < Api::V1::BaseController
  def index
    render json: CompanyRanking.call.map { |row|
      { id: row.id, name: row.name, complaints: row.total, **rate_json(row.rate) }
    }
  end

  def show
    company = Company.find(params[:id])
    render json: { id: company.id, name: company.name, **rate_json(company.late_rate),
                   by_month: company.monthly_counts }
  end
end
