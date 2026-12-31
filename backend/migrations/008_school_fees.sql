CREATE TABLE IF NOT EXISTS school_fees (
    id SERIAL PRIMARY KEY,
    household_id INTEGER NOT NULL REFERENCES households(id) ON DELETE CASCADE,
    child_name VARCHAR(120) NOT NULL,
    fee_type VARCHAR(30) NOT NULL DEFAULT 'tuition'
      CHECK (fee_type IN ('tuition', 'books', 'uniform', 'transport', 'exam', 'other')),
    term VARCHAR(30) NOT NULL DEFAULT 'term_1',
    academic_year VARCHAR(20) NOT NULL,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    due_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
      CHECK (status IN ('pending', 'paid', 'overdue')),
    paid_at TIMESTAMPTZ,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
