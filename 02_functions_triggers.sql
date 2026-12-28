-- Advanced database logic: trigger-based balance maintenance, audit logging,
-- and stored functions for deposit, withdrawal, and atomic transfer.

CREATE OR REPLACE FUNCTION fn_apply_transaction_to_balance()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_delta NUMERIC(14,2);
    v_status VARCHAR(15);
BEGIN
    -- Lock the account row to serialize concurrent balance changes.
    SELECT account_status INTO v_status
    FROM account
    WHERE account_id = NEW.account_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Account % does not exist', NEW.account_id;
    END IF;

    IF v_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'Account % is not active', NEW.account_id;
    END IF;

    IF NEW.transaction_type IN ('DEPOSIT', 'TRANSFER_IN') THEN
        v_delta := NEW.amount;
    ELSE
        v_delta := -NEW.amount;
    END IF;

    UPDATE account
       SET balance = balance + v_delta
     WHERE account_id = NEW.account_id
       AND balance + v_delta >= 0;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Insufficient funds in account %', NEW.account_id;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_apply_transaction_to_balance ON account_transaction;
CREATE TRIGGER trg_apply_transaction_to_balance
BEFORE INSERT ON account_transaction
FOR EACH ROW
EXECUTE FUNCTION fn_apply_transaction_to_balance();

CREATE OR REPLACE FUNCTION fn_audit_row()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_old JSONB;
    v_new JSONB;
    v_key TEXT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_new := to_jsonb(NEW);
        v_key := COALESCE(v_new ->> TG_ARGV[0], 'unknown');
    ELSIF TG_OP = 'UPDATE' THEN
        v_old := to_jsonb(OLD);
        v_new := to_jsonb(NEW);
        v_key := COALESCE(v_new ->> TG_ARGV[0], 'unknown');
    ELSE
        v_old := to_jsonb(OLD);
        v_key := COALESCE(v_old ->> TG_ARGV[0], 'unknown');
    END IF;

    INSERT INTO audit_log(table_name, operation, record_key, old_data, new_data)
    VALUES (TG_TABLE_NAME, TG_OP, v_key, v_old, v_new);

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_customer ON customer;
CREATE TRIGGER trg_audit_customer
AFTER INSERT OR UPDATE OR DELETE ON customer
FOR EACH ROW EXECUTE FUNCTION fn_audit_row('customer_id');

DROP TRIGGER IF EXISTS trg_audit_account ON account;
CREATE TRIGGER trg_audit_account
AFTER INSERT OR UPDATE OR DELETE ON account
FOR EACH ROW EXECUTE FUNCTION fn_audit_row('account_id');

DROP TRIGGER IF EXISTS trg_audit_transaction ON account_transaction;
CREATE TRIGGER trg_audit_transaction
AFTER INSERT OR UPDATE OR DELETE ON account_transaction
FOR EACH ROW EXECUTE FUNCTION fn_audit_row('transaction_id');

CREATE OR REPLACE FUNCTION fn_deposit(
    p_account_id BIGINT,
    p_amount NUMERIC,
    p_description TEXT DEFAULT 'Cash deposit'
)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    v_transaction_id BIGINT;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Deposit amount must be greater than zero';
    END IF;

    INSERT INTO account_transaction(account_id, transaction_type, amount, description)
    VALUES (p_account_id, 'DEPOSIT', p_amount, p_description)
    RETURNING transaction_id INTO v_transaction_id;

    RETURN v_transaction_id;
END;
$$;

CREATE OR REPLACE FUNCTION fn_withdraw(
    p_account_id BIGINT,
    p_amount NUMERIC,
    p_description TEXT DEFAULT 'Cash withdrawal'
)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    v_transaction_id BIGINT;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Withdrawal amount must be greater than zero';
    END IF;

    INSERT INTO account_transaction(account_id, transaction_type, amount, description)
    VALUES (p_account_id, 'WITHDRAWAL', p_amount, p_description)
    RETURNING transaction_id INTO v_transaction_id;

    RETURN v_transaction_id;
END;
$$;

CREATE OR REPLACE FUNCTION fn_transfer(
    p_from_account BIGINT,
    p_to_account BIGINT,
    p_amount NUMERIC,
    p_description TEXT DEFAULT 'Inter-account transfer'
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
    v_reference UUID := gen_random_uuid();
    v_first BIGINT;
    v_second BIGINT;
BEGIN
    IF p_from_account = p_to_account THEN
        RAISE EXCEPTION 'Source and destination accounts must be different';
    END IF;
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Transfer amount must be greater than zero';
    END IF;

    -- Lock both accounts in a consistent order to reduce deadlock risk.
    v_first := LEAST(p_from_account, p_to_account);
    v_second := GREATEST(p_from_account, p_to_account);

    PERFORM 1 FROM account WHERE account_id = v_first FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Account % does not exist', v_first; END IF;
    PERFORM 1 FROM account WHERE account_id = v_second FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Account % does not exist', v_second; END IF;

    INSERT INTO account_transaction(account_id, transaction_type, amount, description, reference_code)
    VALUES (p_from_account, 'TRANSFER_OUT', p_amount, p_description, v_reference);

    INSERT INTO account_transaction(account_id, transaction_type, amount, description, reference_code)
    VALUES (p_to_account, 'TRANSFER_IN', p_amount, p_description, v_reference);

    RETURN v_reference;
END;
$$;
