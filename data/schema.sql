-- ============================================================================
-- مشروع P11: تقليل هدر الطعام في الكافتيريا (الغاية الأممية 12.3)
-- إعداد: زينة (مصممة النظام والبيانات)
-- ملاحظة: متوافق مع SQLite و MySQL مع فرض قيود التحقق (Validation Constraints)
-- ============================================================================

PRAGMA foreign_keys = ON;

-- 1. جدول الأصناف (Menu Items)
CREATE TABLE IF NOT EXISTS menu_items (
    item_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    portion_kg REAL NOT NULL CHECK (portion_kg > 0)
);

-- 2. جدول التقويم الجامعي (Calendar)
CREATE TABLE IF NOT EXISTS Calendar (
    date DATE PRIMARY KEY,
    day_type VARCHAR(20) NOT NULL CHECK (day_type IN ('عادي', 'امتحانات', 'عطلة', 'فعالية')),
    expected_attendance_factor REAL NOT NULL CHECK (expected_attendance_factor >= 0 AND expected_attendance_factor <= 1.5)
);

-- 3. جدول التحضير اليومي (Daily Production)
CREATE TABLE IF NOT EXISTS daily_production (
    prod_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date DATE NOT NULL,
    item_id VARCHAR(10) NOT NULL,
    portions_prepared INTEGER NOT NULL CHECK (portions_prepared >= 0),
    FOREIGN KEY (date) REFERENCES Calendar(date),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id),
    UNIQUE (date, item_id)
);

-- 4. جدول المبيعات اليومية (Daily Sales)
CREATE TABLE IF NOT EXISTS daily_sales (
    sale_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date DATE NOT NULL,
    item_id VARCHAR(10) NOT NULL,
    portions_sold INTEGER NOT NULL CHECK (portions_sold >= 0),
    FOREIGN KEY (date) REFERENCES Calendar(date),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id),
    UNIQUE (date, item_id)
);

-- 5. سجل أوزان الهدر (Waste Log)
CREATE TABLE IF NOT EXISTS waste_log (
    waste_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date DATE NOT NULL,
    item_id VARCHAR(10) NOT NULL,
    type VARCHAR(30) NOT NULL CHECK (type IN ('فائض مطبخ', 'بقايا صحون', 'تلف تخزين', 'مختلط')),
    weight_kg REAL NOT NULL CHECK (weight_kg > 0),
    FOREIGN KEY (date) REFERENCES Calendar(date),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- 6. جدول خطط التحضير المقترحة (Production Plans)
CREATE TABLE IF NOT EXISTS production_plans (
    plan_id VARCHAR(15) PRIMARY KEY,
    date DATE NOT NULL,
    item_id VARCHAR(10) NOT NULL,
    proposed_portions INTEGER NOT NULL CHECK (proposed_portions >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'Approved', 'Rejected')),
    approved_by VARCHAR(50),
    FOREIGN KEY (date) REFERENCES Calendar(date),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- ============================================================================
-- الجداول المشتركة الإلزامية لحوكمة الوكيل (Agent Governance Tables)
-- ============================================================================

-- 7. جدول المستخدمين والصلاحيات (Users)
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('viewer', 'approver', 'admin'))
);

-- 8. سجل عمليات الوكيل (Tool Log) - NFR-05
CREATE TABLE IF NOT EXISTS tool_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    request_id VARCHAR(50) NOT NULL,
    turn INTEGER NOT NULL,
    tool_name VARCHAR(50) NOT NULL,
    input_json TEXT NOT NULL,
    output_json TEXT NOT NULL,
    ok BOOLEAN NOT NULL,
    duration_ms INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 9. سجل الاعتمادات البشرية (Approvals) - NFR-02
CREATE TABLE IF NOT EXISTS approvals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    request_id VARCHAR(50) NOT NULL,
    action VARCHAR(100) NOT NULL,
    decision VARCHAR(20) NOT NULL CHECK (decision IN ('approved', 'rejected')),
    approver_id VARCHAR(50) NOT NULL,
    reason TEXT,
    decided_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (approver_id) REFERENCES users(id)
);

-- 10. جدول التقارير المحفوظة (Reports)
CREATE TABLE IF NOT EXISTS reports (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    request_id VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    body TEXT NOT NULL,
    created_by VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);