SELECT 1 / count(*) FROM pg_constraint
WHERE conrelid='data.service_revisions'::regclass
 AND conname='service_revisions_delivery_mode_check' AND convalidated
 AND pg_get_constraintdef(oid) LIKE '%''unknown''%';
