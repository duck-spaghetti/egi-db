# taxonomy

[Inventory](README.md) · [directory](../../contracts/directory.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-0234dd8af7744751"></a>

### schema `taxonomy`

**internal** · Namespace for its listed objects

[001_foundation](../../../deploy/001_foundation.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial USAGE · egi_sync USAGE

<a id="obj-e96f0430435ae9c0"></a>

### table `taxonomy.assignments`

**internal** · routine:editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `territory_id` | `uuid` | no |  |
| `adoption_id` | `uuid` | no |  |
| `release_id` | `uuid` | no |  |
| `term_id` | `uuid` | no |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-82269f4a07f65f15"></a>

- `assignments_adoption_id_not_null` · `NOT NULL adoption_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-4dacbd24d3b3b003"></a>

- `assignments_adoption_id_release_id_fkey` · `FOREIGN KEY (adoption_id, release_id) REFERENCES taxonomy.territory_adoptions(adoption_id, release_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-f768949a8b6a895a"></a>

- `assignments_adoption_id_territory_id_fkey` · `FOREIGN KEY (adoption_id, territory_id) REFERENCES taxonomy.territory_adoptions(adoption_id, territory_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-205b4ce14be54ee0"></a>

- `assignments_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7b2fdd8190c71cd5"></a>

- `assignments_pkey` · `PRIMARY KEY (revision_id, adoption_id, term_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-5fd3370d5f2ad722"></a>

- `assignments_release_id_not_null` · `NOT NULL release_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-bc73477765a72322"></a>

- `assignments_release_id_term_id_fkey` · `FOREIGN KEY (release_id, term_id) REFERENCES taxonomy.release_terms(release_id, term_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b)

<a id="obj-9fe9d297db779f60"></a>

- `assignments_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-838bf9a720a920f3"></a>

- `assignments_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-168d166b62af9925"></a>

- `assignments_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-0b21ac3bffdd2834"></a>

- `assignments_term_id_not_null` · `NOT NULL term_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-466f41335111f455"></a>

- `assignments_territory_id_not_null` · `NOT NULL territory_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-f4991cd4e5412bba"></a>

- `assignments_value_decision_id_not_null` · `NOT NULL value_decision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-277ce5402490af36"></a>

- `assignments_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-6901c3f125cd2709"></a>

- `assignments_pkey` · `CREATE UNIQUE INDEX assignments_pkey ON taxonomy.assignments USING btree (revision_id, adoption_id, term_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-3345ece6428a52af"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON taxonomy.assignments FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('vocabulary')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-2df13a287bbc1cf9"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.assignments FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-c5540333d9684e81"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON taxonomy.assignments FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-14d5dcc492c71e1c"></a>

### table `taxonomy.axes`

**active** · app read `app/backend/api/moderation/workspace.py:51` · importer read `sync/db.py:110`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `axis_id` | `uuid` | no | gen_random_uuid() |
| `vocabulary_id` | `uuid` | no |  |
| `code` | `text` | no |  |

<a id="obj-0399c90e265cdd74"></a>

- `axes_axis_id_not_null` · `NOT NULL axis_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-05a731b7cf1eb409"></a>

- `axes_axis_id_vocabulary_id_key` · `UNIQUE (axis_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b1f180d1a9eefc86"></a>

- `axes_code_not_null` · `NOT NULL code` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-bb4d98377690a749"></a>

- `axes_pkey` · `PRIMARY KEY (axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-be5b002e94d3e911"></a>

- `axes_vocabulary_id_code_key` · `UNIQUE (vocabulary_id, code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-fda0511d771d19db"></a>

- `axes_vocabulary_id_fkey` · `FOREIGN KEY (vocabulary_id) REFERENCES taxonomy.vocabularies(entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.vocabularies`](taxonomy.md#obj-c7e800df4a898a5c)

<a id="obj-db1e5debb2a6c960"></a>

- `axes_vocabulary_id_not_null` · `NOT NULL vocabulary_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cc1af95a2fe8b054"></a>

- `axes_axis_id_vocabulary_id_key` · `CREATE UNIQUE INDEX axes_axis_id_vocabulary_id_key ON taxonomy.axes USING btree (axis_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-fa3e1b4db8b25761"></a>

- `axes_pkey` · `CREATE UNIQUE INDEX axes_pkey ON taxonomy.axes USING btree (axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-2cd55d1d8252d8cc"></a>

- `axes_vocabulary_id_code_key` · `CREATE UNIQUE INDEX axes_vocabulary_id_code_key ON taxonomy.axes USING btree (vocabulary_id, code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-3cf432e894022386"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.axes FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-9409191db406371b"></a>

### table `taxonomy.broader_links`

**internal** · routine:api.directory_snapshot(uuid,text,jsonb,timestamp with time zone,boolean) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `release_id` | `uuid` | no |  |
| `axis_id` | `uuid` | no |  |
| `child_term_id` | `uuid` | no |  |
| `parent_term_id` | `uuid` | no |  |

<a id="obj-74154c8a315259dd"></a>

- `broader_links_axis_id_not_null` · `NOT NULL axis_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-863f4ecbbff56905"></a>

- `broader_links_check` · `CHECK ((child_term_id <> parent_term_id))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-d8c2f24b71d05d2b"></a>

- `broader_links_child_term_id_not_null` · `NOT NULL child_term_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-8793a6dfce16a1e5"></a>

- `broader_links_parent_term_id_not_null` · `NOT NULL parent_term_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-0465737b0647b6ee"></a>

- `broader_links_pkey` · `PRIMARY KEY (release_id, child_term_id, parent_term_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cee7c6997961e6ec"></a>

- `broader_links_release_id_child_term_id_axis_id_fkey` · `FOREIGN KEY (release_id, child_term_id, axis_id) REFERENCES taxonomy.release_terms(release_id, term_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b)

<a id="obj-2f05a828db966580"></a>

- `broader_links_release_id_not_null` · `NOT NULL release_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-319ee79fadbe6427"></a>

- `broader_links_release_id_parent_term_id_axis_id_fkey` · `FOREIGN KEY (release_id, parent_term_id, axis_id) REFERENCES taxonomy.release_terms(release_id, term_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b)

<a id="obj-164bfcbd777b6965"></a>

- `broader_links_pkey` · `CREATE UNIQUE INDEX broader_links_pkey ON taxonomy.broader_links USING btree (release_id, child_term_id, parent_term_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-eb1f2c780456de39"></a>

- `acyclic` · `CREATE TRIGGER acyclic BEFORE INSERT ON taxonomy.broader_links FOR EACH ROW EXECUTE FUNCTION governance.check_taxonomy_edge()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_taxonomy_edge()`](governance.md#obj-6c6124a7220ce86c)

<a id="obj-e0a9ce7924b970a7"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.broader_links FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-a95150f2d2f0a84d"></a>

- `open_release` · `CREATE TRIGGER open_release BEFORE INSERT ON taxonomy.broader_links FOR EACH ROW EXECUTE FUNCTION governance.check_open_taxonomy_release()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_taxonomy_release()`](governance.md#obj-44c75143e7119f74)

<a id="obj-70b6e586f47a145a"></a>

### table `taxonomy.release_axes`

**active** · app read `app/backend/api/moderation/workspace.py:50`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `release_id` | `uuid` | no |  |
| `vocabulary_id` | `uuid` | no |  |
| `axis_id` | `uuid` | no |  |
| `label` | `text` | no |  |
| `sort_order` | `integer` | no | 0 |

<a id="obj-1b903d8c9f0c3977"></a>

- `release_axes_axis_id_not_null` · `NOT NULL axis_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-afd0a7fa2bc30197"></a>

- `release_axes_axis_id_vocabulary_id_fkey` · `FOREIGN KEY (axis_id, vocabulary_id) REFERENCES taxonomy.axes(axis_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c)

<a id="obj-16be6645dbb40d53"></a>

- `release_axes_label_not_null` · `NOT NULL label` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e46fbf5809960afd"></a>

- `release_axes_pkey` · `PRIMARY KEY (release_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-9c42be9d6dd0204c"></a>

- `release_axes_release_id_not_null` · `NOT NULL release_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-9697d16eed32d5af"></a>

- `release_axes_release_id_vocabulary_id_fkey` · `FOREIGN KEY (release_id, vocabulary_id) REFERENCES taxonomy.releases(release_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9)

<a id="obj-45e0ba7e2327b76d"></a>

- `release_axes_sort_order_not_null` · `NOT NULL sort_order` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-505bb1e22ab6a14a"></a>

- `release_axes_vocabulary_id_not_null` · `NOT NULL vocabulary_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e38c60e75457a4e8"></a>

- `release_axes_pkey` · `CREATE UNIQUE INDEX release_axes_pkey ON taxonomy.release_axes USING btree (release_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-93e26c18eca86791"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.release_axes FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-3a32a4dc01a53955"></a>

- `open_release` · `CREATE TRIGGER open_release BEFORE INSERT ON taxonomy.release_axes FOR EACH ROW EXECUTE FUNCTION governance.check_open_taxonomy_release()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_taxonomy_release()`](governance.md#obj-44c75143e7119f74)

<a id="obj-8ecdc5c3d2e2660b"></a>

### table `taxonomy.release_terms`

**active** · app read `app/backend/api/moderation/workspace.py:52` · importer read `sync/db.py:109`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `release_id` | `uuid` | no |  |
| `vocabulary_id` | `uuid` | no |  |
| `axis_id` | `uuid` | no |  |
| `term_id` | `uuid` | no |  |
| `term_revision_id` | `uuid` | no |  |

<a id="obj-c46140cfc788b073"></a>

- `release_terms_axis_id_not_null` · `NOT NULL axis_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cfb6f9a16808ee70"></a>

- `release_terms_pkey` · `PRIMARY KEY (release_id, term_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-433d0d9c69b51c0b"></a>

- `release_terms_release_id_axis_id_fkey` · `FOREIGN KEY (release_id, axis_id) REFERENCES taxonomy.release_axes(release_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.release_axes`](taxonomy.md#obj-70b6e586f47a145a)

<a id="obj-b500ab3354365c29"></a>

- `release_terms_release_id_not_null` · `NOT NULL release_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-89f3eb40a9568d3c"></a>

- `release_terms_release_id_term_id_axis_id_key` · `UNIQUE (release_id, term_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-bcef5df4e2b8c97c"></a>

- `release_terms_term_id_not_null` · `NOT NULL term_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b1197dde3afb87b5"></a>

- `release_terms_term_id_vocabulary_id_axis_id_fkey` · `FOREIGN KEY (term_id, vocabulary_id, axis_id) REFERENCES taxonomy.terms(entity_id, vocabulary_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193)

<a id="obj-e5b5dba8aaaa73a9"></a>

- `release_terms_term_revision_id_not_null` · `NOT NULL term_revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-5909c3d1f9cfcf6e"></a>

- `release_terms_term_revision_id_term_id_fkey` · `FOREIGN KEY (term_revision_id, term_id) REFERENCES taxonomy.term_revisions(revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b)

<a id="obj-22175db33886f348"></a>

- `release_terms_vocabulary_id_not_null` · `NOT NULL vocabulary_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-3271fe9456ab8d16"></a>

- `release_terms_pkey` · `CREATE UNIQUE INDEX release_terms_pkey ON taxonomy.release_terms USING btree (release_id, term_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-8e5631ec99aa1546"></a>

- `release_terms_release_id_term_id_axis_id_key` · `CREATE UNIQUE INDEX release_terms_release_id_term_id_axis_id_key ON taxonomy.release_terms USING btree (release_id, term_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-a369710febd666e8"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON taxonomy.release_terms FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('vocabulary')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-06626be922f9fbc9"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.release_terms FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-bc6a18a01104b78c"></a>

- `open_release` · `CREATE TRIGGER open_release BEFORE INSERT ON taxonomy.release_terms FOR EACH ROW EXECUTE FUNCTION governance.check_open_taxonomy_release()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_taxonomy_release()`](governance.md#obj-44c75143e7119f74)

<a id="obj-969ef7e597b87da9"></a>

### table `taxonomy.releases`

**active** · app read `app/backend/api/moderation/workspace.py:49` · importer read `sync/taxonomy.py:19`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `release_id` | `uuid` | no | gen_random_uuid() |
| `vocabulary_id` | `uuid` | no |  |
| `vocabulary_revision_id` | `uuid` | no |  |
| `sealed_at` | `timestamp with time zone` | yes |  |
| `version` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `published_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-d593c20737ff8dfa"></a>

- `releases_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-a83a8ef0820e2510"></a>

- `releases_actor_id_not_null` · `NOT NULL actor_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b8378405d1e710fa"></a>

- `releases_pkey` · `PRIMARY KEY (release_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-bd8f50e0ac5ee543"></a>

- `releases_published_at_not_null` · `NOT NULL published_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b859921bee09dabd"></a>

- `releases_reason_not_null` · `NOT NULL reason` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-bbd109d9afdbc578"></a>

- `releases_release_id_not_null` · `NOT NULL release_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-5b3a6dde52dacadf"></a>

- `releases_release_id_vocabulary_id_key` · `UNIQUE (release_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-0d071bebd74186b9"></a>

- `releases_version_not_null` · `NOT NULL version` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7f70cf2554919e39"></a>

- `releases_vocabulary_id_fkey` · `FOREIGN KEY (vocabulary_id) REFERENCES taxonomy.vocabularies(entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.vocabularies`](taxonomy.md#obj-c7e800df4a898a5c)

<a id="obj-833036f7ab45dcc1"></a>

- `releases_vocabulary_id_not_null` · `NOT NULL vocabulary_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-df825ed500ebf2fb"></a>

- `releases_vocabulary_id_version_key` · `UNIQUE (vocabulary_id, version)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-8479c01b0fcf72da"></a>

- `releases_vocabulary_revision_id_not_null` · `NOT NULL vocabulary_revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-067eab0c16b8162d"></a>

- `releases_vocabulary_revision_id_vocabulary_id_fkey` · `FOREIGN KEY (vocabulary_revision_id, vocabulary_id) REFERENCES taxonomy.vocabulary_revisions(revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.vocabulary_revisions`](taxonomy.md#obj-583b7c38cda7dd37)

<a id="obj-021f0a9980cbf643"></a>

- `releases_pkey` · `CREATE UNIQUE INDEX releases_pkey ON taxonomy.releases USING btree (release_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-4a296b25a79014ac"></a>

- `releases_release_id_vocabulary_id_key` · `CREATE UNIQUE INDEX releases_release_id_vocabulary_id_key ON taxonomy.releases USING btree (release_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-841d33f1a2d406ca"></a>

- `releases_vocabulary_id_version_key` · `CREATE UNIQUE INDEX releases_vocabulary_id_version_key ON taxonomy.releases USING btree (vocabulary_id, version)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-8597a6a5fcc651de"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.releases FOR EACH ROW EXECUTE FUNCTION governance.protect_taxonomy_release()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.protect_taxonomy_release()`](governance.md#obj-261f216fb188ecf6)

<a id="obj-68ed48a4706e031b"></a>

### table `taxonomy.term_revisions`

**active** · app read `app/backend/api/moderation/workspace.py:53`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'taxonomy_term'::text |
| `active` | `boolean` | no |  |
| `presentation_metadata` | `jsonb` | no | '{}'::jsonb |

<a id="obj-cc190b4f45adce6a"></a>

- `term_revisions_active_not_null` · `NOT NULL active` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-fb2bb40f3dacce43"></a>

- `term_revisions_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES taxonomy.terms(entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193)

<a id="obj-e4946a1e025a7a56"></a>

- `term_revisions_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-2338f603a4964a9b"></a>

- `term_revisions_entity_kind_check` · `CHECK ((entity_kind = 'taxonomy_term'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-da15bb1b883d4643"></a>

- `term_revisions_entity_kind_not_null` · `NOT NULL entity_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-72022f8b7a40f491"></a>

- `term_revisions_pkey` · `PRIMARY KEY (revision_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-2d684a2f1ba259ce"></a>

- `term_revisions_presentation_metadata_not_null` · `NOT NULL presentation_metadata` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-a07dae3807d2d354"></a>

- `term_revisions_revision_id_entity_id_entity_kind_fkey` · `FOREIGN KEY (revision_id, entity_id, entity_kind) REFERENCES governance.entity_revisions(revision_id, entity_id, entity_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-a068fad7028673ea"></a>

- `term_revisions_revision_id_entity_id_key` · `UNIQUE (revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-f86823ad25cf0031"></a>

- `term_revisions_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b19ef63b2fb9ffeb"></a>

- `term_revisions_pkey` · `CREATE UNIQUE INDEX term_revisions_pkey ON taxonomy.term_revisions USING btree (revision_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-76d9e7bf200c539a"></a>

- `term_revisions_revision_id_entity_id_key` · `CREATE UNIQUE INDEX term_revisions_revision_id_entity_id_key ON taxonomy.term_revisions USING btree (revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-d416f083776ceaa6"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.term_revisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-795b6f61a01c9d04"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON taxonomy.term_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-8e10e4c2af50a193"></a>

### table `taxonomy.terms`

**active** · importer read `sync/db.py:110`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'taxonomy_term'::text |
| `vocabulary_id` | `uuid` | no |  |
| `axis_id` | `uuid` | no |  |
| `code` | `text` | no |  |
| `external_uri` | `text` | yes |  |

<a id="obj-e3fb6f9fd957ae17"></a>

- `terms_axis_id_not_null` · `NOT NULL axis_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-04b108088b7a8adf"></a>

- `terms_axis_id_vocabulary_id_fkey` · `FOREIGN KEY (axis_id, vocabulary_id) REFERENCES taxonomy.axes(axis_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c)

<a id="obj-4dda3aae95a67979"></a>

- `terms_code_not_null` · `NOT NULL code` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cf4f8f8e5478a070"></a>

- `terms_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-8477af8fa5613082"></a>

- `terms_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-391dfe8826882881"></a>

- `terms_entity_id_vocabulary_id_axis_id_key` · `UNIQUE (entity_id, vocabulary_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cd89bc8c2a9da81c"></a>

- `terms_entity_kind_check` · `CHECK ((entity_kind = 'taxonomy_term'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-dd67297a1c605973"></a>

- `terms_entity_kind_not_null` · `NOT NULL entity_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-07cd354d1c5c9dba"></a>

- `terms_pkey` · `PRIMARY KEY (entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-c678e9ccd5ebb8e6"></a>

- `terms_vocabulary_id_axis_id_code_key` · `UNIQUE (vocabulary_id, axis_id, code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-3b2accd2f9229036"></a>

- `terms_vocabulary_id_not_null` · `NOT NULL vocabulary_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-09c18098b67a8160"></a>

- `terms_entity_id_vocabulary_id_axis_id_key` · `CREATE UNIQUE INDEX terms_entity_id_vocabulary_id_axis_id_key ON taxonomy.terms USING btree (entity_id, vocabulary_id, axis_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-052ed08335a14b1a"></a>

- `terms_pkey` · `CREATE UNIQUE INDEX terms_pkey ON taxonomy.terms USING btree (entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-f75b4cca40329d20"></a>

- `terms_vocabulary_id_axis_id_code_key` · `CREATE UNIQUE INDEX terms_vocabulary_id_axis_id_code_key ON taxonomy.terms USING btree (vocabulary_id, axis_id, code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-c918f9223dadf778"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.terms FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-0c24c53016af1ff0"></a>

### table `taxonomy.territory_adoptions`

**active** · app read `app/backend/api/moderation/workspace.py:48` · importer read `sync/db.py:108`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `adoption_id` | `uuid` | no | gen_random_uuid() |
| `territory_id` | `uuid` | no |  |
| `vocabulary_id` | `uuid` | no |  |
| `release_id` | `uuid` | no |  |
| `effective_from` | `date` | no |  |
| `effective_until` | `date` | yes |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `approved_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-3e2632a92acf1a0a"></a>

- `territory_adoptions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-819df7ebbafa34e6"></a>

- `territory_adoptions_actor_id_not_null` · `NOT NULL actor_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-17d23dd0e2856c08"></a>

- `territory_adoptions_adoption_id_not_null` · `NOT NULL adoption_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-aef7938b776ec946"></a>

- `territory_adoptions_adoption_id_release_id_key` · `UNIQUE (adoption_id, release_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-81187b6a0e749ed6"></a>

- `territory_adoptions_adoption_id_territory_id_key` · `UNIQUE (adoption_id, territory_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-f2ccae3aad3c2f2a"></a>

- `territory_adoptions_approved_at_not_null` · `NOT NULL approved_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-da06d0c2e7ff6c68"></a>

- `territory_adoptions_check` · `CHECK (((effective_until IS NULL) OR (effective_until >= effective_from)))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-4d6b6dd21a5962c2"></a>

- `territory_adoptions_effective_from_not_null` · `NOT NULL effective_from` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-48eec45e4e4ec8cc"></a>

- `territory_adoptions_pkey` · `PRIMARY KEY (adoption_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-c7a84ab35cf2769c"></a>

- `territory_adoptions_reason_not_null` · `NOT NULL reason` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-be3beff1e1667cdf"></a>

- `territory_adoptions_release_id_not_null` · `NOT NULL release_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-1a110cd59b684863"></a>

- `territory_adoptions_release_id_vocabulary_id_fkey` · `FOREIGN KEY (release_id, vocabulary_id) REFERENCES taxonomy.releases(release_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9)

<a id="obj-953fe1fe2c677f74"></a>

- `territory_adoptions_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-68736212b3497ba6"></a>

- `territory_adoptions_territory_id_not_null` · `NOT NULL territory_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-ddfd73694300e773"></a>

- `territory_adoptions_vocabulary_id_not_null` · `NOT NULL vocabulary_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-180dc6e797503bf5"></a>

- `territory_adoptions_adoption_id_release_id_key` · `CREATE UNIQUE INDEX territory_adoptions_adoption_id_release_id_key ON taxonomy.territory_adoptions USING btree (adoption_id, release_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-127fe60fe9eda618"></a>

- `territory_adoptions_adoption_id_territory_id_key` · `CREATE UNIQUE INDEX territory_adoptions_adoption_id_territory_id_key ON taxonomy.territory_adoptions USING btree (adoption_id, territory_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-c98165950a10135a"></a>

- `territory_adoptions_pkey` · `CREATE UNIQUE INDEX territory_adoptions_pkey ON taxonomy.territory_adoptions USING btree (adoption_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-8a39dc09c28d7d83"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON taxonomy.territory_adoptions FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('vocabulary')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-c9a33596499aff4a"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.territory_adoptions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-80b0d29b400ad180"></a>

- `no_overlap` · `CREATE TRIGGER no_overlap BEFORE INSERT ON taxonomy.territory_adoptions FOR EACH ROW EXECUTE FUNCTION governance.check_taxonomy_adoption()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_taxonomy_adoption()`](governance.md#obj-8c147143cb48ed4a)

<a id="obj-c7e800df4a898a5c"></a>

### table `taxonomy.vocabularies`

**active** · importer read `sync/db.py:108`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'taxonomy_vocabulary'::text |
| `code` | `text` | no |  |
| `origin_vocabulary_id` | `uuid` | yes |  |
| `origin_release_id` | `uuid` | yes |  |

<a id="obj-d9029e2e61e411c9"></a>

- `vocabularies_check` · `CHECK (((origin_vocabulary_id IS NULL) = (origin_release_id IS NULL)))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-69c72fed3a6bff0a"></a>

- `vocabularies_code_key` · `UNIQUE (code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-70ace9abb748fe85"></a>

- `vocabularies_code_not_null` · `NOT NULL code` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-665989784cfd17cf"></a>

- `vocabularies_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-fd6067b081eedc4a"></a>

- `vocabularies_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-1210592a86455491"></a>

- `vocabularies_entity_kind_check` · `CHECK ((entity_kind = 'taxonomy_vocabulary'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-320fd105ff4aa5a0"></a>

- `vocabularies_entity_kind_not_null` · `NOT NULL entity_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-a1a0d24dc7d0d0d9"></a>

- `vocabularies_origin_release_id_origin_vocabulary_id_fkey` · `FOREIGN KEY (origin_release_id, origin_vocabulary_id) REFERENCES taxonomy.releases(release_id, vocabulary_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 0..1 parent · [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9)

<a id="obj-b3da6bdd928c16bd"></a>

- `vocabularies_origin_vocabulary_id_fkey` · `FOREIGN KEY (origin_vocabulary_id) REFERENCES taxonomy.vocabularies(entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 0..1 parent · [`table:taxonomy.vocabularies`](taxonomy.md#obj-c7e800df4a898a5c)

<a id="obj-986d2f22e5b2d20a"></a>

- `vocabularies_pkey` · `PRIMARY KEY (entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-bc4b5990b09a4f59"></a>

- `vocabularies_code_key` · `CREATE UNIQUE INDEX vocabularies_code_key ON taxonomy.vocabularies USING btree (code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-4b78e38390301248"></a>

- `vocabularies_pkey` · `CREATE UNIQUE INDEX vocabularies_pkey ON taxonomy.vocabularies USING btree (entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-ba3bdfc344df72b1"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.vocabularies FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-583b7c38cda7dd37"></a>

### table `taxonomy.vocabulary_revisions`

**internal** · routine:governance.freeze_taxonomy_release(uuid,text,jsonb,jsonb,jsonb,text) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'taxonomy_vocabulary'::text |

<a id="obj-968e5a6b4d0f6e41"></a>

- `vocabulary_revisions_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES taxonomy.vocabularies(entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:taxonomy.vocabularies`](taxonomy.md#obj-c7e800df4a898a5c)

<a id="obj-f4682caaa213e2eb"></a>

- `vocabulary_revisions_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-3d3346e8407f683b"></a>

- `vocabulary_revisions_entity_kind_check` · `CHECK ((entity_kind = 'taxonomy_vocabulary'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-99bc27a70fd1b52c"></a>

- `vocabulary_revisions_entity_kind_not_null` · `NOT NULL entity_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7f65db1f9fb39f99"></a>

- `vocabulary_revisions_pkey` · `PRIMARY KEY (revision_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-861407402ba6d469"></a>

- `vocabulary_revisions_revision_id_entity_id_entity_kind_fkey` · `FOREIGN KEY (revision_id, entity_id, entity_kind) REFERENCES governance.entity_revisions(revision_id, entity_id, entity_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-13715ca50d9329f5"></a>

- `vocabulary_revisions_revision_id_entity_id_key` · `UNIQUE (revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cbb9e70f0be6c492"></a>

- `vocabulary_revisions_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-710c9441aeaa7bd2"></a>

- `vocabulary_revisions_pkey` · `CREATE UNIQUE INDEX vocabulary_revisions_pkey ON taxonomy.vocabulary_revisions USING btree (revision_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cd6e5bf1cf4a34b0"></a>

- `vocabulary_revisions_revision_id_entity_id_key` · `CREATE UNIQUE INDEX vocabulary_revisions_revision_id_entity_id_key ON taxonomy.vocabulary_revisions USING btree (revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-2fee76c94bcfd851"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.vocabulary_revisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-1ba2e319b0874db1"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON taxonomy.vocabulary_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)
