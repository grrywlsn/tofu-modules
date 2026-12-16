locals {
  # owner_contact_id wins when both are provided (provider ExactlyOneOf).
  use_owner_contact_id = var.owner_contact_id != null
}

resource "scaleway_domain_registration" "this" {
  domain_names      = [var.domain_name]
  duration_in_years = var.duration_in_years
  auto_renew        = var.auto_renew
  # dnssec is a writable bool on the provider. ds_record stays computed-only
  # (upstream issue scaleway/terraform-provider-scaleway#4623), so the DS
  # records themselves must be published at the DNS provider (e.g. Bunny),
  # but the registrar flag is now managed by the module instead of ignored.
  dnssec = var.dnssec

  project_id = var.project_id

  owner_contact_id = local.use_owner_contact_id ? var.owner_contact_id : null

  dynamic "owner_contact" {
    for_each = local.use_owner_contact_id ? [] : [var.owner_contact]
    content {
      legal_form                  = owner_contact.value.legal_form
      firstname                   = owner_contact.value.firstname
      lastname                    = owner_contact.value.lastname
      email                       = owner_contact.value.email
      phone_number                = owner_contact.value.phone_number
      address_line_1              = owner_contact.value.address_line_1
      address_line_2              = owner_contact.value.address_line_2
      zip                         = owner_contact.value.zip
      city                        = owner_contact.value.city
      state                       = owner_contact.value.state
      country                     = owner_contact.value.country
      company_name                = owner_contact.value.company_name
      email_alt                   = owner_contact.value.email_alt
      fax_number                  = owner_contact.value.fax_number
      vat_identification_code     = owner_contact.value.vat_identification_code
      company_identification_code = owner_contact.value.company_identification_code
      lang                        = owner_contact.value.lang
      whois_opt_in                = owner_contact.value.whois_opt_in
      resale                      = owner_contact.value.resale
    }
  }

  # Registrant changes need a Scaleway domain trade (TradeDomain), which the
  # provider does not support as of 2.95.0 — without this ignore, a contact
  # change would fail the apply or drift forever. Keep owner_contact and
  # owner_contact_id ignored; change them via the Scaleway console/API and
  # then refresh the state.
  lifecycle {
    ignore_changes = [
      owner_contact,
      owner_contact_id,
    ]
  }
}
