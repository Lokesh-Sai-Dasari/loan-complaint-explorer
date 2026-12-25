# Loads complaints one month at a time. Safe to run again: the agency's id is unique in the database, so a
# complaint that is already there is updated (its response may have changed), never added twice.
class ComplaintImporter
  Result = Data.define(:fetched, :added, :skipped)

  def initialize(client: CfpbClient.new)
    @client = client
  end

  def import(from:, to:)
    before = Complaint.count
    fetched = skipped = 0
    month = from
    while month <= to
      last = [ month.end_of_month, to ].min
      raw = @client.between(month, last)
      rows = raw.filter_map { |record| attributes(record) }
      save(rows)
      fetched += raw.size
      skipped += raw.size - rows.size
      month = last + 1
    end
    Result.new(fetched, Complaint.count - before, skipped)
  end

  private

  def attributes(record)
    return if record.values_at("complaint_id", "company", "date_received", "issue").any?(&:blank?)

    { company: record["company"].squish, cfpb_id: Integer(record["complaint_id"]),
      received_on: Date.parse(record["date_received"]), state: record["state"].presence,
      loan_type: record["sub_product"], issue: record["issue"], response: record["company_response"],
      answered_on_time: record["timely"] == "Yes" }
  end

  def save(rows)
    return if rows.empty?

    Complaint.transaction do
      names = rows.map { |row| row[:company] }.uniq
      Company.insert_all(names.map { |name| { name: name } }, unique_by: :name)
      ids = Company.where(name: names).pluck(:name, :id).to_h
      rows.map { |row| row.except(:company).merge(company_id: ids.fetch(row[:company])) }
          .uniq { |row| row[:cfpb_id] }
          .each_slice(1000) { |slice| Complaint.upsert_all(slice, unique_by: :cfpb_id) }
    end
  end
end
