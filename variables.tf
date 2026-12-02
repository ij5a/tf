variable "module_sources" {
  description = "Map of module sources and versions for external Terraform modules"
  type = map(object({
    source  = string
    version = string
  }))
  default = {
    alb = {
      source  = "terraform-aws-modules/alb/aws"
      version = "~> 10.5.1"
    }
    cloudfront = {
      source  = "terraform-aws-modules/cloudfront/aws"
      version = "~> 6.8.0"
    }
    cloudwatch = {
      source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
      version = "~> 6.0.0"
    }
    ecs_cluster = {
      source  = "terraform-aws-modules/ecs/aws//modules/cluster"
      version = "~> 7.7.0"
    }
    ecs_service = {
      source  = "terraform-aws-modules/ecs/aws//modules/service"
      version = "~> 7.7.0"
    }
    elasticache = {
      source  = "terraform-aws-modules/elasticache/aws"
      version = "~> 1.11.2"
    }
    fck_nat = {
      source  = "RaJiska/fck-nat/aws"
      version = "~> 1.6.1"
    }
    iam_policy = {
      source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
      version = "~> 6.11.3"
    }
    iam_role = {
      source  = "terraform-aws-modules/iam/aws//modules/iam-role"
      version = "~> 6.11.3"
    }
    lambda = {
      source  = "terraform-aws-modules/lambda/aws"
      version = "~> 8.13.3"
    }
    notify_slack = {
      source  = "terraform-aws-modules/notify-slack/aws"
      version = "~> 7.5.3"
    }
    rds = {
      source  = "terraform-aws-modules/rds/aws"
      version = "~> 7.2.2"
    }
    rds_aurora = {
      source  = "terraform-aws-modules/rds-aurora/aws"
      version = "~> 10.4.2"
    }
    s3_bucket = {
      source  = "terraform-aws-modules/s3-bucket/aws"
      version = "~> 5.18.0"
    }
    secrets_manager = {
      source  = "terraform-aws-modules/secrets-manager/aws"
      version = "~> 2.2.0"
    }
    security_group = {
      source  = "terraform-aws-modules/security-group/aws"
      version = "~> 6.0.0"
    }
    vpc = {
      source  = "terraform-aws-modules/vpc/aws"
      version = "~> 6.9.0"
    }
  }
}

variable "allowed_ip_addresses" {
  description = "List of allowed IP addresses"
  type        = list(string)
  default     = []
}

variable "waf_allowed_ip_addresses" {
  description = "List of IP addresses allowed in the WAF whitelist only (not added to NLB/EG security groups)"
  type        = list(string)
  default     = []
}

variable "aws_profile" {
  description = "AWS profile"
  type        = string
  default     = "default"
}

variable "cloudwatch_log_group_retention_in_days" {
  description = "Number of days to retain log events. Default is 7 days"
  type        = number
  default     = 7
}

variable "dms_migration_details" {
  description = "Details for DMS migration. Enable DMS using the enable_dms variable."
  type = object({
    source_db_endpoint          = optional(string, "source-db.example.com")
    source_db_name              = optional(string, "source_database")
    source_db_security_group_id = optional(string, "sg-foo")
    target_db_endpoint          = optional(string, "target-db.example.com")
    target_db_name              = optional(string, "target_database")
    target_db_security_group_id = optional(string, "sg-bar")
    target_cluster_key          = optional(string, "central")
    migration_type              = optional(string, "full-load-and-cdc")
    table_mappings = optional(string, <<-EOF
    {
      "rules": [
        {
          "rule-type": "selection",
          "rule-id": "1",
          "rule-name": "1",
          "object-locator": {
            "schema-name": "%",
            "table-name": "%"
          },
          "rule-action": "include",
          "filters": []
        }
      ]
    }
  EOF
    )
    source_engine_name = optional(string, "aurora")
    target_engine_name = optional(string, "aurora-serverless")
    ssl_mode           = optional(string, "none")
    compute_config = optional(object({
      min_capacity_units = number
      max_capacity_units = number
      }), {
      min_capacity_units = 1
      max_capacity_units = 1
    })
    full_load_settings = optional(object({
      commit_rate             = optional(number, 1000)
      max_full_load_sub_tasks = optional(number, 1)
    }), {})
  })
  default = {}
}

