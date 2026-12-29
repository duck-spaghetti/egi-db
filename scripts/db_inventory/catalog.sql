-- Machine identifiers are used only to join catalogues within the owned cluster.
SET search_path = pg_catalog, pg_temp;
SET timezone = 'UTC';
SET datestyle = 'ISO, YMD';
CREATE TEMP VIEW domains AS
 SELECT oid, nspname FROM pg_catalog.pg_namespace
 WHERE nspname !~ '^pg_' AND nspname NOT IN ('information_schema','public','sqitch');

CREATE FUNCTION pg_temp.principal(role_id oid) RETURNS text LANGUAGE sql STABLE
SET search_path = pg_catalog, pg_temp AS $$
 SELECT CASE WHEN role_id=0 THEN 'PUBLIC' WHEN pg_get_userbyid(role_id)=current_user
             THEN 'OWNER' ELSE pg_get_userbyid(role_id)::text END
$$;

CREATE FUNCTION pg_temp.rights(acl aclitem[]) RETURNS jsonb LANGUAGE sql STABLE
SET search_path = pg_catalog, pg_temp AS $$
 SELECT coalesce(jsonb_agg(jsonb_build_array(pg_temp.principal(grantee),privilege_type,is_grantable)
             ORDER BY pg_temp.principal(grantee) COLLATE "C", privilege_type), '[]'::jsonb)
 FROM aclexplode(acl) WHERE pg_get_userbyid(grantee) <> current_user
$$;

CREATE TEMP VIEW relations AS
 SELECT c.*, d.nspname AS domain, c.oid::regclass::text AS qualified,
        CASE c.relkind WHEN 'v' THEN 'view' WHEN 'm' THEN 'materialized-view'
          WHEN 'S' THEN 'sequence' WHEN 'i' THEN 'index' WHEN 'I' THEN 'index'
          ELSE 'table' END AS kind
 FROM pg_catalog.pg_class c JOIN domains d ON d.oid=c.relnamespace
 WHERE c.relkind IN ('r','p','v','m','S','i','I');

