data "aws_ssoadmin_instances" "this" {}
data "aws_ssoadmin_permission_set" "admin" {
  instance_arn = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  name         = var.permission_set_name
}

data "aws_identitystore_user" "platform_admins" {
  for_each = toset(var.platform_admin_usernames)

  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "UserName"
      attribute_value = each.key
    }
  }
}