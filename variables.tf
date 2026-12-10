variable "project_id" {
  description = "GCP project hosting the BigQuery billing export."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Must be a valid GCP project ID."
  }
}

variable "billing_dataset_id" {
  description = "BigQuery dataset holding the detailed billing export, e.g. \"billing_export\"."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9_]+$", var.billing_dataset_id))
    error_message = "Must be a valid BigQuery dataset ID (letters, digits and underscores)."
  }
}

variable "carbon_dataset_id" {
  description = "BigQuery dataset in project_id that the Carbon Footprint export writes its carbon_footprint table to, e.g. \"carbon_footprint\". Null grants nothing on it and leaves Costfluent's carbon footprint report empty for this billing account."
  type        = string
  default     = null

  validation {
    condition     = var.carbon_dataset_id == null || can(regex("^[a-zA-Z0-9_]+$", var.carbon_dataset_id))
    error_message = "Must be null or a valid BigQuery dataset ID (letters, digits and underscores)."
  }
}

variable "cud_dataset_id" {
  description = "BigQuery dataset in project_id that the committed use discount metadata export (Preview) writes its cud_subscriptions_export table to, e.g. \"cud_metadata\". It is a dataset of its own, because Google's export setup says not to use an existing one, and enabling the export needs Billing Account Administrator. Null grants nothing on it and leaves Costfluent's committed use discount inventory empty for this billing account."
  type        = string
  default     = null

  validation {
    condition     = var.cud_dataset_id == null || can(regex("^[a-zA-Z0-9_]+$", var.cud_dataset_id))
    error_message = "Must be null or a valid BigQuery dataset ID (letters, digits and underscores)."
  }
}

variable "billing_account_id" {
  description = "Cloud Billing account whose export the dataset holds, e.g. \"012345-ABCDEF-678901\"."
  type        = string

  validation {
    condition     = can(regex("^[0-9A-F]{6}-[0-9A-F]{6}-[0-9A-F]{6}$", var.billing_account_id))
    error_message = "Must be a Cloud Billing account ID: three hyphenated groups of six uppercase hexadecimal characters."
  }
}

variable "costfluent_service_account_email" {
  description = "The service account Costfluent provisioned for your organization, from the costfluent_gcp_service_account resource or the Add GCP dialog."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]@[a-z][a-z0-9-]{4,28}[a-z0-9]\\.iam\\.gserviceaccount\\.com$", var.costfluent_service_account_email))
    error_message = "Must be a GCP service account email ending in .iam.gserviceaccount.com."
  }
}

variable "recommender_project_ids" {
  description = "Projects whose cost recommendations Costfluent reads into its savings queue. Each is granted Compute, project committed use discount and Cloud SQL Recommender viewer for the Costfluent service account. Empty grants nothing beyond the billing dataset."
  type        = set(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.recommender_project_ids : can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", id))])
    error_message = "Each entry must be a valid GCP project ID."
  }
}

variable "recommender_folder_ids" {
  description = "Folders whose projects' cost recommendations Costfluent reads, by numeric folder ID. Each folder is granted the same three Recommender viewer roles, which every project under it inherits, including projects created later. Costfluent reads only the projects that appear in the billing export's recent cost rows. Empty grants nothing on a folder."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for id in var.recommender_folder_ids : can(regex("^[0-9]{1,20}$", id))])
    error_message = "Each entry must be a numeric folder ID, such as 123456789012, not folders/123456789012 or a display name."
  }
}

variable "recommender_organization_id" {
  description = "Organization whose projects' cost recommendations Costfluent reads, by numeric organization ID. The organization is granted the same three Recommender viewer roles, which every project in it inherits. Costfluent reads only the projects that appear in the billing export's recent cost rows. Null grants nothing on the organization."
  type        = string
  default     = null

  validation {
    condition     = var.recommender_organization_id == null || can(regex("^[0-9]{1,20}$", var.recommender_organization_id))
    error_message = "Must be null or a numeric organization ID, such as 123456789012, not organizations/123456789012 or a domain."
  }
}

variable "monitoring_project_ids" {
  description = "Projects whose Cloud Monitoring metrics Costfluent reads for the business metrics you bind, or scoping projects whose metrics scope covers the projects to read. Each is granted Monitoring Viewer for the Costfluent service account, which also reads the project's dashboards, alerting policies, uptime checks and notification channel settings. Empty grants nothing on a project for metrics."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for id in var.monitoring_project_ids : can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", id))])
    error_message = "Each entry must be a valid GCP project ID."
  }
}
