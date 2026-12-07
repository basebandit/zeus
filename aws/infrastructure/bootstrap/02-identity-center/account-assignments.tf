
resource "aws_ssoadmin_account_assignment" "platform_admins" {
  for_each = var.account_ids

  instance_arn       = local.instance_arn
  permission_set_arn = data.aws_ssoadmin_permission_set.admin.arn

  principal_id   = aws_identitystore_group.platform_admins.group_id
  principal_type = "GROUP"

  target_id   = each.value
  target_type = "AWS_ACCOUNT"

  # Removing an entry (especially "admin") would revoke access. Comment it if admin group has more that one member
  lifecycle {
    prevent_destroy = true
  }
}