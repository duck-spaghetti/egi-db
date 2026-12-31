# access inventory

[All domains](README.md)


## Routine

- [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md)
- [`routine:access.audit_roles()`](routine-access-audit-roles-51239e5237.md)
- [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- [`routine:access.bootstrap_admin(text,text,text)`](routine-access-bootstrap-admin-16edad18f6.md)
- [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md)
- [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md)
- [`routine:access.create_invitation(uuid,text,uuid)`](routine-access-create-invitation-6d7dbd2558.md)
- [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md)
- [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md)
- [`routine:access.guard_revert()`](routine-access-guard-revert-852b5b2189.md)
- [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md)
- [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md)
- [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)
- [`routine:access.login_group(name,oid)`](routine-access-login-group-400e97d789.md)
- [`routine:access.machine()`](routine-access-machine-b10234dd39.md)
- [`routine:access.member(name)`](routine-access-member-f0f663bfba.md)
- [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md)
- [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md)
- [`routine:access.protection_contact_keys(text,text,text)`](routine-access-protection-contact-keys-f3524a7337.md)
- [`routine:access.protection_phone_key(text)`](routine-access-protection-phone-key-f93e98ffae.md)
- [`routine:access.protection_phone_keys(text)`](routine-access-protection-phone-keys-a8d5a5bb0d.md)
- [`routine:access.protection_phone_labelled(text,text)`](routine-access-protection-phone-labelled-5227312864.md)
- [`routine:access.protection_phone_text(text)`](routine-access-protection-phone-text-e1b69d811d.md)
- [`routine:access.protection_phone_uncertain(text,text,text)`](routine-access-protection-phone-uncertain-46382e6c7e.md)
- [`routine:access.protection_phone_whitespace(text)`](routine-access-protection-phone-whitespace-4bf68aed31.md)
- [`routine:access.register_machine(name,text)`](routine-access-register-machine-9d71708590.md)
- [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- [`routine:access.visible_text(text)`](routine-access-visible-text-c2fcc3ece2.md)

## Schema

- [`schema:access`](schema-access.md)

## Sequence

- [`sequence:access.events_event_id_seq`](sequence-access-events-event-id-seq.md)
- [`sequence:access.visibility_policies_policy_id_seq`](sequence-access-visibility-policies-policy-id-seq.md)

## Table

- [`table:access.accounts`](table-access-accounts.md)
- [`table:access.actors`](table-access-actors.md)
- [`table:access.automation_policies`](table-access-automation-policies.md)
- [`table:access.contact_protection_resolutions`](table-access-contact-protection-resolutions.md)
- [`table:access.contact_protection_scopes`](table-access-contact-protection-scopes.md)
- [`table:access.contact_protections`](table-access-contact-protections.md)
- [`table:access.events`](table-access-events.md)
- [`table:access.grants`](table-access-grants.md)
- [`table:access.identities`](table-access-identities.md)
- [`table:access.invitations`](table-access-invitations.md)
- [`table:access.request_actors`](table-access-request-actors.md)
- [`table:access.restore_gate`](table-access-restore-gate.md)
- [`table:access.scopes`](table-access-scopes.md)
- [`table:access.sessions`](table-access-sessions.md)
- [`table:access.source_admissions`](table-access-source-admissions.md)
- [`table:access.visibility_policies`](table-access-visibility-policies.md)
