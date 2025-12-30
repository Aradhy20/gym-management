-- Create payment_method enum type
CREATE TYPE payment_method AS ENUM ('cash', 'card', 'upi', 'bank_transfer');

-- Create invoices table
CREATE TABLE IF NOT EXISTS invoices (
    id SERIAL PRIMARY KEY,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    user_id INT NOT NULL REFERENCES users(id),
    subscription_id INT REFERENCES subscriptions(id),
    subtotal DECIMAL(10,2) NOT NULL,
    tax_amount DECIMAL(10,2) DEFAULT 0.00,
    discount_amount DECIMAL(10,2) DEFAULT 0.00,
    total_amount DECIMAL(10,2) NOT NULL,
    paid_amount DECIMAL(10,2) DEFAULT 0.00,
    due_amount DECIMAL(10,2) GENERATED ALWAYS AS (total_amount - paid_amount) STORED,
    status VARCHAR(20) DEFAULT 'Unpaid',
    generated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Create payments table
CREATE TABLE IF NOT EXISTS payments (
    id SERIAL PRIMARY KEY,
    invoice_id INT NOT NULL REFERENCES invoices(id),
    amount DECIMAL(10,2) NOT NULL,
    method payment_method NOT NULL,
    transaction_ref VARCHAR(100),
    paid_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_invoices_user_id ON invoices(user_id);
CREATE INDEX IF NOT EXISTS idx_invoices_subscription_id ON invoices(subscription_id);
CREATE INDEX IF NOT EXISTS idx_invoices_invoice_number ON invoices(invoice_number);
CREATE INDEX IF NOT EXISTS idx_invoices_status ON invoices(status);
CREATE INDEX IF NOT EXISTS idx_payments_invoice_id ON payments(invoice_id);
CREATE INDEX IF NOT EXISTS idx_payments_method ON payments(method);

-- Add some sample data comments
COMMENT ON TABLE invoices IS 'Stores invoice records for subscriptions and other transactions';
COMMENT ON TABLE payments IS 'Stores payment transactions linked to invoices';
COMMENT ON COLUMN invoices.invoice_number IS 'Unique invoice number in format: INV-YYYYMMDD-XXXX';
COMMENT ON COLUMN invoices.due_amount IS 'Automatically calculated as total_amount - paid_amount';
