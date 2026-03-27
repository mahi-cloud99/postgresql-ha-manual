#!/bin/bash
set -e
echo ">>> Creating replication user and test data..."
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE USER ${REPLICATION_USER}
        WITH REPLICATION
        ENCRYPTED PASSWORD '${REPLICATION_PASSWORD}';

    CREATE TABLE IF NOT EXISTS employees (
        id         SERIAL PRIMARY KEY,
        name       TEXT NOT NULL,
        dept       TEXT,
        salary     NUMERIC,
        created_at TIMESTAMP DEFAULT NOW()
    );

    INSERT INTO employees (name, dept, salary) VALUES
        ('Alice',   'Engineering', 90000),
        ('Bob',     'HR',          60000),
        ('Charlie', 'Engineering', 95000);
EOSQL
echo ">>> Primary init done."