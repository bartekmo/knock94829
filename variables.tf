variable "region" {
  type        = string
  description = "Region name"
  default     = "europe-west3"
}

variable "region_short" {
  type        = string
  description = "Short name of the region to use as suffix"
  default     = "euw3"
}

variable "prefix" {
  type    = string
  default = "bm-k94829"
}

variable "project_id" {
}

variable "service_account" {
}

variable "flex_user_keyname" {}
variable "flex_pwd_keyname" {}
variable "flex_config_id" {}
variable "flex_serials" {
  type = list(string)
}