class Complaint < ApplicationRecord
  IN_PROGRESS = "In progress"

  belongs_to :company

  validates :cfpb_id, presence: true, uniqueness: true
  validates :received_on, :issue, presence: true

  # The agency marks open complaints as on time, because the deadline has not passed. Counting them would
  # make a slow company look better, so late rates use only complaints that are settled.
  scope :settled, -> { where.not(response: IN_PROGRESS) }
  scope :late, -> { settled.where(answered_on_time: false) }

  def self.search(state: nil, issue: nil, company_id: nil, from: nil, to: nil, late: nil)
    found = all
    found = found.where(state: state.upcase) if state.present?
    found = found.where(issue: issue) if issue.present?
    found = found.where(company_id: company_id) if company_id.present?
    found = found.where(received_on: from..) if from
    found = found.where(received_on: ..to) if to
    found = found.late if late.present?
    found.order(received_on: :desc, id: :desc)
  end
end