variable "dms_source_db_username" {
  description = "Source database username for DMS"
  type        = string
  sensitive   = true
  default     = ""
}

variable "dms_source_db_password" {
  description = "Source database password for DMS"
  type        = string
  sensitive   = true
  default     = ""
}

variable "dms_target_db_username" {
  description = "Target database username for DMS"
  type        = string
  sensitive   = true
  default     = ""
}

variable "dms_target_db_password" {
  description = "Target database password for DMS"
  type        = string
  sensitive   = true
  default     = ""
}

variable "domain_name" {
  description = "Domain name"
  type        = string
  default     = "example.com"
}

variable "enable_acm" {
  description = "Enable ACM for the domain"
  type        = bool
  default     = true
}

variable "enable_alb" {
  description = "Enable Application Load Balancer (ALB)"
  type        = bool
  default     = true
}

variable "enable_breakglass_public_alb" {
  description = "Break-glass for AWS CloudFront VPC-Origins outages: stand up a parallel internet-facing ALB and repoint CloudFront's api behaviors to it as a custom origin (CloudFront + WAF stay in path). Default off everywhere; flip per env only during an incident. Operator runbook: cf-vpc-origin-breakglass.md."
  type        = bool
  default     = false
}

variable "enable_db_dump_host" {
  description = "Temporary EC2 dump host plus S3 bucket for handing a DB dump to a colleague. SSM access only. Turning it off destroys everything, bucket contents included."
  type        = bool
  default     = false
}

# Default cron is UTC; timezone reinterprets it, so restate it in local time.
variable "db_dump_host_config" {
  description = "Settings for the dump host. db_endpoint and db_security_group_ids name the target DB. instance_type must be arm64. subnet_id null = first private subnet. Default stop cron is UTC; timezone reinterprets it, so restate it in local time."
  type = object({
    db_endpoint           = optional(string, "")
    db_security_group_ids = optional(list(string), [])
    instance_type         = optional(string, "c7g.2xlarge")
    root_volume_gb        = optional(number, 100)
    subnet_id             = optional(string)
    dump_expiry_days      = optional(number, 7)
    schedule = optional(object({
      stop     = optional(string, "cron(0 16 ? * * *)")
      timezone = optional(string)
    }), {})
  })
  default = {}
}

variable "enable_dms" {
  description = "Enable DMS for database migration"
  type        = bool
  default     = false
}

variable "enable_codepipeline" {
  description = "Enable CodePipeline for CI/CD"
  type        = bool
  default     = true
}

variable "enable_codepipeline_image_promotion_step" {
  description = "Enable image promotion step in CodePipeline"
  type        = bool
  default     = false
}

variable "enable_cloudfront" {
  description = "Enable CloudFront for the domain"
  type        = bool
  default     = true
}

variable "enable_cloudwatch_alarms" {
  description = "Enable CloudWatch alarm rules for CloudFront, ECS, ALB, and log metrics (alerts only; dashboard is gated separately by enable_cloudwatch_dashboard)"
  type        = bool
  default     = true
}

variable "enable_database_alarms" {
  description = "Enable CloudWatch alarms for tofu-managed production Aurora clusters"
  type        = bool
  default     = false
}

variable "enable_cloudwatch_dashboard" {
  description = "Enable the per-environment CloudWatch overview dashboard (aws_cloudwatch_dashboard.main)"
  type        = bool
  default     = true
}

variable "data_replication_failure_alarm_threshold" {
  description = "Matching central log lines per period that make a datapoint breach. 3 of 5 datapoints must breach to alarm."
  type        = number
  default     = 1
}

variable "alb_target_5xx_alarm_threshold" {
  description = "ALB HTTPCode_Target_5XX_Count per minute before the target 5xx alarm fires (2 of 3 minutes must breach)."
  type        = number
  default     = 10
}

variable "alb_response_time_alarm_threshold" {
  description = "ALB TargetResponseTime in seconds before the p95 response-time alarm fires (2 of 3 five-minute windows must breach)."
  type        = number
  default     = 5
}

