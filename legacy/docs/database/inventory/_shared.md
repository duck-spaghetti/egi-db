# _shared

[Inventory](README.md) · [README](../../contracts/README.md) · [access](../../contracts/access.md) · [sync](../../contracts/sync.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-3a99d8e3691c6323"></a>

### role `egi_archive_writer`

**internal** · Grant or membership boundary in the plan

[130_object_archive](../../../deploy/130_object_archive.sql)

Login False · superuser False

<a id="obj-ba163c28bbd89b78"></a>

### role `egi_catalog_reader`

**internal** · Grant or membership boundary in the plan

[080_address_catalogue](../../../deploy/080_address_catalogue.sql)

Login False · superuser False

<a id="obj-b59e07268a4cc1a3"></a>

### role `egi_catalog_writer`

**internal** · Grant or membership boundary in the plan

[080_address_catalogue](../../../deploy/080_address_catalogue.sql)

Login False · superuser False

<a id="obj-14f9355c68ee3eda"></a>

### role `egi_editorial`

**internal** · Grant or membership boundary in the plan

[010_access](../../../deploy/010_access.sql)

Login False · superuser False

Member of (catalogue) · [`role:egi_writer`](_shared.md#obj-f471a245b628be9b)

<a id="obj-522af40bf64c9c1e"></a>

### role `egi_intake`

**internal** · Grant or membership boundary in the plan

[011_editorial](../../../deploy/011_editorial.sql)

Login False · superuser False

<a id="obj-651e07f15fd9baf3"></a>

### role `egi_library_operator`

**internal** · Grant or membership boundary in the plan

[100_preparation_library](../../../deploy/100_preparation_library.sql)

Login False · superuser False

Member of (catalogue) · [`role:egi_writer`](_shared.md#obj-f471a245b628be9b)

<a id="obj-603df6ea3721af70"></a>

### role `egi_preparation_worker`

**internal** · Grant or membership boundary in the plan

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Login False · superuser False

<a id="obj-baccf8b22e55e250"></a>

### role `egi_privacy_moderator`

**internal** · Grant or membership boundary in the plan

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

Login False · superuser False

<a id="obj-22c97262f57859f7"></a>

### role `egi_reader`

**internal** · Grant or membership boundary in the plan

[003_governance](../../../deploy/003_governance.sql)

Login False · superuser False

<a id="obj-493ea71755b859e9"></a>

### role `egi_retention`

**internal** · Grant or membership boundary in the plan

[011_editorial](../../../deploy/011_editorial.sql)

Login False · superuser False

<a id="obj-8162e7838071f71d"></a>

### role `egi_sync`

**internal** · Grant or membership boundary in the plan

[005_sync](../../../deploy/005_sync.sql)

Login False · superuser False

Member of (catalogue) · [`role:egi_writer`](_shared.md#obj-f471a245b628be9b)

<a id="obj-f471a245b628be9b"></a>

### role `egi_writer`

**internal** · Grant or membership boundary in the plan

[003_governance](../../../deploy/003_governance.sql)

Login False · superuser False
