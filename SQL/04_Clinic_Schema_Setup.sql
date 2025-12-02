-- CLINIC SYSTEM: DROP (if exists) + CREATE TABLES + SAMPLE INSERTS
DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS clinic_sales;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS clinics;

CREATE TABLE clinics (
  cid TEXT PRIMARY KEY,
  clinic_name TEXT,
  city TEXT,
  state TEXT,
  country TEXT
);

CREATE TABLE customer (
  uid TEXT PRIMARY KEY,
  name TEXT,
  mobile TEXT
);

CREATE TABLE clinic_sales (
  oid TEXT PRIMARY KEY,
  uid TEXT,
  cid TEXT,
  amount REAL,
  datetime TEXT,
  sales_channel TEXT
);

CREATE TABLE expenses (
  eid TEXT PRIMARY KEY,
  cid TEXT,
  description TEXT,
  amount REAL,
  datetime TEXT
);

-- SAMPLE DATA: clinics
INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001', 'XYZ clinic',    'lorem',  'ipsum', 'dolor'),
('cnc-0200002', 'ABC Health',    'metro',  'state1','country1'),
('cnc-0300003', 'HealPlus',      'city2',  'state2','country1');

-- SAMPLE DATA: customers
INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXXX'),
('cus-002',       'Alice',   '9812345678'),
('cus-003',       'Bob',     '9823456789');

-- SAMPLE DATA: clinic_sales (multiple months & channels)
INSERT INTO clinic_sales (oid, uid, cid, amount, datetime, sales_channel) VALUES
('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999, '2021-09-23 12:03:22', 'sodat'),
('ord-00100-00101', 'cus-002',       'cnc-0100001',  1500, '2021-10-05 10:20:00', 'online'),
('ord-00100-00102', 'cus-003',       'cnc-0200002',  8000, '2021-10-15 11:00:00', 'walkin'),
('ord-00100-00103', 'bk-09f3e-95hj', 'cnc-0200002', 12000, '2021-11-02 09:30:00', 'online'),
('ord-00100-00104', 'cus-002',       'cnc-0300003',  5000, '2021-11-18 14:00:00', 'walkin'),
('ord-00100-00105', 'cus-003',       'cnc-0300003',  2000, '2021-11-20 16:10:00', 'sodat'),
('ord-00100-00106', 'cus-002',       'cnc-0100001',  3000, '2021-09-10 08:45:00', 'online');

-- SAMPLE DATA: expenses (multiple months & clinics)
INSERT INTO expenses (eid, cid, description, amount, datetime) VALUES
('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557,  '2021-09-23 07:36:48'),
('exp-0100-00101', 'cnc-0100001', 'staff salary',      5000, '2021-10-01 00:00:00'),
('exp-0100-00102', 'cnc-0200002', 'rent',              3000, '2021-10-05 00:00:00'),
('exp-0100-00103', 'cnc-0200002', 'equipment',         1200, '2021-11-01 00:00:00'),
('exp-0100-00104', 'cnc-0300003', 'supplies',           800, '2021-11-10 00:00:00');
