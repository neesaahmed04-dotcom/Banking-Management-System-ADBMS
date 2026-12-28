-- Useful reports and ADBMS demonstration queries

-- 1. All customers and their accounts (JOIN).
SELECT c.customer_id, c.first_name, c.last_name, a.account_number,
       a.account_type, a.balance, a.account_status
FROM customer c
JOIN account_holder ah ON ah.customer_id = c.customer_id
JOIN account a ON a.account_id = ah.account_id
ORDER BY c.customer_id, a.account_id;

-- 2. Customers with more than one account (GROUP BY / HAVING).
SELECT c.customer_id, c.first_name, c.last_name, COUNT(*) AS account_count
FROM customer c
JOIN account_holder ah ON ah.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(*) > 1;

-- 3. Transaction statement for a selected account.
SELECT transaction_id, transaction_type, amount, description, reference_code, created_at
FROM account_transaction
WHERE account_id = 1
ORDER BY created_at DESC;

-- 4. Total deposits and withdrawals by account.
SELECT account_id,
       SUM(amount) FILTER (WHERE transaction_type IN ('DEPOSIT','TRANSFER_IN')) AS money_in,
       SUM(amount) FILTER (WHERE transaction_type IN ('WITHDRAWAL','TRANSFER_OUT')) AS money_out
FROM account_transaction
GROUP BY account_id
ORDER BY account_id;

-- 5. Customers whose loans are above the average loan principal (subquery).
SELECT c.first_name, c.last_name, l.loan_type, l.principal
FROM loan l
JOIN customer c ON c.customer_id = l.customer_id
WHERE l.principal > (SELECT AVG(principal) FROM loan);

-- 6. Branch-wise account count and total balance.
SELECT b.branch_name, COUNT(a.account_id) AS total_accounts,
       COALESCE(SUM(a.balance), 0) AS total_balance
FROM branch b
LEFT JOIN account a ON a.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY b.branch_name;

-- 7. Audit history for account changes.
SELECT audit_id, table_name, operation, record_key, changed_at, changed_by
FROM audit_log
ORDER BY changed_at DESC;

-- 8. View definition example: account/customer summary.
CREATE OR REPLACE VIEW vw_customer_account_summary AS
SELECT c.customer_id, c.first_name, c.last_name, c.email,
       a.account_id, a.account_number, a.account_type, a.balance, a.account_status
FROM customer c
JOIN account_holder ah ON ah.customer_id = c.customer_id
JOIN account a ON a.account_id = ah.account_id;

SELECT * FROM vw_customer_account_summary ORDER BY customer_id;
