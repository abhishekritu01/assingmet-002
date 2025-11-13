#!/bin/bash
# Quick test script to run inside Docker container

echo "=========================================="
echo "Testing Invoice and Payment Models"
echo "=========================================="
echo ""

echo "1. Creating invoice for \$200.00..."
invoice=$(rails runner "invoice = Invoice.create(invoice_total: 200.00); puts invoice.id")

if [ -z "$invoice" ]; then
  echo "ERROR: Failed to create invoice"
  exit 1
fi

echo "✓ Invoice created with ID: $invoice"
echo ""

echo "2. Recording payments..."
rails runner "
  invoice = Invoice.find($invoice)
  invoice.record_payment(100.00, :charge)
  invoice.record_payment(50.00, :check)
  invoice.record_payment(50.00, :cash)
  puts '✓ Payments recorded'
"

echo ""

echo "3. Checking final status..."
rails runner "
  invoice = Invoice.find($invoice)
  puts \"Amount owed: \$#{invoice.amount_owed}\"
  puts \"Fully paid? #{invoice.fully_paid?}\"
  puts \"Total paid: \$#{invoice.total_paid_in_dollars}\"
"

echo ""
echo "=========================================="
echo "Test completed!"
echo "=========================================="

