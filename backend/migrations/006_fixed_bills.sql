CREATE TABLE IF NOT EXISTS fixed_bills (
    id SERIAL PRIMARY KEY,
    household_id INTEGER NOT NULL REFERENCES households(id) ON DELETE CASCADE,
    name VARCHAR(120) NOT NULL,
    bill_type VARCHAR(30) NOT NULL DEFAULT 'other'
      CHECK (bill_type IN ('rent', 'eb', 'water', 'internet', 'mobile', 'subscription', 'other')),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    due_day INTEGER NOT NULL CHECK (due_day BETWEEN 1 AND 31),
    frequency VARCHAR(20) NOT NULL DEFAULT 'monthly'
      CHECK (frequency IN ('monthly', 'quarterly', 'yearly')),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
      CHECK (status IN ('pending', 'paid', 'overdue')),
    reminder_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    last_paid_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
