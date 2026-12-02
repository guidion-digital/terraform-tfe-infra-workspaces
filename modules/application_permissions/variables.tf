variable "name" {
  description = "Will be used for IAM policy and role"
}

variable "application_name" {
  description = "Name of the application we're creating permissions for. TODO: This should probably be the only name neded, and var.name deleted, but needs verifying"
  default     = null
}

variable "workspace_policy" {
  description = "Policy to attach to the IAM user/role created by this module"
}

variable "use_oidc" {
  description = "Use OIDC-based AWS auth (role) instead of static IAM user credentials"
  type        = bool
  default     = false
}

variable "domain_account_role" {
  description = "Assumable role used to assume into account holding the Route53 zone"
  type        = string
  default     = null
}

variable "project" {
  description = "Can be thought of as the Organisational Unit. Used for naming and tagging. It is _not_ the application name"
  type        = string
  default     = null
}

variable "cdn_app" {
  description = "Values used when creating IAM resources for a CDN application"

  type = object({
    bucket_name = string
  })

  default = null
}

variable "api_app" {
  description = "Values used when creating IAM resources for an API application"

  type = object({
    firewall_ipset_arns = list(string),
    dynamodb_arns       = list(string),
    sqs_arns            = list(string),
    sns_arns            = list(string),
    event_arns          = list(string),
    ruleset_arns        = list(string)
  })

  default = null
}

variable "lambda_app" {
  description = "Values used when creating IAM resources for an Lambda application"

  type = object({
    dynamodb_arns = list(string),
    sqs_arns      = list(string),
    sns_arns      = list(string),
    event_arns    = list(string),
  })

  default = null
}

variable "container_app" {
  description = "Values used when creating IAM resources for a container (ECS) application"

  type = object({
    targetgroup_arn                 = string,
    loadbalancers                   = list(string),
    loadbalancer_listener_arn       = string,
    ecs_cluster_arn                 = string,
    ecs_service_arn                 = string,
    ecs_event_capture_rule_arn      = string,
    ecs_event_capture_log_group_arn = string,
    alb_loadbalancer_arn            = optional(string, null),
    alb_targetgroup_arn             = optional(string, null),
    alb_listener_arn                = optional(string, null)
  })

  default = null
}

variable "ec2_app" {
  description = "Values used when creating IAM resources for an EC2 application type"

  type = object({
    targetgroup_arn : string,
    loadbalancers : list(string),
    loadbalancer_listener_arn : string,
  })

  default = null
}

variable "alb_app" {
  description = "Values used when creating IAM resources for an ALB (app-alb-lambda) application type"

  type = object({
    sqs_arns                = list(string),
    event_arns              = list(string),
    loadbalancer_arns       = list(string),
    targetgroup_arns        = list(string),
    access_logs_bucket_arns = list(string),
    firewall_arns           = list(string)
  })

  default = null
}

variable "supporting_services" {
  description = "List of AWS services this application uses"
  default     = []

  validation {
    condition = alltrue(flatten([
      for service in var.supporting_services : contains(["sqs", "dynamodb", "elasticache", "s3"], service)
    ]))
    error_message = "supporting_services must be one of: sqs, dynamodb, elasticache, s3"
  }
}

variable "application_policy" {
  description = "Optional IAM policy document to create and attach to the IAM role that the application can assume"
  default     = null
}

variable "application_policy_arns" {
  description = "Optional list of ARNs of IAM policies to attach to the IAM role that the application can assume"
  type        = list(string)
  default     = []
}

variable "application_role_arn_names" {
  description = "Ready-made roles to allow the workspace IAM role to pass"
  type        = list(string)
  default     = []
}

variable "application_role_arns" {
  description = "Ready-made roles to allow the workspace IAM role to pass"
  type        = list(string)
  default     = []
}

variable "service_types" {
  description = "Needed in order to allow assumerole from these types"
  type        = list(string)
  default     = []

  validation {
    condition     = !contains([for this_type in var.service_types : contains(["lambda", "ec2", "ecs-tasks", "cloudfront", "edgelambda"], this_type)], false)
    error_message = "Valid service types are: lambda, ec2, ecs-tasks, cloudfront, edgelambda"
  }
}

variable "workspace_id" {
  description = "Which workspace to populate"
}

variable "aws_region" {
  description = "AWS region for the workspace"
}

variable "organization" {
  description = "Terraform Cloud organization name used in OIDC trust conditions"
  type        = string
}
