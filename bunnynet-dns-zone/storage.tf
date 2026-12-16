resource "bunnynet_storage_zone" "this" {
  for_each = var.storage_zones

  name                 = each.key
  region               = each.value.region
  zone_tier            = each.value.zone_tier
  replication_regions  = length(each.value.replication_regions) > 0 ? each.value.replication_regions : null
  custom_404_file_path = each.value.custom_404_file_path
  rewrite_404_to_200   = each.value.rewrite_404_to_200
  # Default false matches provider >= 0.21.1; existing zones with FTP/SFTP
  # still enabled get a one-time in-place update disabling them.
  ftp_enabled  = each.value.ftp_enabled
  sftp_enabled = each.value.sftp_enabled
}
