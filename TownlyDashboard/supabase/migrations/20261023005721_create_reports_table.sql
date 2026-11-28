/*
# Create Reports table

1. New Tables
- `reports`
  - `id` (uuid, primary key)
  - `title` (text, not null) — title of the report
  - `description` (text) — detailed description
  - `status` (text, not null, default 'open') — one of: open, in_progress, resolved, closed
  - `priority` (text, not null, default 'medium') — one of: low, medium, high, critical
  - `category` (text, not null, default 'general') — e.g. safety, financial, compliance, technical, hr
  - `assigned_to` (text) — person or team assigned
  - `location` (text) — where the report originates from
  - `reporter_name` (text) — who filed the report
  - `created_at` (timestamptz, default now())
  - `updated_at` (timestamptz, default now())

2. Security
- Enable RLS on `reports`.
- Grant CRUD to `anon` + `authenticated` so the no-auth frontend can operate.
- Allow anon + authenticated full CRUD since data is intentionally shared/public (no sign-in screen).

3. Seed Data
- Inserts 20 sample reports with varied statuses, priorities, categories, and dates.
*/

CREATE TABLE IF NOT EXISTS reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text,
  status text NOT NULL DEFAULT 'open',
  priority text NOT NULL DEFAULT 'medium',
  category text NOT NULL DEFAULT 'general',
  assigned_to text,
  location text,
  reporter_name text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE reports ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE ON reports TO anon, authenticated;

DROP POLICY IF EXISTS "anon_select_reports" ON reports;
CREATE POLICY "anon_select_reports" ON reports FOR SELECT
  TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "anon_insert_reports" ON reports;
CREATE POLICY "anon_insert_reports" ON reports FOR INSERT
  TO anon, authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "anon_update_reports" ON reports;
CREATE POLICY "anon_update_reports" ON reports FOR UPDATE
  TO anon, authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "anon_delete_reports" ON reports;
CREATE POLICY "anon_delete_reports" ON reports FOR DELETE
  TO anon, authenticated USING (true);

-- Seed data
INSERT INTO reports (title, description, status, priority, category, assigned_to, location, reporter_name, created_at) VALUES
('Server outage in data center 2', 'Primary server rack 12 experienced a complete outage at 3am. Investigation needed.', 'open', 'critical', 'technical', 'IT Ops Team', 'Data Center 2', 'Sarah Chen', now() - interval '2 days'),
('Quarterly budget discrepancy', 'Q3 financial report shows a $45,000 discrepancy in the marketing budget allocation.', 'open', 'high', 'financial', 'Finance Dept', 'HQ - Floor 4', 'Marcus Johnson', now() - interval '5 days'),
('Workplace safety hazard - broken elevator', 'Elevator 3 in Building A has been making unusual noises and jerking motions.', 'open', 'high', 'safety', 'Facilities', 'Building A', 'Emily Rodriguez', now() - interval '1 day'),
('GDPR compliance audit overdue', 'The annual GDPR compliance review is 2 weeks overdue and requires immediate attention.', 'open', 'critical', 'compliance', 'Legal Team', 'HQ', 'David Park', now() - interval '7 days'),
('Employee harassment complaint', 'An anonymous harassment complaint was filed against a supervisor in the production department.', 'open', 'high', 'hr', 'HR Dept', 'Plant 1', 'Anonymous', now() - interval '3 days'),
('Unauthorized access to customer database', 'Login logs show access attempts from an unrecognized IP address at 2:14 AM.', 'open', 'critical', 'technical', 'Security Team', 'Remote', 'System Alert', now() - interval '6 hours'),
('Inventory mismatch in warehouse B', 'Physical count shows 320 units missing compared to system records in warehouse B.', 'open', 'medium', 'general', 'Logistics', 'Warehouse B', 'Tom Williams', now() - interval '4 days'),
('Fire safety equipment inspection expired', 'Fire extinguishers on floor 6 and 7 of the main building have expired inspection dates.', 'open', 'high', 'safety', 'Facilities', 'Main Building', 'Lisa Anderson', now() - interval '10 days'),
('Data backup failure notification', 'Automated nightly backup failed for the third consecutive night. Root cause unknown.', 'open', 'high', 'technical', 'IT Ops Team', 'Data Center 1', 'Monitoring System', now() - interval '1 day'),
('Supplier contract renewal overdue', 'Contract with primary raw material supplier expires in 30 days and has not been renewed.', 'open', 'medium', 'compliance', 'Procurement', 'HQ', 'James Mitchell', now() - interval '8 days'),
('Workplace temperature complaint', 'Office temperature on floor 3 has been consistently above 28°C for two weeks.', 'open', 'low', 'general', 'Facilities', 'HQ - Floor 3', 'Rachel Green', now() - interval '6 days'),
('Network security vulnerability detected', 'Routine scan identified an unpatched CVE on the external-facing web server.', 'open', 'critical', 'technical', 'Security Team', 'Web Server', 'Vuln Scanner', now() - interval '12 hours'),
('Payroll processing error', 'Three employees received incorrect salary amounts in the latest payroll cycle.', 'open', 'high', 'financial', 'Finance Dept', 'HQ', 'Patricia Lee', now() - interval '2 days'),
('Chemical spill in lab area', 'Small chemical spill reported in laboratory room 204. Cleanup required.', 'open', 'critical', 'safety', 'Safety Team', 'Lab Building - Room 204', 'Kevin Brooks', now() - interval '18 hours'),
('Software license compliance gap', 'Several departments are using unlicensed software detected during IT audit.', 'open', 'medium', 'compliance', 'IT Dept', 'Company-wide', 'IT Audit', now() - interval '9 days'),
('Discrimination complaint filed', 'Formal discrimination complaint filed regarding promotion decisions in Q2.', 'open', 'high', 'hr', 'HR Dept', 'HQ', 'Anonymous Employee', now() - interval '5 days'),
('Building access control malfunction', 'Badge readers on the east entrance are intermittently failing to authenticate.', 'open', 'medium', 'technical', 'IT Ops Team', 'East Entrance', 'Security Desk', now() - interval '3 days'),
('Budget overrun in R&D project', 'Project Phoenix has exceeded its allocated budget by 22% with 3 months remaining.', 'open', 'medium', 'financial', 'Finance Dept', 'R&D Center', 'Robert Kim', now() - interval '11 days'),
('Emergency exit blocked in warehouse', 'Emergency exit door 7 in warehouse C is blocked by stored pallets.', 'open', 'high', 'safety', 'Facilities', 'Warehouse C', 'Warehouse Staff', now() - interval '1 day'),
('Customer data privacy concern', 'A customer has submitted a formal request regarding how their personal data is being stored and used.', 'open', 'medium', 'compliance', 'Legal Team', 'HQ', 'Customer Relations', now() - interval '4 days')
ON CONFLICT DO NOTHING;