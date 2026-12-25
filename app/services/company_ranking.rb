# Companies ordered by how sure we can be that they answer late, computed in one grouped query.
class CompanyRanking
  Row = Data.define(:id, :name, :total, :rate)

  def self.call(limit: 50)
    settled = Complaint.sanitize_sql([ "SUM(response IS NULL OR response <> ?)", Complaint::IN_PROGRESS ])
    late = Complaint.sanitize_sql([ "SUM(answered_on_time = 0 AND (response IS NULL OR response <> ?))",
                                    Complaint::IN_PROGRESS ])
    Complaint.joins(:company).group("companies.id", "companies.name")
             .pluck("companies.id", "companies.name", Arel.sql("COUNT(*)"), Arel.sql(settled), Arel.sql(late))
             .map { |id, name, total, done, slow| Row.new(id, name, total, LateRate.new(late: slow, settled: done)) }
             .sort_by { |row| [ -row.rate.low, row.name ] }.first(limit)
  end
end