variable "enable_cloudwatch_logging" {
  description = "Determines whether CloudWatch logging is configured for this container definition."
  type        = bool
  default     = true
}

variable "enable_ecs" {
  description = "Enable ECS for the services"
  type        = bool
  default     = true
}

variable "container_insights" {
  description = "ECS Container Insights mode (enhanced, enabled, or disabled). null = enabled."
  type        = string
  default     = null

  validation {
    condition     = var.container_insights == null || contains(["enhanced", "enabled", "disabled"], var.container_insights)
    error_message = "container_insights must be enhanced, enabled, or disabled, or null to use enabled."
  }
}

variable "enable_elasticache" {
  description = "Enable ElastiCache for Redis"
  type        = bool
  default     = true
}

variable "enable_account_security" {
  description = "Enable account-level security settings (EBS snapshot public access, SSM document sharing). Only enable for the primary environment per AWS account."
  type        = bool
  default     = false
}

variable "enable_guardduty" {
  description = "Enable Amazon GuardDuty threat detection"
  type        = bool
  default     = false
}

variable "enable_security_event_rules" {
  description = "Enable EventBridge rules that send security events to Slack from all enabled regions"
  type        = bool
  default     = false
}

variable "enable_lambda" {
  description = "Enable Lambda functions"
  type        = bool
  default     = true
}

variable "enable_nlb" {
  description = "Enable Network Load Balancer (NLB) for the EG service and for testing purposes"
  type        = bool
  default     = true
}

variable "nlb_name_suffix" {
  description = "Optional suffix to append to the NLB name (e.g., 'v2')"
  type        = string
  default     = ""
}

variable "enable_phpmyadmin" {
  description = "Enable phpMyAdmin for database management"
  type        = bool
  default     = false
}

variable "enable_private_nacl" {
  description = "Give the private subnets their own network ACL instead of the VPC default."
  type        = bool
  default     = false
}

variable "enable_standalone_phpmyadmin" {
  description = "Stand up phpMyAdmin behind its own public CloudFront + CF-WAF + internal ALB, independent of the apigw front door. Requires enable_ecs and enable_phpmyadmin. Interim tool for the prod Aurora migration; folds back into the apigw path once the full compute stack (enable_alb/enable_cloudfront) lands."
  type        = bool
  default     = false
}

variable "enable_iso8583_playground" {
  description = "Enable iso8583-playground internal test tool"
  type        = bool
  default     = false
}

variable "waf_managed_rules_block_mode" {
  description = "Promote AWS managed WAF rule groups (Common, SQLi, KnownBadInputs) from count mode to block mode. Only enable after observing count-mode metrics show no false positives."
  type        = bool
  default     = false
}

variable "enable_serverless_aurora" {
  description = "Enable Serverless Aurora for the database"
  type        = bool
  default     = true
}

variable "enable_rds_scheduler" {
  description = "Enable or disable the RDS scheduler module"
  type        = bool
  default     = false
}

variable "enable_de_mysql_rds" {
  description = "Create a dedicated standalone MySQL RDS instance for the de (Decision Engine) service in this env's VPC. Requires 'de' to be in var.services. Replaces the cross-account peering to the legacy legacy-mysql in acme-dev."
  type        = bool
  default     = false
}

variable "enable_pr_serverless_aurora" {
  description = "Create a dedicated Aurora Serverless v2 cluster for the pr (processor-router) service, separate from the shared central cluster. Requires 'pr' to be in var.services. pr.json keeps pointing at central until its host/user/password are updated by hand after the cluster exists."
  type        = bool
  default     = false
}

variable "enable_central_v2_serverless_aurora" {
  description = "Use a central-v2 Aurora cluster in place of central. Turning it on destroys the central cluster."
  type        = bool
  default     = false
}

variable "enable_aurora_legacy_vpc_ingress" {
  description = "Open the Aurora security group to the legacy VPC CIDR (legacy_db_redis_server_details.vpc.cidr_block). Cutover-phase flag for envs whose apps still run in the legacy VPC while Aurora lives in the new one; drop after the apps migrate."
  type        = bool
  default     = false
}

