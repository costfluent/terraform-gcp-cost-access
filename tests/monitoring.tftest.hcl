mock_provider "google" {}

variables {
  project_id                       = "billing-project"
  billing_dataset_id               = "billing_export"
  billing_account_id               = "012345-ABCDEF-678901"
  costfluent_service_account_email = "cfp-aaaaaaaaaaaaaaaaaaaaaaaaaa@costfluent-prod-connect.iam.gserviceaccount.com"
}

run "no_monitoring_projects_grants_no_monitoring_role" {
  command = plan

  assert {
    condition     = length(google_project_iam_member.monitoring_viewer) == 0
    error_message = "With no monitoring_project_ids the module must grant Monitoring Viewer nowhere."
  }

  assert {
    condition     = length(output.monitoring_grants) == 0
    error_message = "With no monitoring_project_ids the output must name no project."
  }
}

run "each_listed_project_gets_monitoring_viewer_once" {
  command = plan

  variables {
    monitoring_project_ids = ["shop-prod", "metrics-scope"]
  }

  assert {
    condition = toset([for grant in google_project_iam_member.monitoring_viewer : "${grant.project} ${grant.role}"]) == toset([
      "shop-prod roles/monitoring.viewer",
      "metrics-scope roles/monitoring.viewer",
    ])
    error_message = "Each listed project must get exactly Monitoring Viewer, once."
  }

  assert {
    condition     = length(google_project_iam_member.monitoring_viewer) == 2
    error_message = "The module must grant one role per listed project."
  }

  assert {
    condition = alltrue([
      for grant in google_project_iam_member.monitoring_viewer :
      grant.member == "serviceAccount:${var.costfluent_service_account_email}"
    ])
    error_message = "The role must go to the Costfluent service account and no one else."
  }

  assert {
    condition     = length(google_project_iam_member.recommender_viewer) == 0
    error_message = "Listing a project for metrics must not grant it the Recommender roles."
  }

  assert {
    condition = toset([for project, role in output.monitoring_grants : "${project} ${role}"]) == toset([
      "shop-prod roles/monitoring.viewer",
      "metrics-scope roles/monitoring.viewer",
    ])
    error_message = "The output must name each granted project with its role."
  }
}

run "an_invalid_monitoring_project_id_is_refused" {
  command = plan

  variables {
    monitoring_project_ids = ["projects/shop-prod"]
  }

  expect_failures = [var.monitoring_project_ids]
}
