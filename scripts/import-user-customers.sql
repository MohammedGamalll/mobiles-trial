-- استيراد عملاء وموردين من user.xlsx
-- العملاء: current_balance الموجب = عليه. الموردين رصيدهم صفر.
-- لو اتشغّل تاني مش هيكرر، لأنه بيستنى رقم الحساب القديم في الملاحظات.
START TRANSACTION;
SET @ar := (SELECT id FROM ledger_accounts WHERE code = '1200' AND active = 1 LIMIT 1);
SET @eq := (SELECT id FROM ledger_accounts WHERE code = '3100' AND active = 1 LIMIT 1);
SET @missing := IF(@ar IS NULL OR @eq IS NULL, 'حساب 1200 أو 3100 مش موجود', NULL);
SELECT IF(@missing IS NULL, 'ledger ok', @missing) AS ledger_check;

-- تامر الجزار (#3)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'تامر الجزار', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01115556417'), NULL, '01115556417'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01115556417'), NULL, '01115556417'), NULL, 'رقم الحساب القديم: 3', 'retail', 'cash', 0, 19345, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 3' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي تامر الجزار', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 19345, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 19345 FROM DUAL WHERE @jrows > 0;

-- الشيخ عوض (#48)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الشيخ عوض', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01100943950'), NULL, '01100943950'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01100943950'), NULL, '01100943950'), NULL, 'رقم الحساب القديم: 48', 'retail', 'cash', 0, 6405, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 48' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي الشيخ عوض', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 6405, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 6405 FROM DUAL WHERE @jrows > 0;

-- احمد عبدالله (#6)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد عبدالله', NULL, NULL, NULL, 'رقم الحساب القديم: 6', 'retail', 'cash', 0, 3000, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 6' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي احمد عبدالله', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 3000, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 3000 FROM DUAL WHERE @jrows > 0;

-- محمد سيد (#2)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد سيد', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01026464013'), NULL, '01026464013'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01026464013'), NULL, '01026464013'), NULL, 'رقم الحساب القديم: 2', 'retail', 'cash', 0, 2185, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 2' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي محمد سيد', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 2185, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 2185 FROM DUAL WHERE @jrows > 0;

-- محل رضا العربي الطالبيه 01117035359 (#221)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل رضا العربي الطالبيه 01117035359', NULL, NULL, NULL, 'رقم الحساب القديم: 221', 'retail', 'cash', 0, 1200, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 221' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي محل رضا العربي الطالبيه 01117035359', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 1200, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 1200 FROM DUAL WHERE @jrows > 0;

-- محمد الزعيم (#41)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد الزعيم', NULL, NULL, NULL, 'رقم الحساب القديم: 41', 'retail', 'cash', 0, 680, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 41' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي محمد الزعيم', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 680, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 680 FROM DUAL WHERE @jrows > 0;

-- حامد هاني (#72)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حامد هاني', NULL, NULL, NULL, 'رقم الحساب القديم: 72', 'retail', 'cash', 0, 440, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 72' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي حامد هاني', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 440, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 440 FROM DUAL WHERE @jrows > 0;

-- حسين محمد سيد (#11)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حسين محمد سيد', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01098192570'), NULL, '01098192570'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01098192570'), NULL, '01098192570'), NULL, 'رقم الحساب القديم: 11', 'retail', 'cash', 0, 435, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 11' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي حسين محمد سيد', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 435, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 435 FROM DUAL WHERE @jrows > 0;

-- شهاب ابو سليم (#30)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'شهاب ابو سليم', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01120868624'), NULL, '01120868624'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01120868624'), NULL, '01120868624'), NULL, 'رقم الحساب القديم: 30', 'retail', 'cash', 0, 400, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 30' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي شهاب ابو سليم', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 400, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 400 FROM DUAL WHERE @jrows > 0;

-- زيزو 5G (#38)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زيزو 5G', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01152515121'), NULL, '01152515121'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01152515121'), NULL, '01152515121'), NULL, 'رقم الحساب القديم: 38', 'retail', 'cash', 0, 400, 1, 'credit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 38' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);
INSERT INTO journal_entries (number, date, description, source, source_id, status)
SELECT CONCAT(s.prefix, '-', LPAD(s.next_number, 4, '0')), '2026-11-30', 'رصيد افتتاحي زيزو 5G', 'customer_opening', @cid, 'posted'
FROM sequences s
WHERE s.name = 'journal' AND @inserted > 0;
SET @jrows := ROW_COUNT();
SET @jid := IF(@jrows > 0, LAST_INSERT_ID(), 0);
UPDATE sequences SET next_number = next_number + 1 WHERE name = 'journal' AND @jrows > 0;
INSERT INTO journal_lines (entry_id, account_id, debit, credit)
SELECT @jid, @ar, 400, 0 FROM DUAL WHERE @jrows > 0
UNION ALL
SELECT @jid, @eq, 0, 400 FROM DUAL WHERE @jrows > 0;

-- حاتم ابو اياد محل الايمان (#9)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حاتم ابو اياد محل الايمان', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111261226'), NULL, '01111261226'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111261226'), NULL, '01111261226'), NULL, 'رقم الحساب القديم: 9', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 9' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سوفت فون التقسيم (#5)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سوفت فون التقسيم', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01104439336'), NULL, '01104439336'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01104439336'), NULL, '01104439336'), NULL, 'رقم الحساب القديم: 5', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 5' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابل رنة خلخال (#13)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابل رنة خلخال', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125656026'), NULL, '01125656026'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125656026'), NULL, '01125656026'), NULL, 'رقم الحساب القديم: 13', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 13' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- هانى الامين (#16)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'هانى الامين', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111033838'), NULL, '01111033838'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111033838'), NULL, '01111033838'), NULL, 'رقم الحساب القديم: 16', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 16' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حسن شلايش (#17)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حسن شلايش', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01063577640'), NULL, '01063577640'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01063577640'), NULL, '01063577640'), NULL, 'رقم الحساب القديم: 17', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 17' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سلمان فون شارع السوق (#18)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سلمان فون شارع السوق', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141390281'), NULL, '01141390281'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141390281'), NULL, '01141390281'), NULL, 'رقم الحساب القديم: 18', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 18' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- 2p (#19)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT '2p', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110984004'), NULL, '01110984004'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110984004'), NULL, '01110984004'), NULL, 'رقم الحساب القديم: 19', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 19' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عمرو البنا (#22)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عمرو البنا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01149696645'), NULL, '01149696645'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01149696645'), NULL, '01149696645'), NULL, 'رقم الحساب القديم: 22', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 22' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- العطار عزبة خير الله (#23)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'العطار عزبة خير الله', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01026761529'), NULL, '01026761529'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01026761529'), NULL, '01026761529'), NULL, 'رقم الحساب القديم: 23', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 23' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الخليج اول جمال (#26)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الخليج اول جمال', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '0115456823'), NULL, '0115456823'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '0115456823'), NULL, '0115456823'), NULL, 'رقم الحساب القديم: 26', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 26' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سليم و حياه عزبة خير الله (#29)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سليم و حياه عزبة خير الله', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110327400'), NULL, '01110327400'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110327400'), NULL, '01110327400'), NULL, 'رقم الحساب القديم: 29', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 29' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ناثينج الدكتور (#10)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ناثينج الدكتور', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154389145'), NULL, '01154389145'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154389145'), NULL, '01154389145'), NULL, 'رقم الحساب القديم: 10', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 10' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمود مكاوى (#31)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمود مكاوى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01027884736'), NULL, '01027884736'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01027884736'), NULL, '01027884736'), NULL, 'رقم الحساب القديم: 31', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 31' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- جلاكسي الدكتور (#7)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'جلاكسي الدكتور', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01100105222'), NULL, '01100105222'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01100105222'), NULL, '01100105222'), NULL, 'رقم الحساب القديم: 7', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 7' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ديدا (#33)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ديدا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01025286527'), NULL, '01025286527'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01025286527'), NULL, '01025286527'), NULL, 'رقم الحساب القديم: 33', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 33' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- بدر علام (#34)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'بدر علام', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01113285246'), NULL, '01113285246'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01113285246'), NULL, '01113285246'), NULL, 'رقم الحساب القديم: 34', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 34' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حازم النخيلى ترسا (#35)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حازم النخيلى ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01280154143'), NULL, '01280154143'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01280154143'), NULL, '01280154143'), NULL, 'رقم الحساب القديم: 35', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 35' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- لاين فون سعد (#36)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'لاين فون سعد', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154778447'), NULL, '01154778447'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154778447'), NULL, '01154778447'), NULL, 'رقم الحساب القديم: 36', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 36' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ستار فون ابو زارع (#37)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ستار فون ابو زارع', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01030597231'), NULL, '01030597231'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01030597231'), NULL, '01030597231'), NULL, 'رقم الحساب القديم: 37', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 37' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عمر فتحى محل افيكس المدبح جيزه (#32)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عمر فتحى محل افيكس المدبح جيزه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01115813793'), NULL, '01115813793'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01115813793'), NULL, '01115813793'), NULL, 'رقم الحساب القديم: 32', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 32' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- دكتور المحمول ترسا (#39)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'دكتور المحمول ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01155228557'), NULL, '01155228557'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01155228557'), NULL, '01155228557'), NULL, 'رقم الحساب القديم: 39', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 39' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اولاد مكاوى1 (#40)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اولاد مكاوى1', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01093644694'), NULL, '01093644694'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01093644694'), NULL, '01093644694'), NULL, 'رقم الحساب القديم: 40', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 40' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سامح عبدالله (#28)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سامح عبدالله', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154694473'), NULL, '01154694473'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154694473'), NULL, '01154694473'), NULL, 'رقم الحساب القديم: 28', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 28' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زلطه ستور الساقيه (#42)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زلطه ستور الساقيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01104306414'), NULL, '01104306414'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01104306414'), NULL, '01104306414'), NULL, 'رقم الحساب القديم: 42', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 42' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابو المجد (#43)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابو المجد', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01120058662'), NULL, '01120058662'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01120058662'), NULL, '01120058662'), NULL, 'رقم الحساب القديم: 43', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 43' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- AI ايفون شارع المصطفى (#45)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'AI ايفون شارع المصطفى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01150329688'), NULL, '01150329688'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01150329688'), NULL, '01150329688'), NULL, 'رقم الحساب القديم: 45', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 45' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- يوسف الشبح ترسا (#46)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'يوسف الشبح ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141268923'), NULL, '01141268923'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141268923'), NULL, '01141268923'), NULL, 'رقم الحساب القديم: 46', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 46' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- دردشه ترسا (#4)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'دردشه ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01102597820'), NULL, '01102597820'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01102597820'), NULL, '01102597820'), 'كبرى ترسا', 'رقم الحساب القديم: 4', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 4' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- رامي عبدو (#49)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'رامي عبدو', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01117290868'), NULL, '01117290868'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01117290868'), NULL, '01117290868'), NULL, 'رقم الحساب القديم: 49', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 49' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الشيخ محمود (#50)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الشيخ محمود', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111222068'), NULL, '01111222068'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111222068'), NULL, '01111222068'), NULL, 'رقم الحساب القديم: 50', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 50' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حمو ستور ترسا (#51)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حمو ستور ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01155436675'), NULL, '01155436675'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01155436675'), NULL, '01155436675'), NULL, 'رقم الحساب القديم: 51', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 51' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سيلفى ترسا (#52)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سيلفى ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01092493394'), NULL, '01092493394'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01092493394'), NULL, '01092493394'), NULL, 'رقم الحساب القديم: 52', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 52' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- منه فون عزبة خير الله (#53)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'منه فون عزبة خير الله', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01032308343'), NULL, '01032308343'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01032308343'), NULL, '01032308343'), NULL, 'رقم الحساب القديم: 53', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 53' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمد تالا فون المنيل (#15)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد تالا فون المنيل', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01013114071'), NULL, '01013114071'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01013114071'), NULL, '01013114071'), NULL, 'رقم الحساب القديم: 15', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 15' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ملوك الجدعنه (#55)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ملوك الجدعنه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01146270603'), NULL, '01146270603'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01146270603'), NULL, '01146270603'), NULL, 'رقم الحساب القديم: 55', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 55' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- يوسف فون النزله (#56)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'يوسف فون النزله', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125571419'), NULL, '01125571419'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125571419'), NULL, '01125571419'), NULL, 'رقم الحساب القديم: 56', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 56' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المتر عبادى (#57)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المتر عبادى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01102772710'), NULL, '01102772710'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01102772710'), NULL, '01102772710'), NULL, 'رقم الحساب القديم: 57', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 57' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- احمد اسواق دبي (#58)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد اسواق دبي', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01112629270'), NULL, '01112629270'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01112629270'), NULL, '01112629270'), NULL, 'رقم الحساب القديم: 58', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 58' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ميدو فخراني (#59)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ميدو فخراني', NULL, NULL, NULL, 'رقم الحساب القديم: 59', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 59' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اون لاين الفخراني (#60)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اون لاين الفخراني', NULL, NULL, NULL, 'رقم الحساب القديم: 60', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 60' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- جو فون (#61)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'جو فون', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01144611993'), NULL, '01144611993'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01144611993'), NULL, '01144611993'), NULL, 'رقم الحساب القديم: 61', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 61' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كريم علي ضجه (#62)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كريم علي ضجه', NULL, NULL, NULL, 'رقم الحساب القديم: 62', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 62' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مهاب (#63)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مهاب', NULL, NULL, NULL, 'رقم الحساب القديم: 63', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 63' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الشعراوي 01101229298 (#64)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الشعراوي 01101229298', NULL, NULL, NULL, 'رقم الحساب القديم: 64', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 64' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اسلام محل الشرف شارع السلام (#65)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اسلام محل الشرف شارع السلام', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01122708024'), NULL, '01122708024'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01122708024'), NULL, '01122708024'), NULL, 'رقم الحساب القديم: 65', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 65' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- العتاوله الكولدير (#66)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'العتاوله الكولدير', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01143050920'), NULL, '01143050920'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01143050920'), NULL, '01143050920'), NULL, 'رقم الحساب القديم: 66', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 66' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- جراند فون النزله (#67)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'جراند فون النزله', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01126264343'), NULL, '01126264343'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01126264343'), NULL, '01126264343'), NULL, 'رقم الحساب القديم: 67', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 67' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مازن منيل (#68)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مازن منيل', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01063466619'), NULL, '01063466619'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01063466619'), NULL, '01063466619'), NULL, 'رقم الحساب القديم: 68', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 68' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- فجر الاسلام (#69)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'فجر الاسلام', NULL, NULL, NULL, 'رقم الحساب القديم: 69', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 69' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مودي (#70)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مودي', NULL, NULL, NULL, 'رقم الحساب القديم: 70', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 70' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عرباوي شارع العلا جاردن (#71)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عرباوي شارع العلا جاردن', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '012229164021'), NULL, '012229164021'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '012229164021'), NULL, '012229164021'), NULL, 'رقم الحساب القديم: 71', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 71' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اللولى فون شارع كولدير (#54)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اللولى فون شارع كولدير', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01120902035'), NULL, '01120902035'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01120902035'), NULL, '01120902035'), NULL, 'رقم الحساب القديم: 54', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 54' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- vip العلا جاردن (#73)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'vip العلا جاردن', NULL, NULL, NULL, 'رقم الحساب القديم: 73', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 73' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عالم الموبيلات الفخراني (#74)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عالم الموبيلات الفخراني', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '0115217721'), NULL, '0115217721'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '0115217721'), NULL, '0115217721'), NULL, 'رقم الحساب القديم: 74', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 74' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المصرى نص الدنيا 01147478009 (#75)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المصرى نص الدنيا 01147478009', NULL, NULL, NULL, 'رقم الحساب القديم: 75', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 75' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اسامه استور منيل (#77)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اسامه استور منيل', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01029813300'), NULL, '01029813300'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01029813300'), NULL, '01029813300'), NULL, 'رقم الحساب القديم: 77', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 77' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المجد ترسا (#78)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المجد ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01123682740'), NULL, '01123682740'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01123682740'), NULL, '01123682740'), NULL, 'رقم الحساب القديم: 78', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 78' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كريم توينز (#79)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كريم توينز', NULL, NULL, NULL, 'رقم الحساب القديم: 79', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 79' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- نص الدنيا 2 (#80)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'نص الدنيا 2', NULL, NULL, NULL, 'رقم الحساب القديم: 80', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 80' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- جامايكا الساقيه (#81)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'جامايكا الساقيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01140001086'), NULL, '01140001086'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01140001086'), NULL, '01140001086'), NULL, 'رقم الحساب القديم: 81', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 81' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- شاشه واسكرينه (#83)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'شاشه واسكرينه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01103031894'), NULL, '01103031894'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01103031894'), NULL, '01103031894'), NULL, 'رقم الحساب القديم: 83', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 83' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل شاشه (#84)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل شاشه', NULL, NULL, NULL, 'رقم الحساب القديم: 84', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 84' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اوبو شارع الدكتور (#85)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اوبو شارع الدكتور', NULL, NULL, NULL, 'رقم الحساب القديم: 85', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 85' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حازم ارض عبد الهادي (#86)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حازم ارض عبد الهادي', NULL, NULL, NULL, 'رقم الحساب القديم: 86', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 86' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مكه السلام (#87)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مكه السلام', NULL, NULL, NULL, 'رقم الحساب القديم: 87', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 87' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- نجفه جبسه (#88)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'نجفه جبسه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01026718827'), NULL, '01026718827'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01026718827'), NULL, '01026718827'), NULL, 'رقم الحساب القديم: 88', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 88' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حمو استور (#89)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حمو استور', NULL, NULL, NULL, 'رقم الحساب القديم: 89', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 89' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زمزم المصطفي (#90)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زمزم المصطفي', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125423378'), NULL, '01125423378'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125423378'), NULL, '01125423378'), NULL, 'رقم الحساب القديم: 90', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 90' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اللولى الثلاثيى عمرانيه (#91)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اللولى الثلاثيى عمرانيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01012910776'), NULL, '01012910776'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01012910776'), NULL, '01012910776'), NULL, 'رقم الحساب القديم: 91', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 91' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- جلاكسي ابو زارع (#92)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'جلاكسي ابو زارع', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01144500007'), NULL, '01144500007'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01144500007'), NULL, '01144500007'), NULL, 'رقم الحساب القديم: 92', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 92' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الشاعر (#93)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الشاعر', NULL, NULL, NULL, 'رقم الحساب القديم: 93', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 93' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مصطفى نصر شارع مجلع رومانى (#94)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مصطفى نصر شارع مجلع رومانى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114044147'), NULL, '01114044147'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114044147'), NULL, '01114044147'), NULL, 'رقم الحساب القديم: 94', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 94' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابانوب (#95)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابانوب', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01123287196'), NULL, '01123287196'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01123287196'), NULL, '01123287196'), NULL, 'رقم الحساب القديم: 95', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 95' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ناثينج ابو زارع (#96)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ناثينج ابو زارع', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01155334939'), NULL, '01155334939'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01155334939'), NULL, '01155334939'), NULL, 'رقم الحساب القديم: 96', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 96' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كسر زيرو امام النقطه (#97)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كسر زيرو امام النقطه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01109463588'), NULL, '01109463588'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01109463588'), NULL, '01109463588'), NULL, 'رقم الحساب القديم: 97', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 97' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- احمد جاد شارع ابو طيره (#98)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد جاد شارع ابو طيره', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01127279965'), NULL, '01127279965'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01127279965'), NULL, '01127279965'), NULL, 'رقم الحساب القديم: 98', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 98' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- بى ذا بست خاتم المرسلين (#99)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'بى ذا بست خاتم المرسلين', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01112092340'), NULL, '01112092340'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01112092340'), NULL, '01112092340'), NULL, 'رقم الحساب القديم: 99', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 99' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- جابر بورا (#100)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'جابر بورا', NULL, NULL, NULL, 'رقم الحساب القديم: 100', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 100' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابراهيم ابو الدبل (#101)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابراهيم ابو الدبل', NULL, NULL, NULL, 'رقم الحساب القديم: 101', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 101' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ديلر ايفون شارع السلام عمرانيه (#102)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ديلر ايفون شارع السلام عمرانيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01151581961'), NULL, '01151581961'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01151581961'), NULL, '01151581961'), NULL, 'رقم الحساب القديم: 102', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 102' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- m and a ابوالنمرس (#103)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'm and a ابوالنمرس', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01124856022'), NULL, '01124856022'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01124856022'), NULL, '01124856022'), NULL, 'رقم الحساب القديم: 103', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 103' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حمزه فون ابو زارع (#104)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حمزه فون ابو زارع', NULL, NULL, NULL, 'رقم الحساب القديم: 104', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 104' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- رنه فون ابو زارع (#105)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'رنه فون ابو زارع', NULL, NULL, NULL, 'رقم الحساب القديم: 105', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 105' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- يحي مجلع رومانى (#106)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'يحي مجلع رومانى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01044545517'), NULL, '01044545517'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01044545517'), NULL, '01044545517'), NULL, 'رقم الحساب القديم: 106', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 106' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- توشكا شارع النادى (#107)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'توشكا شارع النادى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125475581'), NULL, '01125475581'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01125475581'), NULL, '01125475581'), NULL, 'رقم الحساب القديم: 107', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 107' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اسامه العو ترسا (#108)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اسامه العو ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01106013604'), NULL, '01106013604'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01106013604'), NULL, '01106013604'), NULL, 'رقم الحساب القديم: 108', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 108' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- افيكت شارع السلام (#109)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'افيكت شارع السلام', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141013320'), NULL, '01141013320'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141013320'), NULL, '01141013320'), NULL, 'رقم الحساب القديم: 109', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 109' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- رشدى (#110)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'رشدى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141607787'), NULL, '01141607787'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01141607787'), NULL, '01141607787'), NULL, 'رقم الحساب القديم: 110', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 110' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كريم عزبه خير الله (#111)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كريم عزبه خير الله', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01144951158'), NULL, '01144951158'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01144951158'), NULL, '01144951158'), NULL, 'رقم الحساب القديم: 111', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 111' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اللولي فون شارع الكولدير (#112)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اللولي فون شارع الكولدير', NULL, NULL, NULL, 'رقم الحساب القديم: 112', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 112' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- يوسف (#113)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'يوسف', NULL, NULL, NULL, 'رقم الحساب القديم: 113', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 113' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- العالمى عادل امام (#114)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'العالمى عادل امام', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116661938'), NULL, '01116661938'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116661938'), NULL, '01116661938'), NULL, 'رقم الحساب القديم: 114', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 114' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الاقصى فون كونيسه (#115)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الاقصى فون كونيسه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01128002804'), NULL, '01128002804'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01128002804'), NULL, '01128002804'), NULL, 'رقم الحساب القديم: 115', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 115' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- فيت بوكس ابو النمرس (#116)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'فيت بوكس ابو النمرس', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111607508'), NULL, '01111607508'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01111607508'), NULL, '01111607508'), NULL, 'رقم الحساب القديم: 116', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 116' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- فريده فون (#117)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'فريده فون', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01127250922'), NULL, '01127250922'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01127250922'), NULL, '01127250922'), NULL, 'رقم الحساب القديم: 117', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 117' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- القماش (#118)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'القماش', NULL, NULL, NULL, 'رقم الحساب القديم: 118', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 118' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابو كيان (#119)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابو كيان', NULL, NULL, NULL, 'رقم الحساب القديم: 119', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 119' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سيد زمزم (#120)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سيد زمزم', NULL, NULL, NULL, 'رقم الحساب القديم: 120', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 120' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- احمد جودا (#121)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد جودا', NULL, NULL, NULL, 'رقم الحساب القديم: 121', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 121' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- وليد الجوكر اخر ابو زارع (#122)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'وليد الجوكر اخر ابو زارع', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01044016209'), NULL, '01044016209'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01044016209'), NULL, '01044016209'), NULL, 'رقم الحساب القديم: 122', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 122' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- خالد عبقرينو اخر شارع جمال (#123)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'خالد عبقرينو اخر شارع جمال', NULL, NULL, NULL, 'رقم الحساب القديم: 123', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 123' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سمارت هوس01008101263 (#124)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سمارت هوس01008101263', NULL, NULL, NULL, 'رقم الحساب القديم: 124', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 124' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اندرويد شارع كولدير (#125)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اندرويد شارع كولدير', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01149413934'), NULL, '01149413934'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01149413934'), NULL, '01149413934'), NULL, 'رقم الحساب القديم: 125', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 125' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سما كمبيوتر (#126)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سما كمبيوتر', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01124220412'), NULL, '01124220412'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01124220412'), NULL, '01124220412'), NULL, 'رقم الحساب القديم: 126', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 126' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابو ماذن ستور ارض عبد الهادى (#128)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابو ماذن ستور ارض عبد الهادى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01143386544'), NULL, '01143386544'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01143386544'), NULL, '01143386544'), NULL, 'رقم الحساب القديم: 128', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 128' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الانصارى شارع الانوار (#129)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الانصارى شارع الانوار', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01224128427'), NULL, '01224128427'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01224128427'), NULL, '01224128427'), NULL, 'رقم الحساب القديم: 129', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 129' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كريم سعفان 01155769163 (#130)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كريم سعفان 01155769163', NULL, NULL, NULL, 'رقم الحساب القديم: 130', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 130' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مسمع ترسا (#131)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مسمع ترسا', NULL, NULL, NULL, 'رقم الحساب القديم: 131', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 131' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مسمع ترسا 01145217497 (#132)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مسمع ترسا 01145217497', NULL, NULL, NULL, 'رقم الحساب القديم: 132', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 132' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمد العاجز ابو النمرس (#133)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد العاجز ابو النمرس', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116833733'), NULL, '01116833733'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116833733'), NULL, '01116833733'), NULL, 'رقم الحساب القديم: 133', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 133' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- امبابي النزله 01149392991 (#134)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'امبابي النزله 01149392991', NULL, NULL, NULL, 'رقم الحساب القديم: 134', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 134' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الخليجى مصر والسودان (#135)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الخليجى مصر والسودان', NULL, NULL, NULL, 'رقم الحساب القديم: 135', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 135' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المعلم (#136)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المعلم', NULL, NULL, NULL, 'رقم الحساب القديم: 136', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 136' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمد مسعد كوبري العريشه (#137)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد مسعد كوبري العريشه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01127655724'), NULL, '01127655724'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01127655724'), NULL, '01127655724'), NULL, 'رقم الحساب القديم: 137', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 137' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- احمد تيتو (#138)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد تيتو', NULL, NULL, NULL, 'رقم الحساب القديم: 138', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 138' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كابيتو امام جامع السلام (#139)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كابيتو امام جامع السلام', NULL, NULL, NULL, 'رقم الحساب القديم: 139', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 139' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ميزو فون الجزيره شارع النادى (#140)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ميزو فون الجزيره شارع النادى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01070439041'), NULL, '01070439041'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01070439041'), NULL, '01070439041'), NULL, 'رقم الحساب القديم: 140', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 140' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عبدو مسعد عند جامع الزوايه ابو النمرس 01108622114 (#141)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عبدو مسعد عند جامع الزوايه ابو النمرس 01108622114', NULL, NULL, NULL, 'رقم الحساب القديم: 141', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 141' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل اسكرينه خاتم المرسلين اما الكنسيه (#142)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل اسكرينه خاتم المرسلين اما الكنسيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114401504'), NULL, '01114401504'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114401504'), NULL, '01114401504'), NULL, 'رقم الحساب القديم: 142', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 142' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عمرو عربي الاقصى فون (#143)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عمرو عربي الاقصى فون', NULL, NULL, NULL, 'رقم الحساب القديم: 143', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 143' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- رنه خلخال (#144)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'رنه خلخال', NULL, NULL, NULL, 'رقم الحساب القديم: 144', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 144' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عباد الرحمن شارع الموبيليا (#145)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عباد الرحمن شارع الموبيليا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01119488649'), NULL, '01119488649'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01119488649'), NULL, '01119488649'), NULL, 'رقم الحساب القديم: 145', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 145' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمد عبد الوهاب ابو النمرس (#146)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد عبد الوهاب ابو النمرس', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01153216887'), NULL, '01153216887'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01153216887'), NULL, '01153216887'), NULL, 'رقم الحساب القديم: 146', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 146' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- نمبر وان كولدير (#147)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'نمبر وان كولدير', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01129383337'), NULL, '01129383337'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01129383337'), NULL, '01129383337'), NULL, 'رقم الحساب القديم: 147', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 147' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل السايح الزهراء (#148)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل السايح الزهراء', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110958787'), NULL, '01110958787'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110958787'), NULL, '01110958787'), NULL, 'رقم الحساب القديم: 148', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 148' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زيزو فون الجيزه شارع الصناديلي (#149)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زيزو فون الجيزه شارع الصناديلي', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01118087514'), NULL, '01118087514'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01118087514'), NULL, '01118087514'), NULL, 'رقم الحساب القديم: 149', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 149' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل سمارت خلف مترو ام المصريين (#150)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل سمارت خلف مترو ام المصريين', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01014858353'), NULL, '01014858353'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01014858353'), NULL, '01014858353'), NULL, 'رقم الحساب القديم: 150', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 150' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مليجى (#151)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مليجى', NULL, NULL, NULL, 'رقم الحساب القديم: 151', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 151' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل البوب فون 01007453209 (#152)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل البوب فون 01007453209', NULL, NULL, NULL, 'رقم الحساب القديم: 152', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 152' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الكابتن الكونيسه 01119613100 (#153)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الكابتن الكونيسه 01119613100', NULL, NULL, NULL, 'رقم الحساب القديم: 153', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 153' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- احمد رزق الله كولدير 01066731280 (#154)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد رزق الله كولدير 01066731280', NULL, NULL, NULL, 'رقم الحساب القديم: 154', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 154' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المهندس شارع الموتمر (#155)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المهندس شارع الموتمر', NULL, NULL, NULL, 'رقم الحساب القديم: 155', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 155' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المهندس شارع الموتمر 01150641690 (#156)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المهندس شارع الموتمر 01150641690', NULL, NULL, NULL, 'رقم الحساب القديم: 156', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 156' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مازن شارع ابو زارع (#157)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مازن شارع ابو زارع', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01010581536'), NULL, '01010581536'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01010581536'), NULL, '01010581536'), NULL, 'رقم الحساب القديم: 157', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 157' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- احمد حمدي ترسا (#158)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد حمدي ترسا', NULL, NULL, NULL, 'رقم الحساب القديم: 158', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 158' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كريم 01284856917 (#159)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كريم 01284856917', NULL, NULL, NULL, 'رقم الحساب القديم: 159', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 159' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابو عمر (#160)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابو عمر', NULL, NULL, NULL, 'رقم الحساب القديم: 160', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 160' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- 18992 (#161)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT '18992', NULL, NULL, NULL, 'رقم الحساب القديم: 161', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 161' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حماده ميجا ستور الكونيسه (#162)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حماده ميجا ستور الكونيسه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110584591'), NULL, '01110584591'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01110584591'), NULL, '01110584591'), NULL, 'رقم الحساب القديم: 162', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 162' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الكينج ابو النمرس (#163)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الكينج ابو النمرس', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01150369638'), NULL, '01150369638'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01150369638'), NULL, '01150369638'), NULL, 'رقم الحساب القديم: 163', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 163' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الوكيل (#164)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الوكيل', NULL, NULL, NULL, 'رقم الحساب القديم: 164', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 164' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سمسم (#165)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سمسم', NULL, NULL, NULL, 'رقم الحساب القديم: 165', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 165' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- كامبيو نور (#166)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'كامبيو نور', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01024890043'), NULL, '01024890043'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01024890043'), NULL, '01024890043'), NULL, 'رقم الحساب القديم: 166', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 166' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اوبو الرحاب كوبرى بدوى (#167)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اوبو الرحاب كوبرى بدوى', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116020842'), NULL, '01116020842'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116020842'), NULL, '01116020842'), NULL, 'رقم الحساب القديم: 167', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 167' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- لمونه (#168)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'لمونه', NULL, NULL, NULL, 'رقم الحساب القديم: 168', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 168' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل زووم كوبرى ترسا (#169)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل زووم كوبرى ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116445963'), NULL, '01116445963'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01116445963'), NULL, '01116445963'), NULL, 'رقم الحساب القديم: 169', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 169' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- درش فون الجيزه (#170)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'درش فون الجيزه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154186490'), NULL, '01154186490'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01154186490'), NULL, '01154186490'), NULL, 'رقم الحساب القديم: 170', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 170' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمود محل نجم مصر شارع الحريه (#171)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمود محل نجم مصر شارع الحريه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01149991990'), NULL, '01149991990'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01149991990'), NULL, '01149991990'), NULL, 'رقم الحساب القديم: 171', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 171' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الشيخ مصطفي (#172)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الشيخ مصطفي', NULL, NULL, NULL, 'رقم الحساب القديم: 172', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 172' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- هاى تك اول شارع الجامع (#173)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'هاى تك اول شارع الجامع', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01044705739'), NULL, '01044705739'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01044705739'), NULL, '01044705739'), NULL, 'رقم الحساب القديم: 173', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 173' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- j,wd (#174)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'j,wd', NULL, NULL, NULL, 'رقم الحساب القديم: 174', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 174' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- احمد شاشه (#175)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'احمد شاشه', NULL, NULL, NULL, 'رقم الحساب القديم: 175', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 175' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حكايه ابو زارع (#176)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حكايه ابو زارع', NULL, NULL, NULL, 'رقم الحساب القديم: 176', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 176' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- استار فون (#177)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'استار فون', NULL, NULL, NULL, 'رقم الحساب القديم: 177', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 177' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عم طه (#178)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عم طه', NULL, NULL, NULL, 'رقم الحساب القديم: 178', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 178' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الحمد ستور الساقيه (#179)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الحمد ستور الساقيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114322932'), NULL, '01114322932'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114322932'), NULL, '01114322932'), NULL, 'رقم الحساب القديم: 179', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 179' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المتوكل ترسا (#180)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المتوكل ترسا', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01007030426'), NULL, '01007030426'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01007030426'), NULL, '01007030426'), NULL, 'رقم الحساب القديم: 180', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 180' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- سعيد مكه (#181)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'سعيد مكه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114937156'), NULL, '01114937156'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01114937156'), NULL, '01114937156'), NULL, 'رقم الحساب القديم: 181', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 181' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مازن ستور ارض عبد الهادى (#182)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'مازن ستور ارض عبد الهادى', NULL, NULL, NULL, 'رقم الحساب القديم: 182', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 182' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل محمد محسن كوبري العريشه (#183)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل محمد محسن كوبري العريشه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01142766924'), NULL, '01142766924'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01142766924'), NULL, '01142766924'), NULL, 'رقم الحساب القديم: 183', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 183' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- خالد طنطاوى شبرامنت عزبة الاربعين (#184)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'خالد طنطاوى شبرامنت عزبة الاربعين', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01121818952'), NULL, '01121818952'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01121818952'), NULL, '01121818952'), NULL, 'رقم الحساب القديم: 184', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 184' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زلاط اول المستشفي (#185)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زلاط اول المستشفي', NULL, NULL, NULL, 'رقم الحساب القديم: 185', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 185' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زلاط اول المستشفي 01119973079 (#186)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زلاط اول المستشفي 01119973079', NULL, NULL, NULL, 'رقم الحساب القديم: 186', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 186' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اكس فون الكونسيه (#187)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اكس فون الكونسيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01028452826'), NULL, '01028452826'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01028452826'), NULL, '01028452826'), NULL, 'رقم الحساب القديم: 187', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 187' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ويحه ستور منيل (#188)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ويحه ستور منيل', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01060156991'), NULL, '01060156991'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01060156991'), NULL, '01060156991'), NULL, 'رقم الحساب القديم: 188', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 188' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- هندسه استور شارع جمال 01130244651 (#189)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'هندسه استور شارع جمال 01130244651', NULL, NULL, NULL, 'رقم الحساب القديم: 189', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 189' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- شقو فون جزيره الدهب 01101905827 (#190)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'شقو فون جزيره الدهب 01101905827', NULL, NULL, NULL, 'رقم الحساب القديم: 190', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 190' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المهندس شيخ العرب 01151371993 (#191)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المهندس شيخ العرب 01151371993', NULL, NULL, NULL, 'رقم الحساب القديم: 191', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 191' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- 7919 (#192)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT '7919', NULL, NULL, NULL, 'رقم الحساب القديم: 192', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 192' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المجد ترسا 2 (#193)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المجد ترسا 2', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01104306548'), NULL, '01104306548'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01104306548'), NULL, '01104306548'), NULL, 'رقم الحساب القديم: 193', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 193' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المنسى ستور شارع السلام عمرانيه (#194)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المنسى ستور شارع السلام عمرانيه', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01223910205'), NULL, '01223910205'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01223910205'), NULL, '01223910205'), NULL, 'رقم الحساب القديم: 194', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 194' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اسوق دبي الطالبيه 01120833197 (#195)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اسوق دبي الطالبيه 01120833197', NULL, NULL, NULL, 'رقم الحساب القديم: 195', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 195' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زلطه استور شارع المستشفي كشرى الباشا 0111 (#196)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زلطه استور شارع المستشفي كشرى الباشا 0111', NULL, NULL, NULL, 'رقم الحساب القديم: 196', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 196' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عالم الموبيلات الجيزه 01132332637 (#197)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عالم الموبيلات الجيزه 01132332637', NULL, NULL, NULL, 'رقم الحساب القديم: 197', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 197' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اسكرينه وجراب جامع الزويه ابو النمرس (#198)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اسكرينه وجراب جامع الزويه ابو النمرس', NULL, NULL, NULL, 'رقم الحساب القديم: 198', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 198' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- يوسف تبع العتاوله (#199)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'يوسف تبع العتاوله', NULL, NULL, NULL, 'رقم الحساب القديم: 199', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 199' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- المدير ساقيه مكي 01123456945 (#200)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'المدير ساقيه مكي 01123456945', NULL, NULL, NULL, 'رقم الحساب القديم: 200', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 200' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل الكينج كوبري العريشه امام سنتر فريده 01108622114 (#201)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل الكينج كوبري العريشه امام سنتر فريده 01108622114', NULL, NULL, NULL, 'رقم الحساب القديم: 201', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 201' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- يحي التركي (#202)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'يحي التركي', NULL, NULL, NULL, 'رقم الحساب القديم: 202', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 202' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل تيك الكولدير 01116053297 (#203)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل تيك الكولدير 01116053297', NULL, NULL, NULL, 'رقم الحساب القديم: 203', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 203' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- علي استور منيل 01069053251 (#204)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'علي استور منيل 01069053251', NULL, NULL, NULL, 'رقم الحساب القديم: 204', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 204' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل ابل عزبه البجباشي 01118371321 (#205)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل ابل عزبه البجباشي 01118371321', NULL, NULL, NULL, 'رقم الحساب القديم: 205', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 205' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- القاضى فون الزهراء 01145556463 (#206)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'القاضى فون الزهراء 01145556463', NULL, NULL, NULL, 'رقم الحساب القديم: 206', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 206' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الرضوان الكولدير 01116053297 (#207)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الرضوان الكولدير 01116053297', NULL, NULL, NULL, 'رقم الحساب القديم: 207', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 207' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زون منيل شيحه 01007879568 (#208)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زون منيل شيحه 01007879568', NULL, NULL, NULL, 'رقم الحساب القديم: 208', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 208' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- هادي عرفه (#209)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'هادي عرفه', NULL, NULL, NULL, 'رقم الحساب القديم: 209', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 209' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- عبد العزيز عند 2p (#210)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'عبد العزيز عند 2p', NULL, NULL, NULL, 'رقم الحساب القديم: 210', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 210' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل هشام شارعالمستشفي 01014858353 (#211)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل هشام شارعالمستشفي 01014858353', NULL, NULL, NULL, 'رقم الحساب القديم: 211', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 211' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- حسن فون امام مدرسه اللولي شارع الدكتور 01147950057 (#212)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'حسن فون امام مدرسه اللولي شارع الدكتور 01147950057', NULL, NULL, NULL, 'رقم الحساب القديم: 212', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 212' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ابو كيان01145341791 (#214)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ابو كيان01145341791', NULL, NULL, NULL, 'رقم الحساب القديم: 214', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 214' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- الزوز مساكن ابو النمرس 01145406166 (#215)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'الزوز مساكن ابو النمرس 01145406166', NULL, NULL, NULL, 'رقم الحساب القديم: 215', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 215' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زيزو الجزار 01070070275 (#216)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زيزو الجزار 01070070275', NULL, NULL, NULL, 'رقم الحساب القديم: 216', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 216' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- زيزو الجزار الثلاثيني 01070070275 (#217)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'زيزو الجزار الثلاثيني 01070070275', NULL, NULL, NULL, 'رقم الحساب القديم: 217', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 217' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محل المصطفي شارع الجامع (#218)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محل المصطفي شارع الجامع', NULL, NULL, NULL, 'رقم الحساب القديم: 218', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 218' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- جمايكا الساقيه 01120902035 (#219)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'جمايكا الساقيه 01120902035', NULL, NULL, NULL, 'رقم الحساب القديم: 219', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 219' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- اوبشن وان شارع الجزر امام مدرسه بيرميدز (#220)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'اوبشن وان شارع الجزر امام مدرسه بيرميدز', NULL, NULL, NULL, 'رقم الحساب القديم: 220', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 220' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمد بدر  محل الوحش (#8)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد بدر  محل الوحش', IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01121316871'), NULL, '01121316871'), IF(EXISTS(SELECT 1 FROM customers WHERE phone = '01121316871'), NULL, '01121316871'), NULL, 'رقم الحساب القديم: 8', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 8' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- محمد عادل 01013114071 (#222)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'محمد عادل 01013114071', NULL, NULL, NULL, 'رقم الحساب القديم: 222', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 222' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- ميدو فون عمرانيه 01007810916 (#223)
INSERT INTO customers (name, phone, whatsapp, address, notes, customer_type, payment_terms, credit_limit, current_balance, active, account_kind, discount_pct, sell_price)
SELECT 'ميدو فون عمرانيه 01007810916', NULL, NULL, NULL, 'رقم الحساب القديم: 223', 'retail', 'cash', 0, 0, 1, 'debit', 0, 0
FROM DUAL
WHERE @missing IS NULL
  AND NOT EXISTS (SELECT 1 FROM customers WHERE notes = 'رقم الحساب القديم: 223' AND deleted_at IS NULL);
SET @inserted := ROW_COUNT();
SET @cid := IF(@inserted > 0, LAST_INSERT_ID(), 0);

-- مورد الوزيرى (#20)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'الوزيرى', NULL, NULL, 'رقم الحساب القديم: 20', 0, 'EGP', 'الوزيرى'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 20' AND deleted_at IS NULL);

-- مورد الحشاش (#24)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'الحشاش', NULL, NULL, 'رقم الحساب القديم: 24', 0, 'EGP', 'الحشاش'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 24' AND deleted_at IS NULL);

-- مورد استوب (#25)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'استوب', NULL, NULL, 'رقم الحساب القديم: 25', 0, 'EGP', 'استوب'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 25' AND deleted_at IS NULL);

-- مورد التوحيد (#27)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'التوحيد', NULL, NULL, 'رقم الحساب القديم: 27', 0, 'EGP', 'التوحيد'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 27' AND deleted_at IS NULL);

-- مورد خفاجي (#14)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'خفاجي', NULL, NULL, 'رقم الحساب القديم: 14', 0, 'EGP', 'خفاجي'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 14' AND deleted_at IS NULL);

-- مورد IK (#44)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'IK', NULL, NULL, 'رقم الحساب القديم: 44', 0, 'EGP', 'IK'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 44' AND deleted_at IS NULL);

-- مورد ابو زياد تولز (#47)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'ابو زياد تولز', NULL, NULL, 'رقم الحساب القديم: 47', 0, 'EGP', 'ابو زياد تولز'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 47' AND deleted_at IS NULL);

-- مورد نمبر وان (#82)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'نمبر وان', NULL, NULL, 'رقم الحساب القديم: 82', 0, 'EGP', 'نمبر وان'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 82' AND deleted_at IS NULL);

-- مورد الحمد (#127)
INSERT INTO suppliers (name, phone, address, notes, balance, currency, contact_name)
SELECT 'الحمد', NULL, NULL, 'رقم الحساب القديم: 127', 0, 'EGP', 'الحمد'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE notes = 'رقم الحساب القديم: 127' AND deleted_at IS NULL);

COMMIT;
SELECT COUNT(*) AS customers_imported FROM customers WHERE notes LIKE 'رقم الحساب القديم:%' AND deleted_at IS NULL;
SELECT ROUND(SUM(current_balance), 2) AS debt_total FROM customers WHERE notes LIKE 'رقم الحساب القديم:%' AND deleted_at IS NULL;
SELECT COUNT(*) AS suppliers_imported FROM suppliers WHERE notes LIKE 'رقم الحساب القديم:%' AND deleted_at IS NULL;