variable "enable_aurora_audit_log_archive" {
  description = "Create the account-wide S3 bucket that holds the exported Aurora audit logs (acme-prod-aurora-audit-archive). Account singleton — only turn it on in the env that owns the shared account resources."
  type        = bool
  default     = false
}

# A log group's class is fixed when the group is created, so the swap happens by CLI (delete +
# recreate) first and this is set per env afterwards, which keeps the plan a no-op.
variable "aurora_cloudwatch_log_group_class" {
  description = "Log class for the Aurora CloudWatch log groups (audit, error, slowquery). null keeps whatever class the live group already has."
  type        = string
  default     = null

  validation {
    condition     = var.aurora_cloudwatch_log_group_class == null || contains(["STANDARD", "INFREQUENT_ACCESS"], var.aurora_cloudwatch_log_group_class)
    error_message = "aurora_cloudwatch_log_group_class must be STANDARD or INFREQUENT_ACCESS (or null to keep the current class)."
  }
}

variable "enable_aurora_statement_log_masking" {
  description = "Master switch for CloudWatch data protection masking on the Aurora statement log groups (audit, slowquery). Data protection bills $0.12/GB scanned at ingestion. Turning it off deletes the policies and stops masking new events only; events already written stay masked. Masking is display-time — the raw value stays stored and logs:Unmask reveals it."
  type        = bool
  default     = true
}

variable "enable_legacy_aurora_audit_masking" {
  description = "Mask card numbers in the audit and slowquery log groups of the legacy '<project>-<environment>-central' Aurora cluster. That cluster is not managed here, so its log group names are written out by hand. Only set this where the tofu-managed cluster carries a random name suffix; without the suffix the literal name matches the module-managed group, so both resources would manage the same policy. Turn off once the env is cut over to the tofu-managed cluster. Also requires the enable_aurora_statement_log_masking master switch; with the master off this flag is a silent no-op."
  type        = bool
  default     = false
}

variable "de_mysql_rds_config" {
  description = "Sizing config for the standalone MySQL RDS instance created when enable_de_mysql_rds is true."
  type = object({
    instance_class          = optional(string, "db.t4g.micro")
    engine_version          = optional(string, "8.4.7")
    allocated_storage       = optional(number, 20)
    max_allocated_storage   = optional(number, 100)
    backup_retention_period = optional(number, 7)
    multi_az                = optional(bool, false)
    deletion_protection     = optional(bool, true)
  })
  default = {}
}

variable "require_secure_transport" {
  description = "Require a verified TLS connection to MySQL for the api, api-reconciler, and de services. When true, the RDS CA path env var is injected into those services so the app verifies the DB server certificate. Enable per-env once the service makes the RDS CA bundle available at that path (e.g. fetched at container start)."
  type        = bool
  default     = false
}

variable "enable_route53" {
  description = "Enable Route 53 for DNS management"
  type        = bool
  default     = true
}

variable "enable_s3" {
  description = "Enable S3 for static file storage"
  type        = bool
  default     = true
}

variable "enable_slack_notifications" {
  description = "Enable Slack notifications (master switch)"
  type        = bool
  default     = true
}

variable "enable_alert_notifications" {
  description = "Enable Slack alert notifications (CloudWatch alarms, GuardDuty findings)"
  type        = bool
  default     = true

  validation {
    condition     = var.enable_alert_notifications || !var.enable_slack_notifications
    error_message = "Alarm actions still point to the alerts Slack topic. Turning off alert notifications while Slack notifications are on leaves them pointing at nothing."
  }
}

variable "enable_deployment_notifications" {
  description = "Enable Slack deployment notifications (CodePipeline events)"
  type        = bool
  default     = true
}

variable "enable_vpc" {
  description = "Enable VPC for the services"
  type        = bool
  default     = true
}

variable "enable_fck_nat" {
  description = "Run the fck-nat egress instance in non-prod envs that own their VPC. The egress EIP stays when this is false."
  type        = bool
  default     = true
}

variable "enable_vpc_flow_logs" {
  description = "Enable VPC flow logs delivered to S3 (parquet, hive-compatible partitions, 600s aggregation). Creates a per-env S3 bucket with a 365-day lifecycle."
  type        = bool
  default     = true
}

