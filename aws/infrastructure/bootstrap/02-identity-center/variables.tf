variable "aws_region" {
  description = "AWS region for the provider."
  type        = string
  default     = "eu-central-1"
}

variable "aws_profile" {
  description = "AWS CLI/SSO profile for the management account."
  type        = string
  default     = "zeus-admin"
}
variable "permission_set_name" {
  description = "Permission set to assign across the accounts."
  type        = string
  default     = "AdministratorAccess"
}

variable "account_ids" {
  description = "Map of name => account ID to grant the permission set on."
  type        = map(string)
}

variable "platform_admin_usernames" {
  description = "Identify Store UserNames added to the platform-admins group"
  type        = list(string)
}
