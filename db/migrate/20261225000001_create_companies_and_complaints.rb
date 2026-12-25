class CreateCompaniesAndComplaints < ActiveRecord::Migration[8.1]
  def change
    create_table :companies do |t|
      t.string :name, null: false, index: { unique: true }
      t.timestamps
    end

    create_table :complaints do |t|
      t.references :company, null: false, foreign_key: true, index: false
      t.integer :cfpb_id, null: false, index: { unique: true } # the agency's own id, so a re-import cannot duplicate
      t.date :received_on, null: false
      t.string :state, limit: 2
      t.string :loan_type
      t.string :issue, null: false
      t.string :response
      t.boolean :answered_on_time, null: false
      t.timestamps
    end
    add_index :complaints, [ :company_id, :received_on ]
    add_index :complaints, [ :state, :received_on ]
    add_index :complaints, [ :issue, :received_on ]
    add_index :complaints, :received_on
  end
end
