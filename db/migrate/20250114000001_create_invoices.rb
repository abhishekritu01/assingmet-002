# frozen_string_literal: true

# Migration: Create Invoices Table
# 
# Creates the invoices table with:
# - invoice_total: integer (stored in cents/pennies)
# - Standard Rails timestamps
class CreateInvoices < ActiveRecord::Migration[7.0]
  def change
    create_table :invoices do |t|
      # Invoice total stored in cents (integer) to avoid floating point precision issues
      # Example: $200.00 is stored as 20000
      t.integer :invoice_total, null: false

      t.timestamps
    end

    add_index :invoices, :created_at
  end
end

