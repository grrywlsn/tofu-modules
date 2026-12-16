resource "bunnynet_storage_zone" "this" {
  for_each = var.storage_zones

  name                 = each.key
  region               = each.value.region
  zone_tier            = each.value.zone_tier
  replication_regions  = length(each.value.replication_regions) > 0 ? each.value.replication_regions : null
  custom_404_file_path = each.value.custom_404_file_path
  rewrite_404_to_200   = each.value.rewrite_404_to_200

  lifecycle {
    # Provider >= 0.21.1 added ftp_enabled/sftp_enabled with a default of false,
    # but existing zones have them enabled and the API keeps returning true, so
    # the new default always diffs. Ignore them to keep the stored values.
    ignore_changes = [ftp_enabled, sftp_enabled]
  }
}
