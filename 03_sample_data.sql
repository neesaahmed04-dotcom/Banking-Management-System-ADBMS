-- Sample data for demonstration. Re-running this script may add duplicate
-- records for rows with unique email, phone, or account_number. Use a fresh DB.

INSERT INTO branch(branch_name, city, address, phone) VALUES
('Main Branch', 'Rawalpindi', 'Commercial Market, Satellite Town', '051-5550101'),
('Blue Area Branch', 'Islamabad', 'Blue Area, Jinnah Avenue', '051-5550102');

INSERT INTO customer(first_name, last_name, email, phone, date_of_birth, address) VALUES
('Ayesha', 'Khan', 'ayesha.khan@example.test', '0300-1110001', '2001-04-12', 'Satellite Town, Rawalpindi'),
('Hamza', 'Ali', 'hamza.ali@example.test', '0300-1110002', '1999-08-23', 'G-10, Islamabad'),
('Sara', 'Ahmed', 'sara.ahmed@example.test', '0300-1110003', '2002-01-15', 'Chaklala, Rawalpindi');

INSERT INTO employee(branch_id, first_name, last_name, job_title, email, hire_date) VALUES
(1, 'Usman', 'Raza', 'Branch Manager', 'usman.raza@example.test', '2022-02-01'),
(2, 'Mina', 'Yousaf', 'Customer Officer', 'mina.yousaf@example.test', '2023-06-10');

INSERT INTO account(branch_id, account_number, account_type, balance) VALUES
(1, 'PKR-1000001', 'SAVINGS', 0),
(1, 'PKR-1000002', 'CURRENT', 0),
(2, 'PKR-2000001', 'SAVINGS', 0);

INSERT INTO account_holder(account_id, customer_id, holder_role) VALUES
(1, 1, 'PRIMARY'),
(2, 2, 'PRIMARY'),
(3, 3, 'PRIMARY'),
(1, 2, 'JOINT');

INSERT INTO loan(customer_id, branch_id, loan_type, principal, annual_rate, start_date) VALUES
(1, 1, 'EDUCATION', 250000.00, 8.50, '2025-01-15'),
(2, 1, 'AUTO', 900000.00, 11.00, '2025-03-01');

-- Use stored functions to create sample transactions and update balances.
SELECT fn_deposit(1, 50000.00, 'Initial deposit');
SELECT fn_deposit(2, 80000.00, 'Initial deposit');
SELECT fn_deposit(3, 25000.00, 'Initial deposit');
SELECT fn_withdraw(1, 5000.00, 'ATM withdrawal');
SELECT fn_transfer(2, 1, 10000.00, 'Transfer for demonstration');

INSERT INTO loan_payment(loan_id, amount, payment_date, payment_method) VALUES
(1, 15000.00, CURRENT_DATE, 'BANK_TRANSFER'),
(2, 25000.00, CURRENT_DATE, 'CHEQUE');
