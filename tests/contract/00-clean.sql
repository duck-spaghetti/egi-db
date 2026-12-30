-- Contract tests must start without data. Track completed function
-- executions in later connections to this disposable database only.
SELECT access.guard_revert();
SELECT format('ALTER DATABASE %I SET track_functions TO %L',current_database(),'all')
WHERE current_database() IN ('egi_contract','egi_probe') AND inet_server_addr() IS NULL
    AND current_setting('data_directory')=current_setting('unix_socket_directories')||'/data' \gexec