variable "manage_existing_vpc_flow_log" {
  description = "Create an aws_flow_log against the existing VPC referenced by existing_vpc_details. Only meaningful when use_existing_vpc is true. Set to true exactly once per shared legacy VPC (one env owns each shared VPC's flow log). Default false to avoid duplicate flow logs."
  type        = bool
  default     = false
}

variable "enable_waf" {
  description = "Enable WAF for the CloudFront distribution"
  type        = bool
  default     = true
}

variable "enable_pagerduty" {
  description = "Enable PagerDuty notifications for CloudWatch alarms (us-east-1)"
  type        = bool
  default     = false
}

variable "existing_vpc_details" {
  description = "Details of the existing VPC to use if use_existing_vpc is true."
  type = object({
    id                      = string
    cidr_block              = string
    public_subnet_ids       = optional(list(string), [])
    private_subnet_ids      = optional(list(string), [])
    public_route_table_ids  = optional(list(string), [])
    private_route_table_ids = optional(list(string), [])
  })
  default = {
    id                      = "vpc-foobar"
    cidr_block              = "10.99.0.0/16"
    public_subnet_ids       = ["subnet-foobar-public-1", "subnet-foobar-public-2"]
    private_subnet_ids      = ["subnet-foobar-private-1", "subnet-foobar-private-2"]
    public_route_table_ids  = ["rtb-foobar-public-1", "rtb-foobar-public-2"]
    private_route_table_ids = ["rtb-foobar-private-1", "rtb-foobar-private-2"]
  }
}

variable "enable_external_processor" {
  description = "Use external-processor (extproc) components running outside of Acme infrastructure. external-processor consists of the following components: api, de, and eg."
  type        = bool
  default     = false
}

variable "issuer_code" {
  description = "The code name for the issuer for PR and EG services. It should be uppercase. This variable is used by the ALB module using enable_external_processor."
  type        = string
  default     = ""
}

variable "image_promotion_source_environment" {
  description = "Source environment for image promotion. `enable_codepipeline_image_promotion_step` must be `true`."
  type        = string
  default     = "dev"
}

variable "image_promotion_source_ecr" {
  description = "Source ECR repository for image promotion. `enable_codepipeline_image_promotion_step` must be `true`."
  type        = string
  default     = "111111111111.dkr.ecr.sa-east-1.amazonaws.com/acme-platform-image"
}

variable "image_promotion_destination_environment" {
  description = "Destination environment for image promotion. `enable_codepipeline_image_promotion_step` must be `true`."
  type        = string
  default     = "qa"
}

variable "image_promotion_destination_ecr" {
  description = "Destination ECR repository for image promotion. `enable_codepipeline_image_promotion_step` must be `true`."
  type        = string
  default     = "111111111111.dkr.ecr.sa-east-1.amazonaws.com/acme-platform-image"
}

variable "image_repository_name" {
  description = "ECR repository name"
  type        = string
  default     = "acme-platform-image"
}

variable "legacy_endpoints" {
  description = "Legacy endpoints. The use_legacy_endpoints flag must be true to use this."
  type        = list(string)
  default     = ["legacy.example.com"]
}

variable "legacy_db_redis_server_details" {
  description = "Details of the legacy database and redis servers"
  type = object({
    vpc = object({
      rt_ids     = list(string)
      cidr_block = string
      id         = string
      owner_id   = string
    })

    db = optional(object({
      sg_id = string
    }))

    redis = optional(object({
      sg_id = string
    }))
  })
  default = {
    vpc = {
      rt_ids     = []
      cidr_block = ""
      id         = ""
      owner_id   = ""
    }

    db = {
      sg_id = ""
    }

    redis = {
      sg_id = ""
    }
  }
}

variable "phpmyadmin_image" {
  description = "Docker image for phpMyAdmin"
  type        = string
  default     = "333333333333.dkr.ecr.sa-east-1.amazonaws.com/tools/phpmyadmin:5.2.3-apache-20261125"
}

