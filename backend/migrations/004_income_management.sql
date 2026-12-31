ALTER TABLE income
  ADD COLUMN IF NOT EXISTS source_type VARCHAR(30) NOT NULL DEFAULT 'salary'
    CHECK (source_type IN ('salary', 'business', 'rental', 'additional')),
  ADD COLUMN IF NOT EXISTS is_recurring BOOLEAN NOT NULL DEFAULT FALSE;
