-- A deterministic blank check for the new inputs. Locale classes alone
-- miss no-break spaces and format controls even on a UTF-8 installation.
CREATE OR REPLACE FUNCTION access.visible_text(value text) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    -- Ignore separators, control/format characters, blank fillers
    -- and standalone variation selectors, including supplementary tags.
    -- This predicate never strips or normalizes a visible title.
    SELECT coalesce(value COLLATE "C" ~
        (U&'[^\0001-\0020\007F-\00A0\00AD\034F\0600-\0605\061C\06DD\070F\0890\0891\08E2\115F\1160'
        || U&'\1680\17B4\17B5\180B-\180F\2000-\200F\2028-\202F\205F-\206F\2800\3000\3164\FE00-\FE0F'
        || U&'\FEFF\FFA0\FFF0-\FFFB\+0110BD\+0110CD\+013430-\+01343F\+01BCA0-\+01BCA3'
        || U&'\+01D173-\+01D17A\+0E0000-\+0E0FFF]'),false)
$$;
COMMENT ON FUNCTION access.visible_text IS 'Check for text beyond spaces, controls and invisible separators without changing user input.';