CREATE TEMP VIEW objects AS
 SELECT 'schema:'||n.oid AS address, 'schema:'||n.nspname AS id, n.nspname AS domain,
        jsonb_build_object('owner',pg_temp.principal(n.nspowner),
          'acl',pg_temp.rights(coalesce(n.nspacl,acldefault('n',n.nspowner)))) AS props
 FROM pg_catalog.pg_namespace n JOIN domains d USING (oid)
 UNION ALL
 SELECT 'relation:'||r.oid, r.kind||':'||r.qualified, r.domain,
        jsonb_build_object('owner',pg_temp.principal(r.relowner),
          'acl',pg_temp.rights(coalesce(r.relacl,acldefault(
            CASE WHEN r.relkind='S' THEN 's' ELSE 'r' END::"char",r.relowner))),
          'columns',(SELECT jsonb_agg(jsonb_build_object(
            'name',a.attname,'type',format_type(a.atttypid,a.atttypmod),
            'nullable',NOT a.attnotnull,'identity',a.attidentity,'generated',a.attgenerated,
            'expression',pg_get_expr(ad.adbin,ad.adrelid),'acl',pg_temp.rights(a.attacl)) ORDER BY a.attnum)
            FROM pg_catalog.pg_attribute a LEFT JOIN pg_catalog.pg_attrdef ad ON ad.adrelid=a.attrelid AND ad.adnum=a.attnum
            WHERE a.attrelid=r.oid AND a.attnum>0 AND NOT a.attisdropped AND r.kind<>'sequence'),
          'definition',CASE WHEN r.relkind IN ('v','m') THEN pg_get_viewdef(r.oid) END,
          'options',CASE WHEN r.relkind IN ('v','m') THEN
            (SELECT jsonb_agg(opt ORDER BY opt COLLATE "C") FROM unnest(r.reloptions) opt) END,
          'calls',(SELECT jsonb_agg(DISTINCT dep.refobjid::regprocedure::text)
            FROM pg_catalog.pg_rewrite w JOIN pg_catalog.pg_depend dep ON dep.classid='pg_rewrite'::regclass AND dep.objid=w.oid
            WHERE w.ev_class=r.oid AND w.rulename='_RETURN' AND dep.refclassid='pg_proc'::regclass),
          'sequence',(SELECT jsonb_build_object('start',seqstart,'increment',seqincrement,
            'min',seqmin,'max',seqmax,'cache',seqcache,'cycle',seqcycle,'type',seqtypid::regtype::text)
            FROM pg_catalog.pg_sequence WHERE seqrelid=r.oid),
          'owned_by',(SELECT jsonb_build_array(dep.refobjid::regclass::text,a.attname)
            FROM pg_catalog.pg_depend dep JOIN pg_catalog.pg_attribute a ON a.attrelid=dep.refobjid AND a.attnum=dep.refobjsubid
            WHERE r.kind='sequence' AND dep.classid='pg_class'::regclass AND dep.objid=r.oid
            AND dep.refclassid='pg_class'::regclass AND dep.deptype IN ('a','i')),
          'uses',(SELECT jsonb_agg(DISTINCT dep.refobjid::regclass::text ORDER BY dep.refobjid::regclass::text)
            FROM pg_catalog.pg_rewrite w JOIN pg_catalog.pg_depend dep ON dep.classid='pg_rewrite'::regclass AND dep.objid=w.oid
            WHERE w.ev_class=r.oid AND dep.refclassid='pg_class'::regclass AND dep.refobjid<>r.oid))
 FROM relations r WHERE r.kind<>'index'
 UNION ALL
 SELECT 'relation:'||r.oid,'index:'||r.qualified,r.domain,
        jsonb_build_object('parent',i.indrelid::regclass::text,'definition',pg_get_indexdef(r.oid),
          'unique',i.indisunique,'predicate',pg_get_expr(i.indpred,i.indrelid))
 FROM relations r JOIN pg_catalog.pg_index i ON i.indexrelid=r.oid
 UNION ALL
 SELECT 'constraint:'||k.oid,'constraint:'||r.qualified||'.'||k.conname,r.domain,
        jsonb_build_object('parent',r.qualified,'definition',pg_get_constraintdef(k.oid),
          'kind',k.contype,'validated',k.convalidated,
          'columns',(SELECT jsonb_agg(a.attname ORDER BY pos)
            FROM unnest(k.conkey) WITH ORDINALITY AS u(num,pos)
            JOIN pg_catalog.pg_attribute a ON a.attrelid=r.oid AND a.attnum=u.num),
          'references',nullif(k.confrelid,0)::regclass::text,
          'target_columns',(SELECT jsonb_agg(a.attname ORDER BY pos)
            FROM unnest(k.confkey) WITH ORDINALITY AS u(num,pos)
            JOIN pg_catalog.pg_attribute a ON a.attrelid=k.confrelid AND a.attnum=u.num),
          'cardinality',CASE WHEN k.contype='f' THEN
            (CASE WHEN EXISTS (SELECT FROM pg_catalog.pg_index i WHERE i.indrelid=r.oid
              AND i.indisunique AND i.indisvalid AND i.indpred IS NULL AND i.indexprs IS NULL
              AND (i.indkey::smallint[])[0:i.indnkeyatts-1] <@ k.conkey)
              THEN '0..1' ELSE '0..many' END) || ' children to ' ||
            (CASE WHEN EXISTS (SELECT FROM pg_catalog.pg_attribute a WHERE a.attrelid=r.oid
              AND a.attnum=ANY(k.conkey) AND NOT a.attnotnull) THEN '0..1' ELSE '1' END) || ' parent'
          END)
 FROM pg_catalog.pg_constraint k JOIN relations r ON r.oid=k.conrelid
 UNION ALL
 SELECT 'trigger:'||t.oid,'trigger:'||r.qualified||'.'||t.tgname,r.domain,
        jsonb_build_object('parent',r.qualified,'definition',pg_get_triggerdef(t.oid),
          'enabled',t.tgenabled,'routine',t.tgfoid::regprocedure::text)
 FROM pg_catalog.pg_trigger t JOIN relations r ON r.oid=t.tgrelid WHERE NOT t.tgisinternal
 UNION ALL
 SELECT 'routine:'||p.oid,'routine:'||p.oid::regprocedure::text,d.nspname,
        jsonb_build_object('owner',pg_temp.principal(p.proowner),
          'acl',pg_temp.rights(coalesce(p.proacl,acldefault('f',p.proowner))),
          'arguments',pg_get_function_arguments(p.oid),'result',pg_get_function_result(p.oid),
          'language',l.lanname,'definer',p.prosecdef,'settings',p.proconfig,
          'sha256',encode(sha256(convert_to(pg_get_functiondef(p.oid),'UTF8')),'hex'),
          '_body',p.prosrc,
          'handlers',CASE WHEN p.oid='governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text)'::regprocedure
            THEN (SELECT jsonb_agg(DISTINCT save_handler::text ORDER BY save_handler::text)
                  FROM governance.revision_extensions) END,
          'restores',CASE WHEN p.oid='governance.restore_revision(uuid,uuid,uuid,text)'::regprocedure
            THEN (SELECT jsonb_agg(DISTINCT name ORDER BY name)
                  FROM governance.revision_extensions, unnest(restore_tables) name) END)
 FROM pg_catalog.pg_proc p JOIN domains d ON d.oid=p.pronamespace JOIN pg_catalog.pg_language l ON l.oid=p.prolang
 UNION ALL
 SELECT 'type:'||t.oid,'type:'||t.oid::regtype::text,d.nspname,
        jsonb_build_object('kind',t.typtype,'owner',pg_temp.principal(t.typowner),
          'acl',pg_temp.rights(coalesce(t.typacl,acldefault('T',t.typowner))),
          'labels',(SELECT jsonb_agg(enumlabel ORDER BY enumsortorder) FROM pg_catalog.pg_enum WHERE enumtypid=t.oid))
 FROM pg_catalog.pg_type t JOIN domains d ON d.oid=t.typnamespace
 WHERE NOT EXISTS (SELECT FROM pg_catalog.pg_type element WHERE element.typarray=t.oid)
 AND (t.typrelid=0 OR EXISTS (SELECT FROM pg_catalog.pg_class WHERE oid=t.typrelid AND relkind='c'))
 UNION ALL
 SELECT 'role:'||r.oid,'role:'||r.rolname,'_shared',
        jsonb_build_object('login',r.rolcanlogin,'superuser',r.rolsuper,'inherit',r.rolinherit,
          'create_db',r.rolcreatedb,'create_role',r.rolcreaterole,'bypass_rls',r.rolbypassrls,
          'memberships',(SELECT jsonb_agg(jsonb_build_object('role',pg_temp.principal(roleid),
             'inherit',inherit_option,'set',set_option,'admin',admin_option) ORDER BY pg_temp.principal(roleid))
             FROM pg_catalog.pg_auth_members WHERE member=r.oid))
 FROM pg_catalog.pg_roles r WHERE r.rolname ~ '^egi_'
 UNION ALL
 SELECT 'extension:'||e.oid,'extension:'||e.extname,'_shared',jsonb_build_object('schema',n.nspname)
 FROM pg_catalog.pg_extension e JOIN pg_catalog.pg_namespace n ON e.extnamespace=n.oid WHERE extname <> 'plpgsql';

SELECT jsonb_build_object('id',id,'address',address,'schema',domain) || jsonb_strip_nulls(props)
 FROM objects ORDER BY id COLLATE "C";

-- Include database-wide grants and altered defaults without local database/login names.
SELECT jsonb_build_object(
 'database_acl',(SELECT pg_temp.rights(coalesce(datacl,acldefault('d',datdba)))
                 FROM pg_catalog.pg_database WHERE datname=current_database()),
 'public_schema_acl',(SELECT pg_temp.rights(coalesce(nspacl,acldefault('n',nspowner)))
                      FROM pg_catalog.pg_namespace WHERE nspname='public'),
 'default_privileges',coalesce((SELECT jsonb_agg(jsonb_build_object(
      'role',pg_temp.principal(defaclrole),'type',defaclobjtype,
      'schema',coalesce(n.nspname,'*'),'acl',pg_temp.rights(defaclacl))
      ORDER BY pg_temp.principal(defaclrole), n.nspname, defaclobjtype)
    FROM pg_catalog.pg_default_acl LEFT JOIN pg_catalog.pg_namespace n ON n.oid=defaclnamespace),'[]'::jsonb));
