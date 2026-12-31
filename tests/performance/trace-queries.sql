-- Emit inner plans as JSON for scripts/probe.py without per-row clocks.
LOAD 'auto_explain';
SET auto_explain.log_nested_statements=on;
SET auto_explain.log_level='notice';
SET auto_explain.log_analyze=on;
SET auto_explain.log_format='json';
SET auto_explain.log_buffers=on;
SET auto_explain.log_timing=off;
SET auto_explain.log_min_duration=0;
