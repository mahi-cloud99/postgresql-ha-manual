FROM postgres:15
COPY postgresql.conf  /etc/postgresql/postgresql.conf
COPY pg_hba.conf      /etc/postgresql/pg_hba.conf
COPY init-primary.sh  /docker-entrypoint-initdb.d/init-primary.sh
RUN chmod +x /docker-entrypoint-initdb.d/init-primary.sh
CMD ["postgres", "-c", "config_file=/etc/postgresql/postgresql.conf", "-c", "hba_file=/etc/postgresql/pg_hba.conf"]