variable "iso8583_playground_image" {
  description = "Docker image for iso8583-playground"
  type        = string
  default     = "333333333333.dkr.ecr.sa-east-1.amazonaws.com/tools/iso8583-playground:v0.1.8-20261016-00"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "sa-east-1"
}

# AWS cron runs in UTC; this is 3 PM PHT.
variable "rds_scheduler_cron_start_time" {
  description = "Cron expression for the start time of the RDS instances"
  type        = string
  default     = "cron(0 7 ? * MON-FRI *)"
}

# AWS cron runs in UTC; this is 12 AM PHT.
variable "rds_scheduler_cron_stop_time" {
  description = "Cron expression for the stop time of the RDS instances"
  type        = string
  default     = "cron(0 16 ? * MON-FRI *)"
}

variable "aurora_instance_count" {
  description = "Number of Aurora instances to create. Defaults to 1 for non-prod, override to 2+ for prod or benchmarking."
  type        = number
  default     = 1
}

variable "aurora_cluster_identifier_random_suffix" {
  description = "Append a random 6-character suffix to the Aurora cluster identifier (e.g. acme-prod-central-abc123). Use when recreating a cluster while the old one still exists in AWS to avoid name conflicts. Default false keeps the bare identifier. Final name is truncated to RDS's 63-character limit if necessary."
  type        = bool
  default     = false
}

variable "serverless_aurora_scaling_configuration" {
  description = "Serverless Aurora scaling configuration. 1 ACU = 2 GB of RAM."
  type = object({
    min_capacity = number
    max_capacity = number
  })
  default = {
    min_capacity = 0
    max_capacity = 1
  }
}

variable "aurora_reader_promotion_tier" {
  description = "Failover promotion tier applied to every Aurora cluster instance. Only readers consult it: tiers 2-15 let a serverless reader scale on its own load instead of mirroring writer capacity like the tier 0-1 default; writers ignore it. null keeps the provider default (tier 0)."
  type        = number
  default     = null
}

variable "aurora_backup_retention_period" {
  description = "Days of automated Aurora backups to keep."
  type        = number
  default     = 7
}

variable "aurora_storage_type" {
  description = "Aurora storage type: aurora (Standard) or aurora-iopt1 (I/O-Optimized)."
  type        = string
  default     = "aurora"
}

variable "aurora_binlog_format" {
  description = "Aurora MySQL binlog_format. OFF lets an idle Serverless v2 writer auto-pause; a DMS CDC source needs ROW."
  type        = string
  default     = "ROW"
}

variable "pr_aurora_instance_count" {
  description = "Number of instances in the pr Aurora cluster. Keep 1 for dev/qa; set 2 in prod for an HA reader."
  type        = number
  default     = 1
}

variable "pr_serverless_aurora_scaling_configuration" {
  description = "Scaling configuration for the pr Aurora cluster, separate from central's so prod sizing overrides don't apply to both. 1 ACU = 2 GB of RAM."
  type = object({
    min_capacity = number
    max_capacity = number
  })
  default = {
    min_capacity = 0
    max_capacity = 1
  }
}

variable "services" {
  description = "List of services to enable"
  type        = list(string)
  default = [
    "api",
    "api-reconciler",
    "apigw-central",
    "apigw-pr",
    "authenticator",
    "central",
    "de",
    "eg",
    "pr",
    "spa"
  ]
}

variable "eg_extra_count" {
  description = "Extra parallel eg instances for load tests (eg-2..eg-N+1 on ports 5003+, sharing eg's image and config); 0 disables"
  type        = number
  default     = 0

  validation {
    condition     = var.eg_extra_count >= 0 && floor(var.eg_extra_count) == var.eg_extra_count
    error_message = "eg_extra_count must be a whole number >= 0."
  }
}

variable "service_overall_cpu_mem_combination" {
  description = "Overall CPU and memory combination for the services. See: https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-cpu-memory-error.html"
  type = object({
    cpu = number
    mem = number
  })
  default = {
    cpu = 512
    mem = 1024
  }
}

variable "service_repositories" {
  description = "Map of services to their image repositories"
  type        = map(string)
  default = {
    api            = "acme-api"
    api-reconciler = "acme-api"
    apigw-central  = "acme-apigw"
    apigw-pr       = "acme-apigw"
    authenticator  = "acme-saas"
    central        = "acme-central"
    de             = "acme-de"
    eg             = "acme-eg"
    pr             = "acme-saas"
    spa            = "spa"
  }
}

