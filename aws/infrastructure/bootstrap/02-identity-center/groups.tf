locals {
  instance_arn      = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  identity_store_id = tolist(data.aws_ssoadmin_instances.this.identity_store_ids)[0]
}

resource "aws_identitystore_group" "platform_admins" {
  identity_store_id = local.identity_store_id
  display_name      = "platform-admins"
  description       = "Administrator access to every account in the organization."
}

resource "aws_identitystore_group_membership" "platform_admins" {
  for_each = data.aws_identitystore_user.platform_admins

  identity_store_id = local.identity_store_id
  group_id          = aws_identitystore_group.platform_admins.group_id
  member_id         = each.value.user_id
}