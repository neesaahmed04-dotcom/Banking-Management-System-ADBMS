# Banking Management System
## Advanced Database Management System (ADBMS) — 6th Semester

**Database:** PostgreSQL  
**Database software:** PostgreSQL + pgAdmin 4  
**Project type:** Database-only project  
**Currency used in sample data:** PKR

## 1. Project overview
The Banking Management System stores and manages bank branches, customers, employees, accounts, joint account holders, transactions, loans, loan payments, and audit history. PostgreSQL is used to enforce data integrity and implement database-side business rules.

## 2. Objectives
- Store customer and branch information in structured tables.
- Manage savings and current accounts.
- Record deposits, withdrawals, and transfers.
- Prevent withdrawals that exceed the available balance.
- Maintain an audit trail for important data changes.
- Generate customer, account, transaction, loan, and branch reports.
- Demonstrate advanced PostgreSQL features.

## 3. Software requirements
- PostgreSQL 14 or later (PostgreSQL 16/17 recommended).
- pgAdmin 4.
- Windows, Linux, or macOS.
- No internet connection is required after installation.

Official downloads:
- PostgreSQL: https://www.postgresql.org/download/
- pgAdmin: https://www.pgadmin.org/download/

## 4. Database setup in pgAdmin 4
1. Install PostgreSQL and pgAdmin 4.
2. Open pgAdmin 4 and connect to your local PostgreSQL server.
3. Right-click **Databases** → **Create** → **Database**.
4. Enter database name: `Banking_Management_System`.
5. Select the new database, open **Tools → Query Tool**.
6. Run the SQL files in this exact order:
   - `sql/01_schema.sql`
   - `sql/02_functions_triggers.sql`
   - `sql/03_sample_data.sql`
   - `sql/04_reports_queries.sql`
7. Optionally review `sql/05_optional_roles.sql`. The statements are commented; change passwords and run only if needed.

Run each file by opening it in Query Tool (File → Open) and clicking Execute (▶). You can also copy/paste the file contents into Query Tool.

## 5. Test the main functions
After loading sample data, run these one at a time in Query Tool:

```sql
-- Check account balances
SELECT account_id, account_number, balance, account_status
FROM account ORDER BY account_id;

-- Deposit PKR 2,000 into account 1
SELECT fn_deposit(1, 2000, 'Project test deposit');

-- Withdraw PKR 500 from account 1
SELECT fn_withdraw(1, 500, 'Project test withdrawal');

-- Transfer PKR 1,000 from account 2 to account 1
SELECT fn_transfer(2, 1, 1000, 'Project test transfer');

-- Check transactions
SELECT * FROM account_transaction ORDER BY transaction_id;

-- Check audit log
SELECT * FROM audit_log ORDER BY audit_id;
```

To demonstrate the insufficient-funds rule, try a withdrawal larger than the account balance. PostgreSQL should return an exception and the transaction should not be recorded.

## 6. Database tables
| Table | Purpose |
|---|---|
| branch | Bank branch details |
| customer | Customer personal/contact details |
| employee | Employees assigned to branches |
| account | Account number, type, status, and current balance |
| account_holder | Many-to-many relationship between customers and accounts; supports joint accounts |
| account_transaction | Deposit, withdrawal, and transfer ledger |
| loan | Loan details for customers |
| loan_payment | Payments against loans |
| audit_log | Before/after JSONB records for selected table changes |

## 7. Advanced database concepts
1. **Primary keys:** uniquely identify records in each table.
2. **Foreign keys:** maintain valid relationships between customers, accounts, branches, and loans.
3. **Constraints:** NOT NULL, UNIQUE, CHECK, and referential constraints validate data.
4. **Normalization:** the design separates customers, accounts, branches, and transactions to reduce duplication; the main relations are designed to meet 3NF assumptions.
5. **Joins:** combine customers, account holders, accounts, and branches.
6. **Subqueries:** compare loan amounts with the average loan amount.
7. **Views:** `vw_customer_account_summary` provides a reusable customer/account report.
8. **Indexes:** speed up common searches and joins.
9. **Stored functions:** `fn_deposit`, `fn_withdraw`, and `fn_transfer` implement database-side operations.
10. **Triggers:** update account balances and write audit records automatically.
11. **Transactions and ACID:** PostgreSQL executes each function call within the caller's transaction. If a transfer fails, both ledger inserts are rolled back when the statement/transaction is rolled back.
12. **Concurrency control:** row-level locks (`FOR UPDATE`) help prevent conflicting balance updates.
13. **JSONB:** audit records store old and new row versions in a flexible format.
14. **Role-based access:** optional role examples are provided in `05_optional_roles.sql`.

## 8. ER diagram relationships
- One branch has many employees.
- One branch has many accounts.
- One branch can issue many loans.
- One customer can own many accounts, and one account can have multiple customers through `account_holder`.
- One customer can have many loans.
- One account has many transactions.
- One loan has many loan payments.

See `ER_Diagram.png` and `ER_Diagram.mmd`.

## 9. Important viva questions
**Q1. What is PostgreSQL?**  
PostgreSQL is an open-source relational database management system that supports SQL, transactions, constraints, indexes, triggers, and stored procedures/functions.

**Q2. What is a primary key?**  
A primary key uniquely identifies each row in a table and cannot contain NULL values.

**Q3. What is a foreign key?**  
A foreign key links one table to another and helps maintain referential integrity.

**Q4. Why is account_holder a separate table?**  
It resolves the many-to-many relationship between customers and accounts and supports joint accounts.

**Q5. What is normalization?**  
Normalization organizes data into related tables to reduce duplication and update anomalies.

**Q6. What is a trigger?**  
A trigger is database logic that runs automatically when a specified event, such as INSERT, UPDATE, or DELETE, occurs.

**Q7. What is a stored function?**  
A stored function is reusable logic saved in the database and called when needed.

**Q8. How does the system prevent an overdraft?**  
The transaction trigger updates the balance only when the resulting balance is non-negative. Otherwise, it raises an exception.

**Q9. What is an index?**  
An index is a database structure that can speed up data retrieval for selected columns.

**Q10. What is an audit log?**  
An audit log records who changed data, when it changed, and the old/new row values for selected tables.

## 10. Limitations and future enhancements
This is an academic database prototype, not a production banking platform. It does not implement regulatory compliance, identity verification, encryption/key management, payment-network integration, fraud monitoring, or a full authentication application. Future work could add card management, interest calculations, loan schedules, stronger permissions, encrypted sensitive data, and a secure application interface.

## 11. Academic submission note
Replace the sample student details with your own details if required by your instructor. Explain and test the SQL before submission. Sample names, email addresses, phone numbers, balances, and transactions are fictional demonstration data.