# NOTE: ECR tags are mutable. Pin by digest if a version tag ever gets re-pushed.
variable "image_tags" {
  description = "Pinned image tag per service repository"
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k in keys(var.image_tags) : contains(values(var.service_repositories), k)])
    error_message = "Each image_tags key must be a repository name from service_repositories."
  }
}

variable "service_specs" {
  description = "Map of services and their specifications following this format (CPU:Memory)"
  type        = map(string)
  default = {
    api            = "100:300"
    api-reconciler = "100:300"
    apigw-central  = "200:300"
    apigw-pr       = "200:300"
    authenticator  = "200:300"
    central        = "500:500"
    de             = "100:300"
    eg             = "100:300"
    pr             = "200:300"
  }

  validation {
    condition     = alltrue([for v in values(var.service_specs) : can(regex("^\\d+:\\d+$", v))])
    error_message = "Each service_specs value must be \"CPU:Memory\" with both parts numeric, e.g. \"200:300\"."
  }
}

variable "service_ports" {
  description = "Map of services and their ports"
  type        = map(number)
  default = {
    api            = 4434
    api-reconciler = 4434
    apigw-central  = 8080
    apigw-pr       = 8080
    authenticator  = 5000
    central        = 4434
    de             = 4434
    eg             = 5002
    pr             = 5000
  }
}

# Cron hours read in UTC unless the env sets timezone. The UTC defaults below are 3 PM PHT
# business_hours and 2 AM PHT off_hours, daily so weekend starts still scale down.
variable "autoscaling_schedule" {
  description = "Cron schedules for ECS autoscaling (business_hours = scale up, off_hours = scale down) plus the weekend_guard bool - true adds a 5-min SAT,SUN re-zero action on non-prod so accidental weekend starts self-heal"
  type = object({
    business_hours = string
    off_hours      = string
    weekend_guard  = optional(bool, true)
    timezone       = optional(string)
  })
  default = {
    business_hours = "cron(0 7 ? * MON-FRI *)"
    off_hours      = "cron(0 18 ? * * *)"
  }
}

variable "service_task_count" {
  description = "Map of services and their task count (Desired:Minimum:Maximum)"
  type        = map(string)
  default = {
    api            = "1:1:1"
    api-reconciler = "1:1:1"
    apigw-central  = "1:1:1"
    apigw-pr       = "1:1:1"
    authenticator  = "1:1:1"
    central        = "1:1:1"
    de             = "1:1:1"
    eg             = "1:1:1"
    pr             = "1:1:1"
  }

  validation {
    condition     = alltrue([for v in values(var.service_task_count) : can(regex("^\\d+:\\d+:\\d+$", v))])
    error_message = "Each service_task_count value must be \"Desired:Minimum:Maximum\" with all three parts numeric, e.g. \"1:1:2\"."
  }

  validation {
    condition     = alltrue([for v in values(var.service_task_count) : try(tonumber(split(":", v)[1]) <= tonumber(split(":", v)[2]), true)])
    error_message = "Each service_task_count value must have Minimum <= Maximum."
  }
}

variable "slack_username" {
  description = "Slack username"
  type        = string
  default     = "aws-acme"
}

variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
  default = {
    project     = "acme"
    environment = "dev"
    tf          = "true"
  }
}

variable "twingate_ip" {
  description = "Twingate IP address"
  type        = string
  default     = "192.0.2.10/32"
}

variable "twingate_transit_gateway_id" {
  description = "Twingate Transit Gateway ID. This has been created manually in the master payer account. Required if use_twingate_transit_gateway is true."
  type        = string
  default     = "tgw-0aaaaaaaaaaaaaaaa"
}

variable "twingate_vpc_cidr_block" {
  description = "Twingate VPC CIDR block"
  type        = string
  default     = "10.255.0.0/16"
}

