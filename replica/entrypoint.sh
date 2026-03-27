#!/bin/bash
set -e

PGDATA=/var/lib/postgresql/data

if [ ! -f "$PGDATA/PG_VERSION" ]; then
    echo ">>> No data found. Waiting for primary at $PRIMARY_HOST:$PRIMARY_PORT ..."

    until pg_isready -h "$PRIMARY_HOST" -p "$PRIMARY_PORT" -U "$POSTGRES_USER"; do
        echo "    Primary not ready, retrying in 2s..."
        sleep 2
    done

    echo ">>> Primary is up. Running pg_basebackup..."

    PGPASSWORD="$REPLICATION_PASSWORD" pg_basebackup \
        -h "$PRIMARY_HOST"     \
        -p "$PRIMARY_PORT"     \
        -U "$REPLICATION_USER" \
        -D "$PGDATA"           \
        -Xs                    \
        -R                     \
        -P                     \
        -v

    echo ">>> Base backup complete."

    cat >> "$PGDATA/postgresql.auto.conf" <<CONF
hot_standby = on
hot_standby_feedback = on
max_connections = 200
CONF

    echo ">>> Starting as hot standby..."
else
    echo ">>> Data directory exists. Starting existing standby..."
fi

exec docker-entrypoint.sh postgres