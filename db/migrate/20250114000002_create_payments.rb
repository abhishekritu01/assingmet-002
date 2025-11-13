# frozen_string_literal: true

# Migration: Create Payments Table
#
# Creates the payments table with:
# - invoice_id: foreign key to invoices table
# - payment_method_id: integer (1=cash, 2=check, 3=charge)
# - amount: integer (stored in cents/pennies)
# - Standard Rails timestamps
class CreatePayments < ActiveRecord::Migration[7.0]
  def change
    create_table :payments do |t|
      # Foreign key to invoices table
      t.references :invoice, null: false, foreign_key: true

      # Payment method stored as integer ID
      # 1 = cash, 2 = check, 3 = charge
      t.integer :payment_method_id, null: false

      # Payment amount stored in cents (integer) to avoid floating point precision issues
      # Example: $100.00 is stored as 10000
      t.integer :amount, null: false

      t.timestamps
    end

    add_index :payments, :invoice_id
    add_index :payments, :payment_method_id
    add_index :payments, :created_at
  end
end