variable "twingate_vpc_route_table_ids" {
  description = "Twingate VPC route table IDs"
  type        = list(string)
  default = [
    "rtb-0aaaaaaaaaaaaaaa1",
    "rtb-0aaaaaaaaaaaaaaa2"
  ]
}

variable "use_legacy_db" {
  description = "Use legacy database (not Serverless Aurora)"
  type        = bool
  default     = false
}

variable "use_legacy_redis" {
  description = "Use legacy Redis (not Valkey)"
  type        = bool
  default     = false
}

variable "elasticache_node_type" {
  description = "Node type for the Valkey replication groups"
  type        = string
  default     = "cache.t4g.small"
}

variable "use_legacy_endpoints" {
  description = "Switch to use legacy endpoints. The legacy_endpoints variable must be set."
  type        = bool
  default     = false
}

# tflint-ignore: terraform_unused_declarations
variable "use_existing_vpc" {
  description = "Use existing VPC instead of creating a new one."
  type        = bool
  default     = false
}

variable "use_service_specs" {
  description = "Use custom service specifications. Please see the service_specs variable."
  type        = bool
  default     = false
}

variable "use_twingate_transit_gateway" {
  description = "Use Twingate Transit Gateway to allow access from local network to AWS resources."
  type        = bool
  default     = false
}

variable "enable_https_origin" {
  description = "Serve the CloudFront -> ALB origin hop over HTTPS. Flip per env only after the :443 listener exists there."
  type        = bool
  default     = false
}

variable "enable_tls_to_ecs" {
  description = "Terminate TLS in an nginx sidecar on the ALB-fronted services and shift their target groups to HTTPS :8443."
  type        = bool
  default     = false
}

variable "enable_gateway_deep_echo" {
  description = "Point the apigw-* container health check at the gateway-local /healthz so their /echo is free to proxy through to the backend. Only flip once that env's apigw-*.yaml has a healthz pipeline."
  type        = bool
  default     = false
}

variable "tls_proxy_image" {
  description = "Docker image for the TLS-terminating nginx sidecar"
  type        = string
  default     = "333333333333.dkr.ecr.sa-east-1.amazonaws.com/tools/nginx:1.30.8-alpine-slim"
}

variable "use_private_nlb_for_eg" {
  description = "Use private NLB for EG service only."
  type        = bool
  default     = false
}

variable "use_public_nlb_for_eg" {
  description = "Use public NLB for EG service only."
  type        = bool
  default     = false
}

variable "main_route_53_zone_id" {
  description = "Main Route 53 zone ID"
  type        = string
  default     = "Z0123456789ABCDEFGHIJ"
}

variable "additional_parent_zone_name" {
  description = "When set, creates this parent zone in the master payer account (aws.main) for the aws.example.com dual-run. Only acme-sandbox may set it — Route 53 allows duplicate same-name zones, so a second setter creates a silent split-brain parent."
  type        = string
  default     = ""
}

variable "additional_domain_name" {
  description = "When set, this env dual-runs a second hostname alongside domain_name (aws.example.com migration): second Route 53 zone, cert SANs, CloudFront aliases, health checks, PMA URI."
  type        = string
  default     = ""
}

variable "additional_main_route_53_zone_id" {
  description = "Zone ID of the aws.example.com parent zone in the master payer account; receives the additional domain's NS delegation."
  type        = string
  default     = "Z0234567890KLMNOPQRST"
}

variable "nlb_cert_wildcard" {
  description = "Wildcard SAN added to the example.com cert for the legacy EKS NLBs. Empty means no cert."
  type        = string
  default     = ""
}

variable "nlb_cnames" {
  description = "example.com hostname to legacy EKS NLB hostname. Written into the parent zone in the main account."
  type        = map(string)
  default     = {}
}

variable "route_53_health_check_urls" {
  description = "Extra HTTPS URLs to create Route 53 health checks for (e.g. legacy EB/EKS endpoints in hybrid envs). The Fargate app paths /api/v1/version and /call-center/log-in are always auto-created when var.domain_name is set; this list is additive."
  type        = list(string)
  default     = []
}

variable "cloudwatch_route53_dashboard" {
  description = "Cross-environment Route 53 health check dashboard. Map of label to health check ID."
  type        = map(string)
  default     = {}
}
