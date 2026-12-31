-- A deterministic blank check for the new inputs. Locale classes alone
-- miss no-break spaces and format controls even on a UTF-8 installation.
CREATE OR REPLACE FUNCTION access.visible_text(value text) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(value COLLATE "C" ~
        U&'[^\0001-\0020\007F-\00A0\00AD\061C\1680\180E\2000-\200F\2028-\202F\205F-\206F\3000\FEFF]',false)
$$;
COMMENT ON FUNCTION access.visible_text IS 'Check for text beyond spaces, controls and invisible separators without changing user input.';
