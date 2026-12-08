
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
DROP TABLE IF EXISTS `agent_install_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `agent_install_records` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `agent_key` varchar(64) NOT NULL,
  `agent_name` varchar(120) NOT NULL,
  `host_type` varchar(20) NOT NULL,
  `asset_id` bigint(20) unsigned NOT NULL,
  `hostname` varchar(120) NOT NULL,
  `host_ip` varchar(64) NOT NULL,
  `platform` varchar(20) NOT NULL,
  `status` varchar(20) NOT NULL,
  `output` text,
  `error_message` varchar(500) DEFAULT NULL,
  `operator_id` bigint(20) unsigned DEFAULT NULL,
  `executed_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_agent_install_records_executed_at` (`executed_at`),
  KEY `idx_agent_install_records_agent_key` (`agent_key`),
  KEY `idx_agent_install_records_host_type` (`host_type`),
  KEY `idx_agent_install_records_asset_id` (`asset_id`),
  KEY `idx_agent_install_records_status` (`status`),
  KEY `idx_agent_install_records_operator_id` (`operator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `alert_histories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alert_histories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `status` varchar(30) NOT NULL,
  `severity` varchar(30) NOT NULL,
  `policy_name` varchar(120) DEFAULT NULL,
  `rule_name` varchar(160) DEFAULT NULL,
  `target_name` varchar(255) DEFAULT NULL,
  `message` varchar(2000) DEFAULT NULL,
  `current_value` varchar(120) DEFAULT NULL,
  `threshold` varchar(120) DEFAULT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  `recovered_at` datetime(3) DEFAULT NULL,
  `handler` varchar(120) DEFAULT NULL,
  `handled_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `policy_id` bigint(20) unsigned DEFAULT NULL,
  `policy_rule_id` bigint(20) unsigned DEFAULT NULL,
  `fingerprint` varchar(64) DEFAULT NULL,
  `last_seen_at` datetime(3) DEFAULT NULL,
  `notice_count` bigint(20) NOT NULL DEFAULT '0',
  `last_notified_at` datetime(3) DEFAULT NULL,
  `labels` text,
  `notification_status` varchar(30) DEFAULT NULL,
  `notification_error` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_alert_histories_status` (`status`),
  KEY `idx_alert_histories_severity` (`severity`),
  KEY `idx_alert_histories_policy_name` (`policy_name`),
  KEY `idx_alert_histories_started_at` (`started_at`),
  KEY `idx_alert_histories_fingerprint` (`fingerprint`),
  KEY `idx_alert_histories_last_seen_at` (`last_seen_at`),
  KEY `idx_alert_histories_policy_id` (`policy_id`),
  KEY `idx_alert_histories_policy_rule_id` (`policy_rule_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `alert_policies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alert_policies` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `description` varchar(1000) DEFAULT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  `notifier` varchar(120) DEFAULT NULL,
  `silence_seconds` bigint(20) NOT NULL DEFAULT '300',
  `repeat_seconds` bigint(20) NOT NULL DEFAULT '600',
  `max_notices` bigint(20) NOT NULL DEFAULT '10',
  `send_recovery` tinyint(1) NOT NULL DEFAULT '1',
  `labels` text,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `firing_template_ids` text,
  `recovery_template_ids` text,
  `platform` varchar(20) NOT NULL DEFAULT 'all',
  `monitor_source` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_alert_policies_name` (`name`),
  KEY `idx_alert_policies_project_group` (`project_group`),
  KEY `idx_alert_policies_platform` (`platform`),
  KEY `idx_alert_policies_monitor_source` (`monitor_source`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `alert_policy_rules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alert_policy_rules` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `policy_id` bigint(20) unsigned NOT NULL,
  `template_id` bigint(20) unsigned NOT NULL,
  `operator` varchar(8) NOT NULL DEFAULT '>',
  `threshold` double NOT NULL,
  `severity` varchar(30) NOT NULL DEFAULT '警告',
  `duration_seconds` bigint(20) NOT NULL DEFAULT '0',
  `prom_ql` text,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_alert_policy_template` (`policy_id`,`template_id`),
  KEY `idx_alert_policy_rules_template_id` (`template_id`),
  KEY `idx_alert_policy_rules_policy_id` (`policy_id`),
  CONSTRAINT `fk_alert_policy_rules_template` FOREIGN KEY (`template_id`) REFERENCES `alert_rule_templates` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `alert_rule_states`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alert_rule_states` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `policy_rule_id` bigint(20) unsigned NOT NULL,
  `fingerprint` varchar(64) NOT NULL,
  `first_seen_at` datetime(3) DEFAULT NULL,
  `last_seen_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_alert_rule_fingerprint` (`policy_rule_id`,`fingerprint`),
  KEY `idx_alert_rule_states_policy_rule_id` (`policy_rule_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `alert_rule_templates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alert_rule_templates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(160) NOT NULL,
  `category` varchar(60) NOT NULL,
  `description` varchar(1000) DEFAULT NULL,
  `metric_key` varchar(255) NOT NULL,
  `unit` varchar(40) NOT NULL,
  `value_type` varchar(30) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `promql` text,
  `condition` varchar(40) DEFAULT NULL,
  `severity` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_alert_rule_templates_name` (`name`),
  KEY `idx_alert_rule_templates_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `api_business_functions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `api_business_functions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `group_id` bigint(20) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `description` varchar(500) DEFAULT NULL,
  `status` bigint(20) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_api_business_function` (`group_id`,`name`),
  KEY `idx_api_business_functions_group_id` (`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `api_monitors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `api_monitors` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `business_function_id` bigint(20) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `url` varchar(1000) NOT NULL,
  `method` varchar(20) NOT NULL,
  `status` bigint(20) NOT NULL DEFAULT '1',
  `description` varchar(1000) DEFAULT NULL,
  `health_status` varchar(30) NOT NULL DEFAULT 'unknown',
  `last_check_time` datetime(3) DEFAULT NULL,
  `last_response_time` bigint(20) DEFAULT NULL,
  `last_status_code` bigint(20) DEFAULT NULL,
  `last_error` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `timeout_seconds` bigint(20) NOT NULL DEFAULT '30',
  `interval_seconds` bigint(20) NOT NULL DEFAULT '30',
  `request_config` longtext,
  `consecutive_failures` bigint(20) NOT NULL DEFAULT '0',
  `consecutive_successes` bigint(20) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_api_monitors_business_function_id` (`business_function_id`),
  CONSTRAINT `fk_api_business_functions_monitors` FOREIGN KEY (`business_function_id`) REFERENCES `api_business_functions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `application_assets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `application_assets` (
  `asset_id` bigint(20) unsigned NOT NULL,
  `application_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`asset_id`,`application_id`),
  KEY `fk_application_assets_application` (`application_id`),
  CONSTRAINT `fk_application_assets_application` FOREIGN KEY (`application_id`) REFERENCES `applications` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_application_assets_asset` FOREIGN KEY (`asset_id`) REFERENCES `assets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `applications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `applications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `code` varchar(80) NOT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `status` varchar(40) DEFAULT NULL,
  `environment` varchar(40) DEFAULT NULL,
  `repo_url` varchar(255) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `application_type` varchar(40) DEFAULT NULL,
  `git_branch` varchar(120) DEFAULT NULL,
  `git_credential_id` bigint(20) unsigned DEFAULT NULL,
  `jenkins_url` varchar(255) DEFAULT NULL,
  `jenkins_job` varchar(255) DEFAULT NULL,
  `jenkins_credential_id` bigint(20) unsigned DEFAULT NULL,
  `argo_cd_url` varchar(255) DEFAULT NULL,
  `argo_cd_application` varchar(255) DEFAULT NULL,
  `argo_cd_credential_id` bigint(20) unsigned DEFAULT NULL,
  `k8s_cluster_id` bigint(20) unsigned DEFAULT NULL,
  `k8s_namespace` varchar(120) DEFAULT NULL,
  `k8s_workload_type` varchar(40) DEFAULT NULL,
  `k8s_workload` varchar(120) DEFAULT NULL,
  `k8s_container` varchar(120) DEFAULT NULL,
  `default_release_method` varchar(30) DEFAULT NULL,
  `development_owner_account` varchar(120) DEFAULT NULL,
  `development_owner_name` varchar(120) DEFAULT NULL,
  `test_owner_account` varchar(120) DEFAULT NULL,
  `test_owner_name` varchar(120) DEFAULT NULL,
  `operations_owner_account` varchar(120) DEFAULT NULL,
  `operations_owner_name` varchar(120) DEFAULT NULL,
  `security_owner_account` varchar(120) DEFAULT NULL,
  `security_owner_name` varchar(120) DEFAULT NULL,
  `approval_mode` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_applications_code` (`code`),
  KEY `idx_applications_development_owner_account` (`development_owner_account`),
  KEY `idx_applications_test_owner_account` (`test_owner_account`),
  KEY `idx_applications_operations_owner_account` (`operations_owner_account`),
  KEY `idx_applications_security_owner_account` (`security_owner_account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `asset_authorization_group_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `asset_authorization_group_members` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `group_id` bigint(20) unsigned NOT NULL,
  `user_id` bigint(20) unsigned NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_asset_auth_group_member` (`group_id`,`user_id`),
  KEY `idx_asset_authorization_group_members_group_id` (`group_id`),
  KEY `idx_asset_authorization_group_members_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `asset_authorization_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `asset_authorization_groups` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `description` varchar(500) DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_asset_authorization_groups_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `asset_authorization_hosts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `asset_authorization_hosts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `group_id` bigint(20) unsigned NOT NULL,
  `host_type` varchar(20) NOT NULL,
  `asset_id` bigint(20) unsigned NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_asset_auth_host` (`group_id`,`host_type`,`asset_id`),
  KEY `idx_asset_authorization_hosts_group_id` (`group_id`),
  KEY `idx_asset_authorization_hosts_host_type` (`host_type`),
  KEY `idx_asset_authorization_hosts_asset_id` (`asset_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `assets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `assets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `hostname` varchar(120) NOT NULL,
  `ip` varchar(64) NOT NULL,
  `type` varchar(40) NOT NULL,
  `status` varchar(40) NOT NULL,
  `environment` varchar(40) NOT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `location` varchar(120) DEFAULT NULL,
  `cpu_cores` bigint(20) DEFAULT NULL,
  `memory_gb` bigint(20) DEFAULT NULL,
  `storage_gb` bigint(20) DEFAULT NULL,
  `operating_system` varchar(120) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `company` varchar(120) DEFAULT NULL,
  `department` varchar(120) DEFAULT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  `category` varchar(40) NOT NULL DEFAULT 'cloud',
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `ssh_port` bigint(20) NOT NULL DEFAULT '22',
  PRIMARY KEY (`id`),
  KEY `idx_assets_credential_id` (`credential_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_balance_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_balance_events` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `monitor_id` bigint(20) unsigned DEFAULT NULL,
  `revision` bigint(20) unsigned DEFAULT NULL,
  `name` varchar(120) DEFAULT NULL,
  `provider` varchar(20) DEFAULT NULL,
  `site` varchar(20) DEFAULT NULL,
  `metric` varchar(20) DEFAULT NULL,
  `kind` varchar(20) DEFAULT NULL,
  `balance` varchar(40) DEFAULT NULL,
  `currency` varchar(10) DEFAULT NULL,
  `threshold` varchar(40) DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  `error` varchar(500) DEFAULT NULL,
  `attempts` bigint(20) DEFAULT NULL,
  `next_attempt` datetime(3) DEFAULT NULL,
  `sent_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cloud_balance_events_monitor_id` (`monitor_id`),
  KEY `idx_cloud_balance_events_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_balance_monitors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_balance_monitors` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `provider` varchar(20) DEFAULT NULL,
  `site` varchar(20) DEFAULT NULL,
  `secret_key_id` bigint(20) unsigned DEFAULT NULL,
  `metric` varchar(20) DEFAULT NULL,
  `currency` varchar(10) DEFAULT NULL,
  `threshold` varchar(40) DEFAULT NULL,
  `interval_seconds` bigint(20) DEFAULT NULL,
  `repeat_seconds` bigint(20) DEFAULT NULL,
  `notification_id` bigint(20) unsigned DEFAULT NULL,
  `send_recovery` tinyint(1) DEFAULT NULL,
  `enabled` tinyint(1) DEFAULT NULL,
  `revision` bigint(20) unsigned DEFAULT NULL,
  `last_balance` varchar(40) DEFAULT NULL,
  `last_currency` varchar(10) DEFAULT NULL,
  `last_checked_at` datetime(3) DEFAULT NULL,
  `last_success_at` datetime(3) DEFAULT NULL,
  `last_evaluated_at` datetime(3) DEFAULT NULL,
  `next_check_at` datetime(3) DEFAULT NULL,
  `last_error` varchar(500) DEFAULT NULL,
  `alarm_active` tinyint(1) DEFAULT NULL,
  `alarm_notified` tinyint(1) DEFAULT NULL,
  `last_notified_at` datetime(3) DEFAULT NULL,
  `lease_owner` varchar(64) DEFAULT NULL,
  `lease_until` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_cloud_balance_monitors_name` (`name`),
  KEY `idx_cloud_balance_monitors_next_check_at` (`next_check_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_billing_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_billing_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `secret_key_id` bigint(20) unsigned NOT NULL,
  `provider` varchar(40) NOT NULL,
  `billing_month` varchar(7) NOT NULL,
  `product_code` varchar(160) NOT NULL,
  `product_name` varchar(255) NOT NULL,
  `original_amount` decimal(20,6) NOT NULL DEFAULT '0.000000',
  `discount_amount` decimal(20,6) NOT NULL DEFAULT '0.000000',
  `payable_amount` decimal(20,6) NOT NULL DEFAULT '0.000000',
  `cash_amount` decimal(20,6) NOT NULL DEFAULT '0.000000',
  `currency` varchar(20) NOT NULL,
  `synced_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `paid_amount` decimal(20,6) DEFAULT NULL,
  `outstanding_amount` decimal(20,6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_cloud_bill` (`secret_key_id`,`billing_month`,`product_code`),
  KEY `idx_cloud_billing_items_provider` (`provider`),
  KEY `idx_cloud_billing_items_billing_month` (`billing_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_billing_syncs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_billing_syncs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `secret_key_id` bigint(20) unsigned NOT NULL,
  `provider` varchar(40) NOT NULL,
  `billing_month` varchar(7) NOT NULL,
  `status` varchar(20) NOT NULL,
  `item_count` bigint(20) DEFAULT NULL,
  `total_amount` decimal(20,6) NOT NULL DEFAULT '0.000000',
  `currency` varchar(20) DEFAULT NULL,
  `message` text,
  `started_at` datetime(3) DEFAULT NULL,
  `finished_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cloud_billing_syncs_secret_key_id` (`secret_key_id`),
  KEY `idx_cloud_billing_syncs_billing_month` (`billing_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_hosts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_hosts` (
  `provider_network` text DEFAULT NULL,
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `hostname` varchar(120) NOT NULL,
  `ip` varchar(64) NOT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `type` varchar(40) NOT NULL,
  `status` varchar(40) NOT NULL,
  `environment` varchar(40) NOT NULL,
  `company` varchar(120) DEFAULT NULL,
  `department` varchar(120) DEFAULT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `location` varchar(120) DEFAULT NULL,
  `cpu_cores` bigint(20) DEFAULT NULL,
  `memory_gb` bigint(20) DEFAULT NULL,
  `storage_gb` bigint(20) DEFAULT NULL,
  `operating_system` varchar(120) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `machine_type` varchar(20) NOT NULL DEFAULT 'linux',
  `agent_status` varchar(20) NOT NULL DEFAULT '未部署',
  `bandwidth_mbps` double NOT NULL DEFAULT '0',
  `cloud_instance_id` varchar(120) DEFAULT NULL,
  `cloud_region` varchar(120) DEFAULT NULL,
  `lease_expire_at` datetime(3) DEFAULT NULL,
  `name` varchar(120) NOT NULL DEFAULT '',
  `ssh_port` bigint(20) NOT NULL DEFAULT '22',
  `public_ips` text,
  `private_ips` text,
  `network_observed_at` datetime(3) DEFAULT NULL,
  `primary_public_ipv4` varchar(45) DEFAULT NULL,
  `primary_private_ipv4` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cloud_hosts_credential_id` (`credential_id`),
  KEY `idx_cloud_hosts_agent_status` (`agent_status`),
  KEY `idx_cloud_hosts_cloud_instance_id` (`cloud_instance_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_scaling_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_scaling_members` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `policy_id` bigint(20) unsigned NOT NULL,
  `run_id` bigint(20) unsigned NOT NULL,
  `instance_id` varchar(120) NOT NULL,
  `cloud_host_id` bigint(20) unsigned DEFAULT NULL,
  `state` varchar(40) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `attachment_state` varchar(40) DEFAULT NULL,
  `attachment_error` varchar(1000) DEFAULT NULL,
  `node_name` varchar(120) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_cloud_scaling_members_instance_id` (`instance_id`),
  KEY `idx_cloud_scaling_members_policy_id` (`policy_id`),
  KEY `idx_cloud_scaling_members_run_id` (`run_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_scaling_policies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_scaling_policies` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `source_host_id` bigint(20) unsigned NOT NULL,
  `secret_key_id` bigint(20) unsigned NOT NULL,
  `cpu_threshold` double DEFAULT NULL,
  `evaluation_count` bigint(20) DEFAULT NULL,
  `step_size` bigint(20) DEFAULT NULL,
  `max_instances` bigint(20) DEFAULT NULL,
  `cooldown_seconds` bigint(20) DEFAULT NULL,
  `revision` bigint(20) unsigned DEFAULT NULL,
  `enabled` tinyint(1) DEFAULT NULL,
  `region` varchar(80) DEFAULT NULL,
  `source_instance_id` varchar(120) DEFAULT NULL,
  `image_id` varchar(120) DEFAULT NULL,
  `image_status` varchar(40) DEFAULT NULL,
  `image_requested_at` datetime(3) DEFAULT NULL,
  `image_token` varchar(64) DEFAULT NULL,
  `template_json` longtext,
  `last_cpu` double DEFAULT NULL,
  `consecutive_high` bigint(20) DEFAULT NULL,
  `last_sample_at` datetime(3) DEFAULT NULL,
  `last_scale_at` datetime(3) DEFAULT NULL,
  `last_error` varchar(1000) DEFAULT NULL,
  `lease_owner` varchar(64) DEFAULT NULL,
  `lease_until` datetime(3) DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `target_type` varchar(20) DEFAULT NULL,
  `target_cluster_id` bigint(20) unsigned DEFAULT NULL,
  `k8s_endpoint` varchar(253) DEFAULT NULL,
  `slb_id` varchar(120) DEFAULT NULL,
  `slb_group_id` varchar(120) DEFAULT NULL,
  `slb_listener_id` varchar(120) DEFAULT NULL,
  `slb_port` bigint(20) DEFAULT NULL,
  `slb_weight` bigint(20) DEFAULT NULL,
  `image_node_cluster_id` bigint(20) unsigned DEFAULT NULL,
  `image_node_marker` varchar(120) DEFAULT NULL,
  `source_guard_pending` tinyint(1) DEFAULT NULL,
  `trigger_mode` varchar(20) DEFAULT 'cpu',
  `memory_threshold` double DEFAULT NULL,
  `last_memory` double DEFAULT NULL,
  `scale_in_enabled` tinyint(1) DEFAULT NULL,
  `min_instances` bigint(20) DEFAULT '1',
  `scale_in_cpu_threshold` double DEFAULT NULL,
  `scale_in_memory_threshold` double DEFAULT NULL,
  `scale_in_evaluation_count` bigint(20) DEFAULT '10',
  `scale_in_cooldown_seconds` bigint(20) DEFAULT '900',
  `reclaim_grace_seconds` bigint(20) DEFAULT '60',
  `last_reclaim_at` datetime(3) DEFAULT NULL,
  `consecutive_low` bigint(20) DEFAULT NULL,
  `auto_enable_pending` tinyint(1) DEFAULT NULL,
  `fresh_image_pending` tinyint(1) DEFAULT NULL,
  `last_trigger_id` bigint(20) unsigned DEFAULT NULL,
  `last_trigger_at` datetime(3) DEFAULT NULL,
  `trigger_notice_state` varchar(30) DEFAULT NULL,
  `trigger_notice_channel_id` bigint(20) unsigned DEFAULT NULL,
  `slb_name` varchar(255) DEFAULT NULL,
  `slb_listener_name` varchar(255) DEFAULT NULL,
  `slb_group_name` varchar(255) DEFAULT NULL,
  `source_preview_json` longtext,
  `source_preview_updated_at` datetime(3) DEFAULT NULL,
  `image_progress` varchar(30) DEFAULT NULL,
  `image_cloud_status` varchar(40) DEFAULT NULL,
  `k8s_service_namespace` varchar(63) DEFAULT NULL,
  `k8s_service_name` varchar(63) DEFAULT NULL,
  `last_metric_source` varchar(20) DEFAULT NULL,
  `last_low_sample_at` datetime(3) DEFAULT NULL,
  `protected_instance_ids` text,
  `scale_out_scope` varchar(20) DEFAULT NULL,
  `scale_out_host_progress` text,
  `monitor_instance_ids` text,
  `alb_health_check_disabled` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_scaling_source` (`region`,`source_instance_id`),
  KEY `idx_cloud_scaling_policies_source_host_id` (`source_host_id`),
  KEY `idx_cloud_scaling_policies_secret_key_id` (`secret_key_id`),
  KEY `idx_cloud_scaling_policies_enabled` (`enabled`),
  KEY `idx_cloud_scaling_policies_image_status` (`image_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_scaling_reclaims`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_scaling_reclaims` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `policy_id` bigint(20) unsigned NOT NULL,
  `member_id` bigint(20) unsigned NOT NULL,
  `instance_id` varchar(120) NOT NULL,
  `mode` varchar(20) DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  `stage` varchar(30) DEFAULT NULL,
  `node_uid` varchar(120) DEFAULT NULL,
  `wait_until` datetime(3) DEFAULT NULL,
  `error` varchar(1000) DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `attempt_started_at` datetime(3) DEFAULT NULL,
  `workloads_json` text,
  `unregistered_ips_json` text,
  PRIMARY KEY (`id`),
  KEY `idx_cloud_scaling_reclaims_policy_id` (`policy_id`),
  KEY `idx_cloud_scaling_reclaims_member_id` (`member_id`),
  KEY `idx_cloud_scaling_reclaims_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cloud_scaling_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cloud_scaling_runs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `policy_id` bigint(20) unsigned NOT NULL,
  `client_token` varchar(64) NOT NULL,
  `requested_count` bigint(20) DEFAULT NULL,
  `status` varchar(40) DEFAULT NULL,
  `request_json` longtext,
  `instance_ids_json` text,
  `error` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `node_name` varchar(120) DEFAULT NULL,
  `bootstrap_secret` varchar(120) DEFAULT NULL,
  `bootstrap_retry` tinyint(1) DEFAULT NULL,
  `integration_started_at` datetime(3) DEFAULT NULL,
  `image_id` varchar(120) DEFAULT NULL,
  `trigger_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_cloud_scaling_runs_client_token` (`client_token`),
  KEY `idx_cloud_scaling_runs_policy_id` (`policy_id`),
  KEY `idx_cloud_scaling_runs_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `common_credentials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `common_credentials` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `alias` varchar(120) NOT NULL,
  `service_address` varchar(255) NOT NULL,
  `account_type` varchar(120) NOT NULL,
  `username` varchar(120) NOT NULL,
  `password` text,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `auth_type` varchar(20) NOT NULL DEFAULT 'password',
  `token` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_common_credentials_alias` (`alias`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `database_assets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `database_assets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `type` varchar(40) NOT NULL,
  `environment` varchar(40) NOT NULL,
  `status` varchar(40) NOT NULL,
  `host` varchar(160) NOT NULL,
  `port` bigint(20) NOT NULL,
  `credential` varchar(120) DEFAULT NULL,
  `prometheus` varchar(160) DEFAULT NULL,
  `version` varchar(80) DEFAULT NULL,
  `business` varchar(160) DEFAULT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `slow_log_path` varchar(500) DEFAULT NULL,
  `tags` varchar(500) DEFAULT NULL,
  `note` text,
  `monitor_status` varchar(40) NOT NULL DEFAULT '未接入',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_database_assets_type` (`type`),
  KEY `idx_database_assets_environment` (`environment`),
  KEY `idx_database_assets_status` (`status`),
  KEY `idx_database_assets_credential_id` (`credential_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `database_audit_executions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `database_audit_executions` (
  `id` varchar(100) NOT NULL,
  `audit_ticket_id` bigint(20) unsigned NOT NULL,
  `attempt_no` bigint(20) NOT NULL,
  `asset` varchar(160) DEFAULT NULL,
  `database` varchar(120) DEFAULT NULL,
  `sql` longtext,
  `snapshot_source` varchar(80) DEFAULT NULL,
  `account` varchar(120) DEFAULT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  `finished_at` datetime(3) DEFAULT NULL,
  `result` varchar(40) DEFAULT NULL,
  `affected_rows` bigint(20) DEFAULT NULL,
  `duration_ms` bigint(20) DEFAULT NULL,
  `error` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_audit_attempt` (`audit_ticket_id`,`attempt_no`),
  CONSTRAINT `fk_database_audit_tickets_executions` FOREIGN KEY (`audit_ticket_id`) REFERENCES `database_audit_tickets` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `database_audit_tickets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `database_audit_tickets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `ticket_id` varchar(80) NOT NULL,
  `title` varchar(200) NOT NULL,
  `type` varchar(20) NOT NULL,
  `status` varchar(40) NOT NULL,
  `risk` varchar(20) DEFAULT NULL,
  `asset` varchar(160) DEFAULT NULL,
  `database` varchar(120) DEFAULT NULL,
  `approval` varchar(40) DEFAULT NULL,
  `approver` varchar(120) DEFAULT NULL,
  `executor` varchar(120) DEFAULT NULL,
  `rollback` tinyint(1) DEFAULT NULL,
  `duration` varchar(40) DEFAULT NULL,
  `max_rows` bigint(20) DEFAULT NULL,
  `exportable` tinyint(1) DEFAULT NULL,
  `sql` text NOT NULL,
  `rollback_sql` text,
  `note` text,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `creator` varchar(120) DEFAULT NULL,
  `history` longtext,
  `execution_result` varchar(40) DEFAULT NULL,
  `execution_error` text,
  `affected_rows` bigint(20) DEFAULT NULL,
  `execution_at` datetime(3) DEFAULT NULL,
  `execution_by` varchar(120) DEFAULT NULL,
  `executions` longtext,
  `executions_migrated` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_database_audit_tickets_ticket_id` (`ticket_id`),
  KEY `idx_database_audit_tickets_type` (`type`),
  KEY `idx_database_audit_tickets_status` (`status`),
  KEY `idx_database_audit_tickets_creator` (`creator`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `database_query_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `database_query_records` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `source` varchar(160) NOT NULL,
  `database` varchar(120) DEFAULT NULL,
  `sql` text NOT NULL,
  `status` varchar(40) NOT NULL,
  `duration` varchar(40) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `asset_id` bigint(20) unsigned DEFAULT NULL,
  `error` text,
  PRIMARY KEY (`id`),
  KEY `idx_database_query_records_status` (`status`),
  KEY `idx_database_query_records_asset_id` (`asset_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `database_slow_log_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `database_slow_log_tasks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `task_id` varchar(80) NOT NULL,
  `instance` varchar(200) NOT NULL,
  `status` varchar(40) NOT NULL,
  `progress` varchar(500) DEFAULT NULL,
  `file_name` varchar(255) DEFAULT NULL,
  `rows_json` longtext,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `asset_id` bigint(20) unsigned DEFAULT NULL,
  `source` varchar(40) DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `mode` varchar(30) DEFAULT NULL,
  `range` varchar(30) DEFAULT NULL,
  `start_at` datetime(3) DEFAULT NULL,
  `end_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_database_slow_log_tasks_task_id` (`task_id`),
  KEY `idx_database_slow_log_tasks_status` (`status`),
  KEY `idx_database_slow_log_tasks_asset_id` (`asset_id`),
  KEY `idx_database_slow_log_tasks_mode` (`mode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `domain_analyses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `domain_analyses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `domain_id` bigint(20) unsigned NOT NULL,
  `host_name` varchar(80) NOT NULL,
  `record_type` varchar(40) NOT NULL,
  `analyze_host` text NOT NULL,
  `host_status` varchar(40) NOT NULL DEFAULT 'ENABLE',
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `cloud_secret_key_id` bigint(20) unsigned DEFAULT NULL,
  `cloud_record_id` varchar(120) DEFAULT NULL,
  `ttl` bigint(20) DEFAULT NULL,
  `line` varchar(120) DEFAULT NULL,
  `priority` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_domain_analyses_domain_id` (`domain_id`),
  KEY `idx_domain_analyses_cloud_secret_key_id` (`cloud_secret_key_id`),
  KEY `idx_domain_analyses_cloud_record_id` (`cloud_record_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `domains`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `domains` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `platform` varchar(80) NOT NULL,
  `status` varchar(80) DEFAULT NULL,
  `registered_at` varchar(32) DEFAULT NULL,
  `expires_at` varchar(32) DEFAULT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_domains_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_action_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_action_events` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `event_key` varchar(64) DEFAULT NULL,
  `delivery_id` bigint(20) unsigned DEFAULT NULL,
  `binding_id` bigint(20) unsigned DEFAULT NULL,
  `account` varchar(120) DEFAULT NULL,
  `action` varchar(32) DEFAULT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `status` varchar(32) DEFAULT NULL,
  `result` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_feishu_action_events_event_key` (`event_key`),
  KEY `idx_feishu_action_events_delivery_id` (`delivery_id`),
  KEY `idx_feishu_action_events_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_approval_definitions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_approval_definitions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `app_id` varchar(100) DEFAULT NULL,
  `kind` varchar(20) DEFAULT NULL,
  `name` varchar(120) DEFAULT NULL,
  `approval_code` varchar(100) DEFAULT NULL,
  `approval_id` varchar(100) DEFAULT NULL,
  `creating` tinyint(1) DEFAULT NULL,
  `field_map_json` text,
  `enabled` tinyint(1) DEFAULT NULL,
  `subscribed` tinyint(1) DEFAULT NULL,
  `error` varchar(1000) DEFAULT NULL,
  `scan_from` datetime(3) DEFAULT NULL,
  `scan_end` datetime(3) DEFAULT NULL,
  `page_token` text,
  `next_scan` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_feishu_native_kind` (`app_id`,`kind`),
  UNIQUE KEY `idx_feishu_native_code` (`app_id`,`approval_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_approval_instances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_approval_instances` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `app_id` varchar(100) DEFAULT NULL,
  `instance_code` varchar(100) DEFAULT NULL,
  `approval_code` varchar(100) DEFAULT NULL,
  `kind` varchar(20) DEFAULT NULL,
  `title` varchar(200) DEFAULT NULL,
  `applicant` varchar(120) DEFAULT NULL,
  `status` varchar(30) DEFAULT NULL,
  `sync_status` varchar(30) DEFAULT NULL,
  `error` varchar(1000) DEFAULT NULL,
  `detail_json` longtext,
  `business_json` longtext,
  `attempts` bigint(20) DEFAULT NULL,
  `next_attempt` datetime(3) DEFAULT NULL,
  `imported_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_feishu_native_instance` (`app_id`,`instance_code`),
  KEY `idx_feishu_approval_instances_approval_code` (`approval_code`),
  KEY `idx_feishu_approval_instances_sync_status` (`sync_status`),
  KEY `idx_feishu_approval_instances_next_attempt` (`next_attempt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_binding_codes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_binding_codes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `app_id` varchar(100) DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `code_hash` varchar(64) DEFAULT NULL,
  `expires_at` datetime(3) DEFAULT NULL,
  `used_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_feishu_binding_codes_code_hash` (`code_hash`),
  KEY `idx_feishu_binding_codes_app_id` (`app_id`),
  KEY `idx_feishu_binding_codes_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_bindings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_bindings` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `app_id` varchar(100) DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `tenant_key` varchar(100) DEFAULT NULL,
  `open_id` varchar(100) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_feishu_identity` (`app_id`,`tenant_key`,`open_id`),
  UNIQUE KEY `uk_feishu_user` (`app_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_deliveries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_deliveries` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varchar(64) DEFAULT NULL,
  `app_id` varchar(100) DEFAULT NULL,
  `binding_id` bigint(20) unsigned DEFAULT NULL,
  `kind` varchar(20) DEFAULT NULL,
  `subject_id` bigint(20) unsigned DEFAULT NULL,
  `stage` varchar(64) DEFAULT NULL,
  `title` varchar(250) DEFAULT NULL,
  `token` varchar(64) DEFAULT NULL,
  `actions` varchar(200) DEFAULT NULL,
  `fingerprint` varchar(64) DEFAULT NULL,
  `message_id` varchar(100) DEFAULT NULL,
  `uuid` varchar(40) DEFAULT NULL,
  `status` varchar(32) DEFAULT NULL,
  `error` varchar(1000) DEFAULT NULL,
  `attempts` bigint(20) DEFAULT NULL,
  `next_attempt` datetime(3) DEFAULT NULL,
  `applied_fingerprint` varchar(64) DEFAULT NULL,
  `expires_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_feishu_deliveries_token` (`token`),
  UNIQUE KEY `idx_feishu_deliveries_key` (`key`),
  KEY `idx_feishu_deliveries_binding_id` (`binding_id`),
  KEY `idx_feishu_deliveries_kind` (`kind`),
  KEY `idx_feishu_deliveries_subject_id` (`subject_id`),
  KEY `idx_feishu_deliveries_app_id` (`app_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_integrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_integrations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `enabled` tinyint(1) DEFAULT NULL,
  `app_id` varchar(100) DEFAULT NULL,
  `app_secret` text,
  `tenant_key` varchar(100) DEFAULT NULL,
  `site_url` varchar(500) DEFAULT NULL,
  `fault` tinyint(1) DEFAULT NULL,
  `asset` tinyint(1) DEFAULT NULL,
  `release` tinyint(1) DEFAULT NULL,
  `database` tinyint(1) DEFAULT NULL,
  `revision` bigint(20) unsigned DEFAULT NULL,
  `connection_state` varchar(32) DEFAULT NULL,
  `last_error` varchar(500) DEFAULT NULL,
  `lease_owner` varchar(64) DEFAULT NULL,
  `lease_until` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `native_approval_only` tinyint(1) DEFAULT NULL,
  `user_sync_enabled` tinyint(1) DEFAULT NULL,
  `user_sync_role_id` bigint(20) unsigned DEFAULT NULL,
  `user_sync_account` varchar(32) DEFAULT 'email',
  `user_sync_interval` bigint(20) DEFAULT '30',
  `user_sync_last_at` datetime(3) DEFAULT NULL,
  `user_sync_last_error` varchar(1000) DEFAULT NULL,
  `user_sync_total` bigint(20) DEFAULT NULL,
  `user_sync_created` bigint(20) DEFAULT NULL,
  `user_sync_updated` bigint(20) DEFAULT NULL,
  `user_sync_disabled` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_feishu_integrations_user_sync_role_id` (`user_sync_role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `feishu_user_syncs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feishu_user_syncs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `app_id` varchar(100) DEFAULT NULL,
  `external_user_id` varchar(100) DEFAULT NULL,
  `open_id` varchar(100) DEFAULT NULL,
  `user_id` bigint(20) unsigned NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT '1',
  `last_seen_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_feishu_sync_identity` (`app_id`,`external_user_id`),
  KEY `idx_feishu_user_syncs_active` (`active`),
  KEY `idx_feishu_user_syncs_last_seen_at` (`last_seen_at`),
  KEY `idx_feishu_user_syncs_app_id` (`app_id`),
  KEY `idx_feishu_user_syncs_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `file_operation_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `file_operation_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `trace_id` varchar(64) NOT NULL,
  `account` varchar(120) NOT NULL,
  `client_ip` varchar(64) NOT NULL,
  `operation` varchar(32) NOT NULL,
  `asset_id` bigint(20) unsigned DEFAULT NULL,
  `asset_hostname` varchar(120) NOT NULL,
  `asset_ip` varchar(64) NOT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `credential_name` varchar(120) DEFAULT NULL,
  `path` varchar(500) NOT NULL,
  `target_path` varchar(500) DEFAULT NULL,
  `file_type` varchar(32) NOT NULL,
  `size` bigint(20) DEFAULT NULL,
  `status` varchar(32) NOT NULL,
  `error_message` varchar(500) DEFAULT NULL,
  `started_at` varchar(32) NOT NULL,
  `ended_at` varchar(32) DEFAULT NULL,
  `duration_sec` bigint(20) DEFAULT NULL,
  `replay_stream` longtext,
  `session_id` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_file_operation_logs_trace_id` (`trace_id`),
  KEY `idx_file_operation_logs_credential_id` (`credential_id`),
  KEY `idx_file_operation_logs_session_id` (`session_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `host_credentials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `host_credentials` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `username` varchar(120) NOT NULL,
  `auth_mode` varchar(20) NOT NULL DEFAULT 'password',
  `password` varchar(500) DEFAULT NULL,
  `private_key` text,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_host_credentials_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inspection_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inspection_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `run_id` bigint(20) unsigned DEFAULT NULL,
  `host_type` varchar(20) DEFAULT NULL,
  `asset_id` bigint(20) unsigned DEFAULT NULL,
  `name` varchar(160) DEFAULT NULL,
  `ip` varchar(100) DEFAULT NULL,
  `status` varchar(30) DEFAULT NULL,
  `checks` text,
  `checked_at` datetime(3) DEFAULT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_inspection_target` (`run_id`,`host_type`,`asset_id`),
  CONSTRAINT `fk_inspection_runs_items` FOREIGN KEY (`run_id`) REFERENCES `inspection_runs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inspection_plans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inspection_plans` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `owner_id` bigint(20) unsigned NOT NULL,
  `config` text,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inspection_plans_owner_id` (`owner_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inspection_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inspection_runs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `plan_id` bigint(20) unsigned NOT NULL,
  `owner_id` bigint(20) unsigned NOT NULL,
  `config` text,
  `trigger` varchar(20) DEFAULT NULL,
  `schedule_key` varchar(100) NOT NULL,
  `status` varchar(30) DEFAULT NULL,
  `total` bigint(20) DEFAULT NULL,
  `completed` bigint(20) DEFAULT NULL,
  `error` text,
  `lease_token` varchar(100) DEFAULT NULL,
  `lease_until` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `finished_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_inspection_runs_schedule_key` (`schedule_key`),
  KEY `idx_inspection_runs_plan_id` (`plan_id`),
  KEY `idx_inspection_runs_owner_id` (`owner_id`),
  KEY `idx_inspection_runs_status` (`status`),
  KEY `idx_inspection_runs_lease_until` (`lease_until`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_approval_flows`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_approval_flows` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `kind` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `enabled` tinyint(1) DEFAULT NULL,
  `steps_json` longtext,
  `version` bigint(20) unsigned DEFAULT NULL,
  `updated_by` varchar(120) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_inventory_approval_flows_kind` (`kind`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_assets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_assets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(100) NOT NULL,
  `name` varchar(180) NOT NULL,
  `category_id` bigint(20) unsigned NOT NULL,
  `brand` varchar(100) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `serial_number` varchar(160) DEFAULT NULL,
  `tags` varchar(500) DEFAULT NULL,
  `company` varchar(120) DEFAULT NULL,
  `department` varchar(120) DEFAULT NULL,
  `project` varchar(120) DEFAULT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `assignee` varchar(120) DEFAULT NULL,
  `location` varchar(200) DEFAULT NULL,
  `status` varchar(30) NOT NULL,
  `supplier` varchar(180) DEFAULT NULL,
  `purchase_date` varchar(10) DEFAULT NULL,
  `purchase_amount` decimal(20,2) NOT NULL DEFAULT '0.00',
  `currency` varchar(10) NOT NULL DEFAULT 'CNY',
  `contract_no` varchar(160) DEFAULT NULL,
  `warranty_until` varchar(10) DEFAULT NULL,
  `expires_at` varchar(10) DEFAULT NULL,
  `note` varchar(2000) DEFAULT NULL,
  `version` bigint(20) unsigned NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `applicant` varchar(120) DEFAULT NULL,
  `source_work_order_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_inventory_assets_code` (`code`),
  UNIQUE KEY `idx_inventory_assets_source_work_order_id` (`source_work_order_id`),
  KEY `idx_inventory_assets_expires_at` (`expires_at`),
  KEY `idx_inventory_assets_category_id` (`category_id`),
  KEY `idx_inventory_assets_serial_number` (`serial_number`),
  KEY `idx_inventory_assets_department` (`department`),
  KEY `idx_inventory_assets_location` (`location`),
  KEY `idx_inventory_assets_status` (`status`),
  KEY `idx_inventory_assets_warranty_until` (`warranty_until`),
  KEY `idx_inventory_assets_applicant` (`applicant`),
  CONSTRAINT `fk_inventory_assets_category` FOREIGN KEY (`category_id`) REFERENCES `inventory_categories` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(60) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(500) DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL,
  `builtin` tinyint(1) NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_inventory_categories_code` (`code`),
  UNIQUE KEY `idx_inventory_categories_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_changes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_changes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `asset_id` bigint(20) unsigned NOT NULL,
  `code` varchar(100) DEFAULT NULL,
  `name` varchar(180) DEFAULT NULL,
  `action` varchar(60) DEFAULT NULL,
  `before` longtext,
  `after` longtext,
  `note` varchar(2000) DEFAULT NULL,
  `actor` varchar(120) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inventory_changes_asset_id` (`asset_id`),
  KEY `idx_inventory_changes_code` (`code`),
  KEY `idx_inventory_changes_action` (`action`),
  KEY `idx_inventory_changes_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_copy_notices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_copy_notices` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `request_id` bigint(20) unsigned NOT NULL,
  `step_index` bigint(20) NOT NULL,
  `account` varchar(120) NOT NULL,
  `node_name` varchar(80) DEFAULT NULL,
  `read_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_inventory_copy` (`request_id`,`step_index`,`account`),
  KEY `idx_inventory_copy_notices_request_id` (`request_id`),
  KEY `idx_inventory_copy_notices_account` (`account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_relations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_relations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `asset_id` bigint(20) unsigned NOT NULL,
  `target_type` varchar(40) NOT NULL,
  `target_id` bigint(20) unsigned NOT NULL,
  `relation` varchar(40) NOT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_inventory_relation` (`asset_id`,`target_type`,`target_id`,`relation`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_requests` (
  `purchased_by` varchar(120) DEFAULT NULL,
  `received_by` varchar(120) DEFAULT NULL,
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `work_order_id` bigint(20) unsigned NOT NULL,
  `kind` varchar(20) NOT NULL,
  `status` varchar(30) NOT NULL,
  `applicant` varchar(120) DEFAULT NULL,
  `approver` varchar(120) DEFAULT NULL,
  `asset_id` bigint(20) unsigned DEFAULT NULL,
  `name` varchar(180) DEFAULT NULL,
  `payload_json` longtext,
  `purchase_json` longtext,
  `reason` varchar(2000) DEFAULT NULL,
  `decision_note` varchar(1000) DEFAULT NULL,
  `approved_at` datetime(3) DEFAULT NULL,
  `completed_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `retired_by` varchar(120) DEFAULT NULL,
  `approval_snapshot_json` longtext,
  `current_approvers_json` longtext,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_inventory_requests_work_order_id` (`work_order_id`),
  KEY `idx_inventory_requests_status` (`status`),
  KEY `idx_inventory_requests_applicant` (`applicant`),
  KEY `idx_inventory_requests_approver` (`approver`),
  KEY `idx_inventory_requests_asset_id` (`asset_id`),
  KEY `idx_inventory_requests_kind` (`kind`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_stocktake_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_stocktake_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `task_id` bigint(20) unsigned NOT NULL,
  `asset_id` bigint(20) unsigned DEFAULT NULL,
  `code` varchar(100) NOT NULL,
  `name` varchar(180) NOT NULL,
  `expected_location` varchar(200) DEFAULT NULL,
  `expected_assignee` varchar(120) DEFAULT NULL,
  `expected_status` varchar(30) DEFAULT NULL,
  `actual_location` varchar(200) DEFAULT NULL,
  `actual_assignee` varchar(120) DEFAULT NULL,
  `actual_status` varchar(30) DEFAULT NULL,
  `result` varchar(30) NOT NULL,
  `note` varchar(2000) DEFAULT NULL,
  `checked_by` varchar(120) DEFAULT NULL,
  `checked_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_stocktake_code` (`task_id`,`code`),
  KEY `idx_inventory_stocktake_items_asset_id` (`asset_id`),
  KEY `idx_inventory_stocktake_items_result` (`result`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `inventory_stocktakes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_stocktakes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(180) NOT NULL,
  `category_id` bigint(20) unsigned DEFAULT NULL,
  `location` varchar(200) DEFAULT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `status` varchar(30) NOT NULL,
  `note` varchar(2000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `completed_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inventory_stocktakes_category_id` (`category_id`),
  KEY `idx_inventory_stocktakes_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `kube_certificate_renewal_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kube_certificate_renewal_runs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `cluster_id` bigint(20) unsigned NOT NULL,
  `user_id` bigint(20) unsigned NOT NULL,
  `revision` varchar(64) NOT NULL,
  `status` varchar(24) NOT NULL,
  `message` varchar(512) DEFAULT NULL,
  `nodes_json` longtext,
  `window_ends_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_kube_renewal_actor` (`cluster_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `kube_clusters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kube_clusters` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `description` varchar(500) DEFAULT NULL,
  `credential` longtext NOT NULL,
  `version` varchar(120) DEFAULT NULL,
  `status` varchar(40) NOT NULL DEFAULT 'unknown',
  `node_count` bigint(20) DEFAULT NULL,
  `ready_nodes` bigint(20) DEFAULT NULL,
  `master_nodes` bigint(20) DEFAULT NULL,
  `worker_nodes` bigint(20) DEFAULT NULL,
  `last_sync_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_kube_clusters_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `kube_install_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kube_install_runs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `endpoint` varchar(300) NOT NULL,
  `status` varchar(24) NOT NULL,
  `message` varchar(1000) DEFAULT NULL,
  `nodes_json` longtext,
  `cluster_id` bigint(20) unsigned DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_install_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `log_clusters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `log_clusters` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `type` varchar(40) NOT NULL,
  `endpoint` varchar(500) NOT NULL,
  `index_pattern` varchar(255) DEFAULT NULL,
  `username` varchar(120) DEFAULT NULL,
  `password` longtext,
  `description` varchar(500) DEFAULT NULL,
  `status` varchar(40) NOT NULL DEFAULT '未检测',
  `last_error` varchar(500) DEFAULT NULL,
  `last_checked_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `insecure_skip_tls_verify` tinyint(1) NOT NULL DEFAULT '0',
  `ca_certificate` longtext,
  `tls_server_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_log_clusters_type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `log_data_views`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `log_data_views` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `cluster_id` bigint(20) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `index_pattern` varchar(500) NOT NULL,
  `time_field` varchar(120) NOT NULL DEFAULT '@timestamp',
  `description` varchar(500) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_log_data_views_cluster_id` (`cluster_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `login_captcha_challenges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `login_captcha_challenges` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `captcha_id` varchar(64) NOT NULL,
  `code` varchar(16) NOT NULL,
  `expires_at` datetime(3) NOT NULL,
  `used` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `click_targets_json` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_login_captcha_challenges_captcha_id` (`captcha_id`),
  KEY `idx_login_captcha_challenges_expires_at` (`expires_at`),
  KEY `idx_login_captcha_challenges_used` (`used`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `login_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `login_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `account` varchar(120) NOT NULL,
  `ip` varchar(64) NOT NULL,
  `location` varchar(255) NOT NULL,
  `browser` varchar(120) NOT NULL,
  `os` varchar(120) NOT NULL,
  `status` varchar(16) NOT NULL,
  `message` varchar(255) NOT NULL,
  `visited_at` varchar(32) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `menus`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `menus` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(120) NOT NULL,
  `path` varchar(255) NOT NULL,
  `icon` varchar(80) DEFAULT NULL,
  `is_menu` tinyint(1) NOT NULL DEFAULT '1',
  `level` bigint(20) NOT NULL DEFAULT '1',
  `sort_order` bigint(20) NOT NULL DEFAULT '1',
  `parent_id` bigint(20) unsigned DEFAULT NULL,
  `permission_code` varchar(120) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_menus_parent_id` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `monitor_alert_states`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `monitor_alert_states` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varchar(64) NOT NULL,
  `history_id` bigint(20) unsigned DEFAULT NULL,
  `first_bad_at` datetime(3) DEFAULT NULL,
  `last_attempt_at` datetime(3) DEFAULT NULL,
  `recovery_pending` tinyint(1) DEFAULT NULL,
  `lease_owner` varchar(64) DEFAULT NULL,
  `lease_until` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_monitor_alert_states_key` (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `notification_configs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `notification_configs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `channel_type` varchar(40) NOT NULL,
  `display_name` varchar(80) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT '0',
  `endpoint` varchar(500) DEFAULT NULL,
  `account` varchar(255) DEFAULT NULL,
  `secret` text,
  `sender` varchar(255) DEFAULT NULL,
  `recipients` varchar(1000) DEFAULT NULL,
  `signature` varchar(255) DEFAULT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `sort_order` bigint(20) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `custom_keyword` varchar(500) DEFAULT NULL,
  `ip_whitelist` varchar(1000) DEFAULT NULL,
  `signature_enabled` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_notification_configs_channel_type` (`channel_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `notification_templates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `notification_templates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(160) NOT NULL,
  `scene_code` varchar(80) NOT NULL,
  `channel_type` varchar(40) NOT NULL,
  `notification_config_id` bigint(20) unsigned NOT NULL,
  `render_mode` varchar(40) NOT NULL,
  `recipient_mode` varchar(40) NOT NULL DEFAULT 'default',
  `title_template` text,
  `body_template` text,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `note` varchar(1000) DEFAULT NULL,
  `sort_order` bigint(20) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_notification_templates_scene_code` (`scene_code`),
  KEY `idx_notification_templates_channel_type` (`channel_type`),
  KEY `idx_notification_templates_notification_config_id` (`notification_config_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `operation_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `operation_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `account` varchar(120) NOT NULL,
  `method` varchar(16) NOT NULL,
  `ip` varchar(64) NOT NULL,
  `request_url` varchar(255) NOT NULL,
  `description` varchar(255) NOT NULL,
  `operated_at` varchar(32) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ops_agent_runtime_states`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ops_agent_runtime_states` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `agent_key` varchar(64) NOT NULL,
  `agent_name` varchar(120) NOT NULL,
  `host_type` varchar(20) NOT NULL,
  `asset_id` bigint(20) unsigned NOT NULL,
  `hostname` varchar(120) NOT NULL,
  `host_ip` varchar(64) NOT NULL,
  `platform` varchar(20) NOT NULL,
  `version` varchar(40) NOT NULL,
  `status` varchar(30) NOT NULL,
  `install_path` varchar(255) NOT NULL,
  `port` bigint(20) NOT NULL,
  `p_id` bigint(20) DEFAULT NULL,
  `last_heartbeat` datetime(3) DEFAULT NULL,
  `health_status` varchar(20) NOT NULL DEFAULT 'unknown',
  `install_progress` bigint(20) NOT NULL DEFAULT '0',
  `error_message` varchar(500) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `metrics_mode` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_agent_runtime_host` (`agent_key`,`host_type`,`asset_id`),
  KEY `idx_ops_agent_runtime_states_host_ip` (`host_ip`),
  KEY `idx_ops_agent_runtime_states_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ops_tool_deployment_states`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ops_tool_deployment_states` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `tool_key` varchar(64) NOT NULL,
  `tool_name` varchar(120) NOT NULL,
  `version` varchar(80) NOT NULL,
  `host_type` varchar(20) NOT NULL,
  `asset_id` bigint(20) unsigned NOT NULL,
  `hostname` varchar(120) NOT NULL,
  `host_ip` varchar(64) NOT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  `platform` varchar(20) NOT NULL,
  `deployment_type` varchar(40) NOT NULL,
  `install_path` varchar(255) NOT NULL,
  `data_path` varchar(255) DEFAULT NULL,
  `service_url` varchar(255) DEFAULT NULL,
  `port` bigint(20) DEFAULT NULL,
  `status` varchar(30) NOT NULL,
  `last_output` text,
  `error_message` varchar(500) DEFAULT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `operator_id` bigint(20) unsigned DEFAULT NULL,
  `deployed_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ops_tool_deployment_states_host_type` (`host_type`),
  KEY `idx_ops_tool_deployment_states_project_group` (`project_group`),
  KEY `idx_ops_tool_deployment_states_credential_id` (`credential_id`),
  KEY `idx_ops_tool_deployment_states_deployed_at` (`deployed_at`),
  KEY `idx_ops_tool_deployment_states_tool_key` (`tool_key`),
  KEY `idx_ops_tool_deployment_states_asset_id` (`asset_id`),
  KEY `idx_ops_tool_deployment_states_host_ip` (`host_ip`),
  KEY `idx_ops_tool_deployment_states_install_path` (`install_path`),
  KEY `idx_ops_tool_deployment_states_status` (`status`),
  KEY `idx_ops_tool_deployment_states_operator_id` (`operator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `permission_actions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `permission_actions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `module_id` bigint(20) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `code` varchar(120) NOT NULL,
  `api_path` varchar(255) NOT NULL,
  `method` varchar(16) NOT NULL,
  `front_menu` varchar(120) NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_permission_actions_code` (`code`),
  KEY `idx_permission_actions_module_id` (`module_id`),
  CONSTRAINT `fk_permission_modules_actions` FOREIGN KEY (`module_id`) REFERENCES `permission_modules` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `permission_modules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `permission_modules` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `code` varchar(120) NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_permission_modules_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `physical_hosts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `physical_hosts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `hostname` varchar(120) NOT NULL,
  `ip` varchar(64) NOT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `type` varchar(40) NOT NULL,
  `status` varchar(40) NOT NULL,
  `environment` varchar(40) NOT NULL,
  `company` varchar(120) DEFAULT NULL,
  `department` varchar(120) DEFAULT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `location` varchar(120) DEFAULT NULL,
  `cpu_cores` bigint(20) DEFAULT NULL,
  `memory_gb` bigint(20) DEFAULT NULL,
  `storage_gb` bigint(20) DEFAULT NULL,
  `operating_system` varchar(120) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `machine_type` varchar(20) NOT NULL DEFAULT 'linux',
  `agent_status` varchar(20) NOT NULL DEFAULT '未部署',
  `bandwidth_mbps` double NOT NULL DEFAULT '0',
  `name` varchar(120) NOT NULL DEFAULT '',
  `ssh_port` bigint(20) NOT NULL DEFAULT '22',
  `public_ips` text,
  `private_ips` text,
  `network_observed_at` datetime(3) DEFAULT NULL,
  `primary_public_ipv4` varchar(45) DEFAULT NULL,
  `primary_private_ipv4` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_physical_hosts_credential_id` (`credential_id`),
  KEY `idx_physical_hosts_agent_status` (`agent_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `release_alb_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `release_alb_locks` (
  `resource` varchar(191) NOT NULL,
  `release_id` bigint(20) unsigned DEFAULT NULL,
  `snapshot` longtext,
  `created_at` datetime(3) DEFAULT NULL,
  `wait_batch` varchar(1) DEFAULT NULL,
  `wait_until` datetime(3) DEFAULT NULL,
  `wait_step_id` bigint(20) unsigned DEFAULT NULL,
  `pre_deploy_batch` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`resource`),
  KEY `idx_release_alb_locks_release_id` (`release_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `release_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `release_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `release_id` bigint(20) unsigned NOT NULL,
  `category` varchar(30) NOT NULL,
  `level` varchar(20) NOT NULL,
  `stage` varchar(80) DEFAULT NULL,
  `message` text NOT NULL,
  `operator_account` varchar(120) DEFAULT NULL,
  `operator_name` varchar(120) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `step` varchar(100) DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  `sequence` bigint(20) DEFAULT NULL,
  `duration_ms` bigint(20) DEFAULT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  `finished_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_release_logs_release_id` (`release_id`),
  KEY `idx_release_logs_category` (`category`),
  KEY `idx_release_logs_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `release_pipeline_templates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `release_pipeline_templates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `application_type` varchar(40) DEFAULT NULL,
  `release_method` varchar(30) DEFAULT NULL,
  `steps_json` text NOT NULL,
  `enabled` tinyint(1) NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `config_json` text,
  `tags_json` text,
  `run_status` varchar(30) DEFAULT NULL,
  `run_stage` varchar(50) DEFAULT NULL,
  `trigger_info` varchar(500) DEFAULT NULL,
  `creator_account` varchar(120) DEFAULT NULL,
  `creator_name` varchar(120) DEFAULT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_release_pipeline_templates_name` (`name`),
  KEY `idx_release_pipeline_templates_release_method` (`release_method`),
  KEY `idx_release_pipeline_templates_application_type` (`application_type`),
  KEY `idx_release_pipeline_templates_run_status` (`run_status`),
  KEY `idx_release_pipeline_templates_run_stage` (`run_stage`),
  KEY `idx_release_pipeline_templates_creator_account` (`creator_account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `releases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `releases` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint(20) unsigned NOT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `pipeline_template_id` bigint(20) unsigned DEFAULT NULL,
  `work_order_id` bigint(20) unsigned DEFAULT NULL,
  `rollback_source_id` bigint(20) unsigned DEFAULT NULL,
  `title` varchar(200) NOT NULL,
  `version` varchar(120) NOT NULL,
  `previous_version` varchar(120) DEFAULT NULL,
  `image` varchar(500) DEFAULT NULL,
  `commit_hash` varchar(120) DEFAULT NULL,
  `environment` varchar(40) NOT NULL,
  `release_method` varchar(30) NOT NULL,
  `strategy` varchar(30) NOT NULL,
  `strategy_config` text,
  `pipeline_name` varchar(120) DEFAULT NULL,
  `pipeline_steps_json` text,
  `status` varchar(30) NOT NULL,
  `risk_level` varchar(20) DEFAULT NULL,
  `change_summary` text,
  `external_run_url` varchar(500) DEFAULT NULL,
  `applicant_account` varchar(120) DEFAULT NULL,
  `applicant_name` varchar(120) DEFAULT NULL,
  `approver_account` varchar(120) DEFAULT NULL,
  `approver_name` varchar(120) DEFAULT NULL,
  `approval_comment` varchar(1000) DEFAULT NULL,
  `started_at` datetime(3) DEFAULT NULL,
  `finished_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `auto_execute` tinyint(1) NOT NULL,
  `pipeline_config_json` text,
  `current_approval_stage` varchar(40) DEFAULT NULL,
  `development_owner_account` varchar(120) DEFAULT NULL,
  `development_owner_name` varchar(120) DEFAULT NULL,
  `test_owner_account` varchar(120) DEFAULT NULL,
  `test_owner_name` varchar(120) DEFAULT NULL,
  `operations_owner_account` varchar(120) DEFAULT NULL,
  `operations_owner_name` varchar(120) DEFAULT NULL,
  `security_owner_account` varchar(120) DEFAULT NULL,
  `security_owner_name` varchar(120) DEFAULT NULL,
  `argo_revision` varchar(255) DEFAULT NULL,
  `approval_mode` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_releases_version` (`version`),
  KEY `idx_releases_environment` (`environment`),
  KEY `idx_releases_release_method` (`release_method`),
  KEY `idx_releases_status` (`status`),
  KEY `idx_releases_applicant_account` (`applicant_account`),
  KEY `idx_releases_application_id` (`application_id`),
  KEY `idx_releases_current_approval_stage` (`current_approval_stage`),
  KEY `idx_releases_test_owner_account` (`test_owner_account`),
  KEY `idx_releases_development_owner_account` (`development_owner_account`),
  KEY `idx_releases_operations_owner_account` (`operations_owner_account`),
  KEY `idx_releases_security_owner_account` (`security_owner_account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `role_permission_actions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `role_permission_actions` (
  `role_id` bigint(20) unsigned NOT NULL,
  `permission_action_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`permission_action_id`),
  KEY `fk_role_permission_actions_permission_action` (`permission_action_id`),
  CONSTRAINT `fk_role_permission_actions_permission_action` FOREIGN KEY (`permission_action_id`) REFERENCES `permission_actions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_role_permission_actions_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `roles` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `display_name` varchar(120) NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `project_groups` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_roles_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `s_slautomation_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `s_slautomation_tasks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `deployment_id` bigint(20) unsigned NOT NULL,
  `name` varchar(160) NOT NULL,
  `enabled` tinyint(1) DEFAULT NULL,
  `auto_deploy_on_renewal` tinyint(1) DEFAULT NULL,
  `retry_limit` bigint(20) DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `actor` varchar(160) DEFAULT NULL,
  `last_queued_fingerprint` varchar(128) DEFAULT NULL,
  `last_queued_config_hash` varchar(64) DEFAULT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_s_slautomation_tasks_deployment_id` (`deployment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `secret_keys`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `secret_keys` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `provider` varchar(120) NOT NULL,
  `name` varchar(120) NOT NULL,
  `access_key_id` varchar(255) NOT NULL,
  `access_key_secret` text,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_secret_keys_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `shared_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `shared_options` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `category` varchar(40) NOT NULL,
  `name` varchar(120) NOT NULL,
  `sort_order` bigint(20) NOT NULL DEFAULT '1',
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `provider` varchar(120) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_shared_options_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssh_session_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssh_session_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `session_id` varchar(64) NOT NULL,
  `account` varchar(120) NOT NULL,
  `client_ip` varchar(64) NOT NULL,
  `asset_id` bigint(20) unsigned DEFAULT NULL,
  `asset_hostname` varchar(120) NOT NULL,
  `asset_ip` varchar(64) NOT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `credential_name` varchar(120) DEFAULT NULL,
  `status` varchar(32) NOT NULL,
  `error_message` varchar(500) DEFAULT NULL,
  `started_at` varchar(32) NOT NULL,
  `ended_at` varchar(32) DEFAULT NULL,
  `duration_sec` bigint(20) DEFAULT NULL,
  `replay_stream` longtext,
  `replay_file` varchar(255) DEFAULT NULL,
  `ssh_username` varchar(120) NOT NULL DEFAULT '-',
  `protocol` varchar(16) NOT NULL DEFAULT 'ssh',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_ssh_session_logs_session_id` (`session_id`),
  KEY `idx_ssh_session_logs_credential_id` (`credential_id`),
  KEY `idx_ssh_session_logs_protocol` (`protocol`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssl_certificate_applications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssl_certificate_applications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `certificate_id` bigint(20) unsigned DEFAULT NULL,
  `name` varchar(160) NOT NULL,
  `common_name` varchar(255) DEFAULT NULL,
  `domain` varchar(255) DEFAULT NULL,
  `subject_alt_names` text,
  `certificate_type` varchar(80) DEFAULT NULL,
  `cloud_provider` varchar(80) DEFAULT NULL,
  `cloud_config_id` bigint(20) unsigned DEFAULT NULL,
  `aliyun_config_id` bigint(20) unsigned DEFAULT NULL,
  `provider_order_id` varchar(160) DEFAULT NULL,
  `provider_cert_id` varchar(160) DEFAULT NULL,
  `dns_record_domain` varchar(255) DEFAULT NULL,
  `dns_record_host` varchar(255) DEFAULT NULL,
  `dns_record_type` varchar(40) DEFAULT NULL,
  `dns_record_value` varchar(1000) DEFAULT NULL,
  `dns_validate_type` varchar(40) DEFAULT NULL,
  `ca_provider` varchar(120) DEFAULT NULL,
  `algorithm` varchar(80) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `status` varchar(40) NOT NULL,
  `certificate_status` varchar(40) DEFAULT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `deleted_at` datetime(3) DEFAULT NULL,
  `provider_instance_id` varchar(160) DEFAULT NULL,
  `phone` varchar(64) DEFAULT NULL,
  `applicant` varchar(160) DEFAULT NULL,
  `processor` varchar(160) DEFAULT NULL,
  `is_renewal` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_ssl_certificate_applications_certificate_id` (`certificate_id`),
  KEY `idx_ssl_certificate_applications_provider_instance_id` (`provider_instance_id`),
  KEY `idx_ssl_certificate_applications_is_renewal` (`is_renewal`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssl_certificate_deployment_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssl_certificate_deployment_runs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `parent_id` bigint(20) unsigned DEFAULT NULL,
  `deployment_id` bigint(20) unsigned NOT NULL,
  `certificate_id` bigint(20) unsigned NOT NULL,
  `domain_id` bigint(20) unsigned DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `actor` varchar(120) DEFAULT NULL,
  `certificate_name` varchar(160) DEFAULT NULL,
  `server_name` varchar(255) DEFAULT NULL,
  `service_type` varchar(40) DEFAULT NULL,
  `target` varchar(1000) DEFAULT NULL,
  `status` varchar(30) NOT NULL,
  `trigger` varchar(40) DEFAULT NULL,
  `attempt` bigint(20) DEFAULT NULL,
  `retry_limit` bigint(20) DEFAULT NULL,
  `next_attempt_at` datetime(3) DEFAULT NULL,
  `snapshot` text,
  `config_hash` varchar(64) DEFAULT NULL,
  `certificate_fingerprint` varchar(128) DEFAULT NULL,
  `provider_certificate_id` varchar(160) DEFAULT NULL,
  `message` text,
  `started_at` datetime(3) DEFAULT NULL,
  `finished_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ssl_certificate_deployment_runs_parent_id` (`parent_id`),
  KEY `idx_ssl_certificate_deployment_runs_deployment_id` (`deployment_id`),
  KEY `idx_ssl_certificate_deployment_runs_certificate_id` (`certificate_id`),
  KEY `idx_ssl_certificate_deployment_runs_domain_id` (`domain_id`),
  KEY `idx_ssl_certificate_deployment_runs_service_type` (`service_type`),
  KEY `idx_ssl_run_due` (`status`,`next_attempt_at`),
  KEY `idx_ssl_certificate_deployment_runs_user_id` (`user_id`),
  KEY `idx_ssl_certificate_deployment_runs_server_name` (`server_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssl_certificate_deployments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssl_certificate_deployments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `certificate_id` bigint(20) unsigned NOT NULL,
  `service_type` varchar(40) NOT NULL,
  `deployment_mode` varchar(40) NOT NULL,
  `host_type` varchar(40) NOT NULL,
  `host_id` bigint(20) unsigned NOT NULL,
  `container_name` varchar(160) DEFAULT NULL,
  `certificate_path` varchar(500) NOT NULL,
  `private_key_path` varchar(500) NOT NULL,
  `config_test_cmd` varchar(500) DEFAULT NULL,
  `reload_cmd` varchar(500) DEFAULT NULL,
  `last_status` varchar(40) DEFAULT NULL,
  `last_message` text,
  `last_deployed_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `domain_id` bigint(20) unsigned DEFAULT NULL,
  `server_name` varchar(255) DEFAULT NULL,
  `cloud_account_id` bigint(20) unsigned DEFAULT NULL,
  `region` varchar(80) DEFAULT NULL,
  `load_balancer_id` varchar(160) DEFAULT NULL,
  `listener_id` varchar(160) DEFAULT NULL,
  `listener_port` bigint(20) DEFAULT NULL,
  `sni` tinyint(1) DEFAULT NULL,
  `provider_certificate_id` varchar(160) DEFAULT NULL,
  `deployed_fingerprint` varchar(128) DEFAULT NULL,
  `source_certificate_path` varchar(500) DEFAULT NULL,
  `source_private_key_path` varchar(500) DEFAULT NULL,
  `deployment_account_id` bigint(20) unsigned DEFAULT NULL,
  `panel_target_id` bigint(20) unsigned DEFAULT NULL,
  `panel_site` varchar(255) DEFAULT NULL,
  `panel_node` varchar(160) DEFAULT NULL,
  `panel_target` varchar(40) DEFAULT NULL,
  `provider_config` text,
  `provider_secret_config` text,
  `provider_config_version` varchar(64) DEFAULT NULL,
  `provider_state` text,
  `provider_account_version` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ssl_certificate_deployments_host_type` (`host_type`),
  KEY `idx_ssl_certificate_deployments_host_id` (`host_id`),
  KEY `idx_ssl_certificate_deployments_certificate_id` (`certificate_id`),
  KEY `idx_ssl_certificate_deployments_service_type` (`service_type`),
  KEY `idx_ssl_certificate_deployments_domain_id` (`domain_id`),
  KEY `idx_ssl_certificate_deployments_deployment_account_id` (`deployment_account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssl_certificate_monitors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssl_certificate_monitors` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `domain` varchar(255) NOT NULL,
  `monitor_certificate_id` bigint(20) unsigned DEFAULT NULL,
  `legacy_certificate_id` bigint(20) unsigned DEFAULT NULL,
  `issuer` varchar(255) DEFAULT NULL,
  `status` varchar(40) NOT NULL,
  `valid_to` varchar(32) DEFAULT NULL,
  `monitor_is_alive` bigint(20) DEFAULT NULL,
  `monitor_status_code` bigint(20) DEFAULT NULL,
  `monitor_response_ms` bigint(20) DEFAULT NULL,
  `monitor_checked_at` varchar(32) DEFAULT NULL,
  `monitor_error` varchar(1000) DEFAULT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `deleted_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_ssl_certificate_monitors_legacy_certificate_id` (`legacy_certificate_id`),
  KEY `idx_ssl_certificate_monitors_domain` (`domain`),
  KEY `idx_ssl_certificate_monitors_monitor_certificate_id` (`monitor_certificate_id`),
  KEY `idx_ssl_certificate_monitors_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssl_certificates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssl_certificates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(160) NOT NULL,
  `common_name` varchar(255) NOT NULL,
  `subject_alt_names` text,
  `issuer` varchar(255) DEFAULT NULL,
  `source` varchar(40) NOT NULL,
  `status` varchar(40) NOT NULL,
  `serial_number` varchar(128) DEFAULT NULL,
  `fingerprint` varchar(128) DEFAULT NULL,
  `valid_from` varchar(32) DEFAULT NULL,
  `valid_to` varchar(32) DEFAULT NULL,
  `certificate_pem` longtext NOT NULL,
  `private_key_pem` longtext,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `domain` varchar(255) DEFAULT NULL,
  `certificate_type` varchar(80) DEFAULT NULL,
  `cloud_provider` varchar(80) DEFAULT NULL,
  `cloud_config_id` bigint(20) unsigned DEFAULT NULL,
  `aliyun_config_id` bigint(20) unsigned DEFAULT NULL,
  `ca_provider` varchar(120) DEFAULT NULL,
  `algorithm` varchar(80) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `provider_order_id` varchar(160) DEFAULT NULL,
  `provider_cert_id` varchar(160) DEFAULT NULL,
  `dns_record_domain` varchar(255) DEFAULT NULL,
  `dns_record_host` varchar(255) DEFAULT NULL,
  `dns_record_type` varchar(40) DEFAULT NULL,
  `dns_record_value` varchar(1000) DEFAULT NULL,
  `dns_validate_type` varchar(40) DEFAULT NULL,
  `provider_instance_id` varchar(160) DEFAULT NULL,
  `phone` varchar(64) DEFAULT NULL,
  `monitor_is_alive` bigint(20) DEFAULT NULL,
  `monitor_status_code` bigint(20) DEFAULT NULL,
  `monitor_response_ms` bigint(20) DEFAULT NULL,
  `monitor_checked_at` varchar(32) DEFAULT NULL,
  `monitor_error` varchar(1000) DEFAULT NULL,
  `monitor_certificate_id` bigint(20) unsigned DEFAULT NULL,
  `applicant` varchar(160) DEFAULT NULL,
  `processor` varchar(160) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_ssl_certificates_name` (`name`),
  KEY `idx_ssl_certificates_provider_instance_id` (`provider_instance_id`),
  KEY `idx_ssl_certificates_monitor_certificate_id` (`monitor_certificate_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssl_deployment_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssl_deployment_accounts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(160) NOT NULL,
  `type` varchar(40) NOT NULL,
  `enabled` tinyint(1) DEFAULT NULL,
  `endpoint` varchar(500) DEFAULT NULL,
  `version` varchar(20) DEFAULT NULL,
  `username` varchar(160) DEFAULT NULL,
  `secret` text,
  `cloud_account_id` bigint(20) unsigned DEFAULT NULL,
  `host_type` varchar(40) DEFAULT NULL,
  `host_id` bigint(20) unsigned DEFAULT NULL,
  `note` varchar(1000) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `provider_config` text,
  `host_credential_id` bigint(20) unsigned DEFAULT NULL,
  `common_credential_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ssl_deployment_accounts_host_credential_id` (`host_credential_id`),
  KEY `idx_ssl_deployment_accounts_common_credential_id` (`common_credential_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ssl_renewal_policies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ssl_renewal_policies` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `certificate_id` bigint(20) unsigned NOT NULL,
  `enabled` tinyint(1) DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `actor` varchar(160) DEFAULT NULL,
  `eab_kid` text,
  `eab_hmac_key` text,
  `pending_certificate_id` bigint(20) unsigned DEFAULT NULL,
  `status` varchar(40) DEFAULT NULL,
  `message` text,
  `next_attempt_at` datetime(3) DEFAULT NULL,
  `lease_until` datetime(3) DEFAULT NULL,
  `attempts` bigint(20) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_ssl_renewal_policies_certificate_id` (`certificate_id`),
  KEY `idx_ssl_renewal_policies_next_attempt_at` (`next_attempt_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `system_licenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `system_licenses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `installation_id` varchar(100) NOT NULL,
  `token` text,
  `activated_by` varchar(120) DEFAULT NULL,
  `activated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_system_licenses_installation_id` (`installation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `system_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `system_settings` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `category` varchar(40) NOT NULL,
  `content` longtext NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_system_settings_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_login_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_login_sessions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `session_id` varchar(64) NOT NULL,
  `revoked` tinyint(1) NOT NULL DEFAULT '0',
  `expires_at` datetime(3) NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_user_login_sessions_session_id` (`session_id`),
  KEY `idx_user_login_sessions_user_id` (`user_id`),
  KEY `idx_user_login_sessions_revoked` (`revoked`),
  KEY `idx_user_login_sessions_expires_at` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_mfa_authenticators`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_mfa_authenticators` (
  `user_id` bigint(20) unsigned NOT NULL,
  `secret` text NOT NULL,
  `last_counter` bigint(20) DEFAULT NULL,
  `version` bigint(20) unsigned DEFAULT NULL,
  `recovery_hashes` text,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_mfa_challenges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_mfa_challenges` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `challenge_id` varchar(64) NOT NULL,
  `user_id` bigint(20) unsigned NOT NULL,
  `code` varchar(128) NOT NULL,
  `expires_at` datetime(3) NOT NULL,
  `used_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `method` varchar(24) DEFAULT NULL,
  `purpose` varchar(16) DEFAULT NULL,
  `secret` text,
  `credential_version` bigint(20) unsigned DEFAULT NULL,
  `password_fingerprint` varchar(64) DEFAULT NULL,
  `attempts` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_user_mfa_challenges_challenge_id` (`challenge_id`),
  KEY `idx_user_mfa_challenges_user_id` (`user_id`),
  KEY `idx_user_mfa_challenges_expires_at` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_password_histories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_password_histories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_password_histories_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_password_reset_tokens` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `token` varchar(64) NOT NULL,
  `expires_at` datetime(3) NOT NULL,
  `used_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_user_password_reset_tokens_token` (`token`),
  KEY `idx_user_password_reset_tokens_user_id` (`user_id`),
  KEY `idx_user_password_reset_tokens_expires_at` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `account` varchar(120) NOT NULL,
  `username` varchar(120) NOT NULL,
  `avatar` varchar(255) DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `department` varchar(120) DEFAULT NULL,
  `position` varchar(120) DEFAULT NULL,
  `phone` varchar(64) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  `role_id` bigint(20) unsigned NOT NULL,
  `last_login_at` varchar(32) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `last_login_ip` varchar(64) DEFAULT NULL,
  `password_updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_users_account` (`account`),
  KEY `idx_users_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `virtual_hosts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `virtual_hosts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `hostname` varchar(120) NOT NULL,
  `ip` varchar(64) NOT NULL,
  `credential_id` bigint(20) unsigned DEFAULT NULL,
  `type` varchar(40) NOT NULL,
  `status` varchar(40) NOT NULL,
  `environment` varchar(40) NOT NULL,
  `company` varchar(120) DEFAULT NULL,
  `department` varchar(120) DEFAULT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  `owner` varchar(120) DEFAULT NULL,
  `location` varchar(120) DEFAULT NULL,
  `cpu_cores` bigint(20) DEFAULT NULL,
  `memory_gb` bigint(20) DEFAULT NULL,
  `storage_gb` bigint(20) DEFAULT NULL,
  `operating_system` varchar(120) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `machine_type` varchar(20) NOT NULL DEFAULT 'linux',
  `agent_status` varchar(20) NOT NULL DEFAULT '未部署',
  `bandwidth_mbps` double NOT NULL DEFAULT '0',
  `name` varchar(120) NOT NULL DEFAULT '',
  `ssh_port` bigint(20) NOT NULL DEFAULT '22',
  `public_ips` text,
  `private_ips` text,
  `network_observed_at` datetime(3) DEFAULT NULL,
  `primary_public_ipv4` varchar(45) DEFAULT NULL,
  `primary_private_ipv4` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_virtual_hosts_credential_id` (`credential_id`),
  KEY `idx_virtual_hosts_agent_status` (`agent_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `work_order_action_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `work_order_action_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `work_order_id` bigint(20) unsigned NOT NULL,
  `action` varchar(32) NOT NULL,
  `operator_account` varchar(120) NOT NULL,
  `operator_name` varchar(120) NOT NULL,
  `detail` text NOT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_order_action_logs_work_order_id` (`work_order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `work_order_approvals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `work_order_approvals` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `kind` varchar(20) DEFAULT NULL,
  `business_id` bigint(20) unsigned DEFAULT NULL,
  `title` varchar(200) DEFAULT NULL,
  `applicant` varchar(120) DEFAULT NULL,
  `executor` varchar(120) DEFAULT NULL,
  `snapshot_json` longtext,
  `status` varchar(20) DEFAULT NULL,
  `version` bigint(20) unsigned DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_workflow_subject` (`kind`,`business_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `work_order_result_histories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `work_order_result_histories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `work_order_id` bigint(20) unsigned NOT NULL,
  `status` varchar(20) NOT NULL,
  `operator_account` varchar(120) NOT NULL,
  `operator_name` varchar(120) NOT NULL,
  `result` text,
  `work_hours` decimal(8,2) DEFAULT '0.00',
  `created_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_order_result_histories_work_order_id` (`work_order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `work_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `work_orders` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `type` varchar(80) NOT NULL,
  `priority` varchar(20) NOT NULL,
  `status` varchar(20) NOT NULL,
  `applicant_account` varchar(120) NOT NULL,
  `applicant_name` varchar(120) NOT NULL,
  `assignee_account` varchar(120) DEFAULT NULL,
  `description` text,
  `result` varchar(1000) DEFAULT NULL,
  `closed_at` varchar(32) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL,
  `company` varchar(120) DEFAULT NULL,
  `department` varchar(120) DEFAULT NULL,
  `project_group` varchar(120) DEFAULT NULL,
  `processed_at` varchar(32) DEFAULT NULL,
  `work_hours` decimal(8,2) DEFAULT '0.00',
  `asset_request_json` longtext,
  `inventory_asset_id` bigint(20) unsigned DEFAULT NULL,
  `asset_request_kind` varchar(20) DEFAULT NULL,
  `asset_target_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_orders_status` (`status`),
  KEY `idx_work_orders_applicant_account` (`applicant_account`),
  KEY `idx_work_orders_inventory_asset_id` (`inventory_asset_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

-- 保留全部角色、权限、角色授权和菜单。
INSERT INTO `permission_modules` (`id`, `name`, `code`, `created_at`, `updated_at`) VALUES (1,'权限管理','permission','2024-01-31 13:41:57.000','2026-12-04 22:26:46.161'),(2,'角色管理','role','2024-01-31 13:44:07.000','2026-12-04 22:26:46.163'),(3,'菜单管理','menu','2024-02-04 15:31:04.000','2026-12-04 22:26:46.165'),(4,'用户管理','user','2024-02-22 15:14:39.000','2026-12-04 22:26:46.166'),(5,'部门管理','department','2024-03-11 11:18:44.000','2026-12-04 22:26:46.167'),(6,'项目管理','project','2024-03-11 13:35:19.000','2026-12-04 22:26:46.169'),(7,'服务管理','server','2024-03-11 14:43:14.000','2026-12-04 22:26:46.170'),(8,'主机管理','host','2024-03-15 17:22:43.000','2026-12-04 22:26:46.182'),(9,'机房管理','idc','2024-03-26 14:21:40.000','2026-12-04 22:26:46.171'),(10,'主机分组','host-group','2024-04-02 14:55:47.000','2026-12-04 22:26:46.173'),(11,'域名管理','domain','2024-04-05 10:15:40.000','2026-12-04 22:26:46.174'),(12,'操作审计','audit','2024-04-18 10:03:12.000','2026-12-04 22:26:46.206'),(13,'基础页面','base-page','2024-01-20 09:00:00.000','2026-12-04 22:26:46.177'),(15,'公司管理','company','2026-04-25 16:35:05.493','2026-12-04 22:26:46.179'),(16,'工单系统','work-order','2026-04-25 16:35:05.498','2026-12-04 22:26:46.179'),(17,'系统设置','credential-page','2026-04-25 16:35:05.500','2026-12-04 22:26:46.195'),(18,'运维工具','ops-page','2026-04-25 16:35:05.503','2026-12-04 22:26:46.203'),(19,'组织管理','organization-page','2026-04-25 17:03:57.734','2026-12-04 22:26:46.178'),(20,'域控管理','domain-menu','2026-04-25 17:03:57.739','2026-12-04 22:26:46.184'),(21,'Kubernetes 管理','k8s-page','2026-04-26 17:30:42.476','2026-12-04 22:26:46.213'),(22,'SSL证书中心','ssl-certificate','2026-06-14 02:01:36.544','2026-12-04 22:26:46.192'),(23,'监控中心','monitor','2026-06-18 09:40:33.058','2026-12-04 22:26:46.185'),(24,'资产授权','asset-authorization','2026-07-21 13:19:01.072','2026-12-04 22:26:46.202'),(25,'日志中心','log-center','2026-07-26 19:56:12.372','2026-12-04 22:26:46.209'),(26,'发布平台','release-platform','2026-07-26 22:27:06.385','2026-12-04 22:26:46.211'),(27,'数据库管理','database-page','2026-09-07 09:33:20.159','2026-12-04 22:26:46.175'),(28,'云费用管理','cloud-billing','2026-10-12 18:59:19.630','2026-12-04 22:26:46.194'),(29,'资产台账','asset-inventory','2026-10-16 02:53:34.326','2026-12-04 22:26:46.224'),(30,'资产分类','asset-category','2026-10-16 02:53:34.330','2026-12-04 22:26:46.225'),(31,'资产关系','asset-relation','2026-10-16 02:53:34.331','2026-12-04 22:26:46.226'),(32,'生命周期','asset-lifecycle','2026-10-16 02:53:34.332','2026-12-04 22:26:46.227'),(33,'资产盘点','asset-stocktake','2026-10-16 02:53:34.334','2026-12-04 22:26:46.228'),(34,'资产申请','asset-request','2026-10-22 14:27:11.193','2026-12-04 22:26:46.223'),(35,'审批流配置','asset-approval-flow','2026-10-26 16:38:40.770','2026-12-04 22:26:46.222'),(36,'云主机自动扩容','cloud-scaling','2026-10-30 15:16:24.086','2026-12-04 22:26:46.194');
INSERT INTO `permission_actions` (`id`, `module_id`, `name`, `code`, `api_path`, `method`, `front_menu`, `created_at`, `updated_at`) VALUES (101,1,'新建权限','permission:create','permission-list','POST','权限管理','2024-01-31 14:34:29.000','2026-12-04 22:26:46.161'),(102,1,'权限列表','permission:list','permission-list','GET','权限管理','2024-01-31 14:42:54.000','2026-12-04 22:26:46.162'),(103,1,'权限详情','permission:detail','permission-detail','GET','权限管理','2024-01-31 14:43:17.000','2026-12-04 22:26:46.162'),(104,1,'权限修改','permission:update','permission-detail','PUT','权限管理','2024-01-31 14:43:38.000','2026-12-04 22:26:46.163'),(105,1,'权限删除','permission:delete','permission-detail','DELETE','权限管理','2024-01-31 14:43:54.000','2026-12-04 22:26:46.163'),(201,2,'新建角色','role:create','role-list','POST','角色管理','2024-01-31 13:44:29.000','2026-12-04 22:26:46.163'),(202,2,'角色列表','role:list','role-list','GET','角色管理','2024-01-31 13:44:52.000','2026-12-04 22:26:46.164'),(203,2,'角色详情','role:detail','role-detail','GET','角色管理','2024-01-31 13:45:16.000','2026-12-04 22:26:46.164'),(204,2,'角色修改','role:update','role-detail','PUT','角色管理','2024-01-31 13:45:35.000','2026-12-04 22:26:46.164'),(205,2,'角色删除','role:delete','role-detail','DELETE','角色管理','2024-01-31 13:45:52.000','2026-12-04 22:26:46.164'),(301,3,'新建菜单','menu:create','menu-list','POST','菜单管理','2024-02-04 15:31:18.000','2026-12-04 22:26:46.165'),(302,3,'菜单列表','menu:list','menu-list','GET','菜单管理','2024-02-04 15:31:34.000','2026-12-04 22:26:46.165'),(303,3,'菜单详情','menu:detail','menu-detail','GET','菜单管理','2024-02-04 15:31:46.000','2026-12-04 22:26:46.165'),(304,3,'菜单修改','menu:update','menu-detail','PUT','菜单管理','2024-02-04 15:31:58.000','2026-12-04 22:26:46.166'),(305,3,'菜单删除','menu:delete','menu-detail','DELETE','菜单管理','2024-02-04 15:32:10.000','2026-12-04 22:26:46.166'),(401,4,'新建用户','user:create','user-list','POST','用户管理','2024-02-22 15:14:59.000','2026-12-04 22:26:46.166'),(402,4,'用户列表','user:list','user-list','GET','用户管理','2024-02-22 15:15:11.000','2026-12-04 22:26:46.166'),(403,4,'用户修改','user:update','user-detail','PUT','用户管理','2024-02-22 15:15:21.000','2026-12-04 22:26:46.167'),(404,4,'用户删除','user:delete','user-detail','DELETE','用户管理','2024-02-22 15:15:35.000','2026-12-04 22:26:46.167'),(405,4,'重置密码','user:reset-password','user-reset-password','POST','用户管理','2024-02-22 15:15:48.000','2026-12-04 22:26:46.167'),(501,5,'新建部门','department:create','department-list','POST','部门管理','2024-03-11 11:19:02.000','2026-12-04 22:26:46.168'),(502,5,'部门列表','department:list','department-list','GET','部门管理','2024-03-11 11:19:17.000','2026-12-04 22:26:46.168'),(503,5,'部门修改','department:update','department-detail','PUT','部门管理','2024-03-11 11:19:35.000','2026-12-04 22:26:46.169'),(504,5,'部门删除','department:delete','department-detail','DELETE','部门管理','2024-03-11 11:19:49.000','2026-12-04 22:26:46.169'),(601,6,'新建项目','project:create','project-list','POST','项目管理','2024-03-11 13:35:31.000','2026-12-04 22:26:46.170'),(602,6,'项目列表','project:list','project-list','GET','项目管理','2024-03-11 13:35:46.000','2026-12-04 22:26:46.170'),(603,6,'项目修改','project:update','project-detail','PUT','项目管理','2024-03-11 13:35:58.000','2026-12-04 22:26:46.170'),(604,6,'项目删除','project:delete','project-detail','DELETE','项目管理','2024-03-11 13:36:15.000','2026-12-04 22:26:46.170'),(701,7,'服务列表','server:list','server-list','GET','服务管理','2024-03-11 14:43:32.000','2026-12-04 22:26:46.171'),(702,7,'新建服务','server:create','server-list','POST','服务管理','2024-03-11 14:43:48.000','2026-12-04 22:26:46.171'),(703,7,'服务修改','server:update','server-detail','PUT','服务管理','2024-03-11 14:43:59.000','2026-12-04 22:26:46.171'),(704,7,'服务删除','server:delete','server-detail','DELETE','服务管理','2024-03-11 14:44:17.000','2026-12-04 22:26:46.171'),(801,8,'主机管理菜单访问','host:list','host-menu','GET','主机管理','2024-03-15 17:23:04.000','2026-12-04 22:26:46.182'),(805,8,'终端连接','host:connect','host-connect','POST','主机管理','2024-03-15 17:24:06.000','2026-12-04 22:26:46.182'),(901,9,'机房列表','idc:list','idc-list','GET','机房管理','2024-03-26 14:22:52.000','2026-12-04 22:26:46.172'),(902,9,'新建机房','idc:create','idc-list','POST','机房管理','2024-03-26 14:23:08.000','2026-12-04 22:26:46.172'),(903,9,'机房修改','idc:update','idc-detail','PUT','机房管理','2024-03-26 14:23:21.000','2026-12-04 22:26:46.172'),(904,9,'机房删除','idc:delete','idc-detail','DELETE','机房管理','2024-03-26 14:23:33.000','2026-12-04 22:26:46.172'),(1001,10,'分组列表','host-group:list','host-group-list','GET','主机分组','2024-04-02 14:56:15.000','2026-12-04 22:26:46.173'),(1002,10,'新建分组','host-group:create','host-group-list','POST','主机分组','2024-04-02 14:56:29.000','2026-12-04 22:26:46.173'),(1003,10,'分组修改','host-group:update','host-group-detail','PUT','主机分组','2024-04-02 14:56:43.000','2026-12-04 22:26:46.173'),(1004,10,'分组删除','host-group:delete','host-group-detail','DELETE','主机分组','2024-04-02 14:56:58.000','2026-12-04 22:26:46.173'),(1101,11,'域名列表','domain:list','domain-list','GET','域名管理','2024-04-05 10:15:59.000','2026-12-04 22:26:46.174'),(1102,11,'新建域名','domain:create','domain-list','POST','域名管理','2024-04-05 10:16:16.000','2026-12-04 22:26:46.174'),(1103,11,'域名修改','domain:update','domain-detail','PUT','域名管理','2024-04-05 10:16:28.000','2026-12-04 22:26:46.174'),(1104,11,'域名删除','domain:delete','domain-detail','DELETE','域名管理','2024-04-05 10:16:45.000','2026-12-04 22:26:46.175'),(1201,12,'操作日志列表','operation-log:list','operation-log-list','GET','操作日志','2024-04-18 10:03:28.000','2026-12-04 22:26:46.206'),(1202,12,'删除操作日志','operation-log:delete','operation-log-delete','DELETE','操作日志','2024-04-18 10:03:47.000','2026-12-04 22:26:46.206'),(1203,12,'清空操作日志','operation-log:clear','operation-log-clear','DELETE','操作日志','2024-04-18 10:04:01.000','2026-12-04 22:26:46.207'),(1204,12,'登录日志列表','login-log:list','login-log-list','GET','登录日志','2024-04-18 10:04:16.000','2026-12-04 22:26:46.207'),(1205,12,'删除登录日志','login-log:delete','login-log-delete','DELETE','登录日志','2024-04-18 10:04:33.000','2026-12-04 22:26:46.207'),(1206,12,'清空登录日志','login-log:clear','login-log-clear','DELETE','登录日志','2024-04-18 10:04:52.000','2026-12-04 22:26:46.207'),(1301,13,'仪表盘访问','dashboard:view','dashboard','GET','仪表盘','2024-01-20 09:00:00.000','2026-12-04 22:26:46.177'),(1302,13,'应用页访问','application:view','applications','GET','应用管理','2024-01-20 09:00:00.000','2026-12-04 22:26:46.177'),(1304,15,'公司页访问','company:list','company-list','GET','公司管理','2026-04-25 16:35:05.496','2026-12-04 22:26:46.179'),(1305,16,'申请工单页访问','work-order:apply','work-order-apply','GET','工单系统','2026-04-25 16:35:05.499','2026-12-04 22:26:46.180'),(1306,16,'我的工单页访问','work-order:my','work-order-my','GET','工单系统','2026-04-25 16:35:05.499','2026-12-04 22:26:46.180'),(1307,16,'所有工单页访问','work-order:all','work-order-all','GET','工单系统','2026-04-25 16:35:05.500','2026-12-04 22:26:46.181'),(1308,17,'主机凭据页访问','host-credential:list','host-credential-list','GET','主机凭据','2026-04-25 16:35:05.501','2026-12-04 22:26:46.197'),(1309,17,'密钥凭据页访问','secret-key:list','secret-key-list','GET','密钥凭据','2026-04-25 16:35:05.501','2026-12-04 22:26:46.198'),(1310,18,'工具列表页访问','ops-tool:list','ops-tool-list','GET','工具列表','2026-04-25 16:35:05.503','2026-12-04 22:26:46.204'),(1311,18,'Agent列表页访问','ops-agent:list','ops-agent-list','GET','Agent列表','2026-04-25 16:35:05.504','2026-12-04 22:26:46.205'),(1312,19,'组织管理菜单访问','organization:list','organization-menu','GET','组织管理','2026-04-25 17:03:57.736','2026-12-04 22:26:46.178'),(1313,16,'工单系统菜单访问','work-order:list','work-order-menu','GET','工单系统','2026-04-25 17:03:57.738','2026-12-04 22:26:46.180'),(1314,20,'域控管理菜单访问','domain-menu:list','domain-menu','GET','域控管理','2026-04-25 17:03:57.740','2026-12-04 22:26:46.184'),(1315,18,'运维工具菜单访问','ops-tools:list','ops-tools-menu','GET','运维工具','2026-04-25 17:03:57.742','2026-12-04 22:26:46.203'),(1316,17,'通用凭据页访问','common-credential:list','common-credential-list','GET','通用凭据','2026-04-25 17:37:51.040','2026-12-04 22:26:46.199'),(1317,21,'Kubernetes 管理菜单访问','k8s:list','k8s-menu','GET','Kubernetes 管理','2026-04-26 17:30:42.477','2026-12-04 22:26:46.213'),(1318,21,'集群管理页访问','k8s-cluster:list','k8s-cluster-list','GET','集群管理','2026-04-26 17:30:42.478','2026-12-04 22:26:46.213'),(1319,21,'创建集群','k8s-cluster:create','k8s-cluster-create','POST','集群管理','2026-04-26 17:30:42.478','2026-12-04 22:26:46.214'),(1320,21,'更新集群','k8s-cluster:update','k8s-cluster-update','PUT','集群管理','2026-04-26 17:30:42.479','2026-12-04 22:26:46.214'),(1321,21,'删除集群','k8s-cluster:delete','k8s-cluster-delete','DELETE','集群管理','2026-04-26 17:30:42.479','2026-12-04 22:26:46.214'),(1322,21,'同步集群','k8s-cluster:sync','k8s-cluster-sync','POST','集群管理','2026-04-26 17:30:42.479','2026-12-04 22:26:46.214'),(1323,21,'节点管理页访问','k8s-node:list','k8s-node-list','GET','节点管理','2026-04-26 17:30:42.480','2026-12-04 22:26:46.216'),(1324,21,'节点运维操作','k8s-node:operate','k8s-node-operate','POST','节点管理','2026-04-26 17:30:42.480','2026-12-04 22:26:46.216'),(1325,21,'命名空间页访问','k8s-namespace:list','k8s-namespace-list','GET','命名空间','2026-04-26 17:30:42.481','2026-12-04 22:26:46.216'),(1326,21,'创建命名空间','k8s-namespace:create','k8s-namespace-create','POST','命名空间','2026-04-26 17:30:42.482','2026-12-04 22:26:46.216'),(1327,21,'更新命名空间','k8s-namespace:update','k8s-namespace-update','PUT','命名空间','2026-04-26 17:30:42.482','2026-12-04 22:26:46.216'),(1328,21,'删除命名空间','k8s-namespace:delete','k8s-namespace-delete','DELETE','命名空间','2026-04-26 17:30:42.483','2026-12-04 22:26:46.217'),(1329,21,'工作负载页访问','k8s-workload:list','k8s-workload-list','GET','工作负载','2026-04-26 17:30:42.483','2026-12-04 22:26:46.217'),(1330,21,'创建工作负载','k8s-workload:create','k8s-workload-create','POST','工作负载','2026-04-26 17:30:42.483','2026-12-04 22:26:46.218'),(1331,21,'更新工作负载','k8s-workload:update','k8s-workload-update','PUT','工作负载','2026-04-26 17:30:42.484','2026-12-04 22:26:46.218'),(1332,21,'删除工作负载','k8s-workload:delete','k8s-workload-delete','DELETE','工作负载','2026-04-26 17:30:42.484','2026-12-04 22:26:46.218'),(1333,21,'重启工作负载','k8s-workload:restart','k8s-workload-restart','POST','工作负载','2026-04-26 17:30:42.485','2026-12-04 22:26:46.218'),(1334,21,'伸缩工作负载','k8s-workload:scale','k8s-workload-scale','POST','工作负载','2026-04-26 17:30:42.485','2026-12-04 22:26:46.218'),(1335,21,'服务管理页访问','k8s-network:list','k8s-network-list','GET','服务管理','2026-04-26 17:30:42.485','2026-12-04 22:26:46.219'),(1336,21,'创建服务资源','k8s-network:create','k8s-network-create','POST','服务管理','2026-04-26 17:30:42.486','2026-12-04 22:26:46.219'),(1337,21,'更新服务资源','k8s-network:update','k8s-network-update','PUT','服务管理','2026-04-26 17:30:42.487','2026-12-04 22:26:46.219'),(1338,21,'删除服务资源','k8s-network:delete','k8s-network-delete','DELETE','服务管理','2026-04-26 17:30:42.487','2026-12-04 22:26:46.219'),(1339,21,'存储卷页访问','k8s-storage:list','k8s-storage-list','GET','存储卷','2026-04-26 17:30:42.487','2026-12-04 22:26:46.220'),(1340,21,'创建存储卷资源','k8s-storage:create','k8s-storage-create','POST','存储卷','2026-04-26 17:30:42.488','2026-12-04 22:26:46.220'),(1341,21,'更新存储卷资源','k8s-storage:update','k8s-storage-update','PUT','存储卷','2026-04-26 17:30:42.488','2026-12-04 22:26:46.220'),(1342,21,'删除存储卷资源','k8s-storage:delete','k8s-storage-delete','DELETE','存储卷','2026-04-26 17:30:42.489','2026-12-04 22:26:46.221'),(1343,21,'配置管理页访问','k8s-config:list','k8s-config-list','GET','配置管理','2026-04-26 17:30:42.489','2026-12-04 22:26:46.221'),(1344,21,'创建配置资源','k8s-config:create','k8s-config-create','POST','配置管理','2026-04-26 17:30:42.490','2026-12-04 22:26:46.221'),(1345,21,'更新配置资源','k8s-config:update','k8s-config-update','PUT','配置管理','2026-04-26 17:30:42.491','2026-12-04 22:26:46.221'),(1346,21,'删除配置资源','k8s-config:delete','k8s-config-delete','DELETE','配置管理','2026-04-26 17:30:42.492','2026-12-04 22:26:46.221'),(1347,17,'通知管理页访问','notification:list','notification-list','GET','通知管理','2026-04-30 13:53:34.558','2026-12-04 22:26:46.200'),(1348,17,'更新通知配置','notification:update','notification-update','PUT','通知管理','2026-04-30 13:53:34.559','2026-12-04 22:26:46.200'),(1349,16,'删除工单','work-order:delete','work-order-delete','DELETE','所有工单','2026-05-12 16:43:32.147','2026-12-04 22:26:46.182'),(1350,20,'域名解析页访问','domain-analysis:list','domain-analysis-list','GET','域名解析','2026-05-20 17:11:17.392','2026-12-04 22:26:46.185'),(1351,20,'创建域名解析','domain-analysis:create','domain-analysis-create','POST','域名解析','2026-05-20 17:11:17.393','2026-12-04 22:26:46.185'),(1352,20,'更新域名解析','domain-analysis:update','domain-analysis-update','PUT','域名解析','2026-05-20 17:11:17.394','2026-12-04 22:26:46.185'),(1353,20,'删除域名解析','domain-analysis:delete','domain-analysis-delete','DELETE','域名解析','2026-05-20 17:11:17.395','2026-12-04 22:26:46.185'),(1354,21,'更新集群Token','k8s-cluster:token','k8s-cluster-token','PUT','集群管理','2026-05-25 10:34:11.243','2026-12-04 22:26:46.215'),(1355,21,'安装metrics-scraper','k8s-cluster:metrics','k8s-cluster-metrics','POST','集群管理','2026-05-25 10:34:11.244','2026-12-04 22:26:46.215'),(1356,21,'存储类页访问','k8s-storage-class:list','k8s-storage-class-list','GET','存储类','2026-05-28 17:28:14.651','2026-12-04 22:26:46.219'),(1357,21,'创建存储类','k8s-storage-class:create','k8s-storage-class-create','POST','存储类','2026-05-28 17:28:14.651','2026-12-04 22:26:46.219'),(1358,21,'更新存储类','k8s-storage-class:update','k8s-storage-class-update','PUT','存储类','2026-05-28 17:28:14.651','2026-12-04 22:26:46.220'),(1359,21,'删除存储类','k8s-storage-class:delete','k8s-storage-class-delete','DELETE','存储类','2026-05-28 17:28:14.652','2026-12-04 22:26:46.220'),(1360,22,'SSL证书中心菜单访问','ssl-certificate:list','ssl-certificate-list','GET','SSL证书中心','2026-06-14 02:01:36.544','2026-12-04 22:26:46.192'),(1361,22,'证书申请','ssl-certificate:apply','ssl-certificate-apply','POST','证书申请','2026-06-14 02:01:36.545','2026-12-04 22:26:46.192'),(1362,22,'上传证书','ssl-certificate:upload','ssl-certificate-upload','POST','证书管理','2026-06-14 02:01:36.545','2026-12-04 22:26:46.193'),(1363,22,'下载证书','ssl-certificate:download','ssl-certificate-download','GET','证书管理','2026-06-14 02:01:36.546','2026-12-04 22:26:46.193'),(1364,22,'删除证书','ssl-certificate:delete','ssl-certificate-delete','DELETE','证书管理','2026-06-14 02:01:36.546','2026-12-04 22:26:46.193'),(1365,23,'监控中心菜单访问','monitor:list','monitor-menu','GET','监控中心','2026-06-18 09:40:33.059','2026-12-04 22:26:46.186'),(1367,23,'告警管理页访问','monitor:alert:list','monitor-alert-list','GET','告警管理','2026-06-18 09:40:33.060','2026-12-04 22:26:46.187'),(1368,23,'API监控页访问','monitor:api:list','monitor-api-list','GET','API监控','2026-06-18 09:40:33.061','2026-12-04 22:26:46.190'),(1369,17,'系统设置菜单访问','system-setting:list','system-setting-menu','GET','系统设置','2026-06-25 16:06:18.909','2026-12-04 22:26:46.196'),(1370,17,'基本设置页访问','system-setting:basic','system-setting-basic','GET','基本设置','2026-06-25 16:06:18.910','2026-12-04 22:26:46.196'),(1371,17,'安全设置页访问','system-setting:security','system-setting-security','GET','安全设置','2026-06-25 16:06:18.911','2026-12-04 22:26:46.197'),(1372,22,'编辑证书','ssl-certificate:update','ssl-certificate-update','PUT','证书管理','2026-06-27 23:24:49.284','2026-12-04 22:26:46.193'),(1373,23,'证书监控页访问','monitor:certificate:list','monitor-certificate-list','GET','证书监控','2026-06-28 20:27:44.616','2026-12-04 22:26:46.186'),(1374,24,'资产授权列表','asset-authorization:list','asset-authorization-list','GET','资产授权','2026-07-21 13:19:01.072','2026-12-04 22:26:46.202'),(1375,24,'新建资产授权组','asset-authorization:create','asset-authorization-create','POST','资产授权','2026-07-21 13:19:01.073','2026-12-04 22:26:46.202'),(1376,24,'更新资产授权','asset-authorization:update','asset-authorization-update','PUT','资产授权','2026-07-21 13:19:01.073','2026-12-04 22:26:46.202'),(1377,24,'删除资产授权组','asset-authorization:delete','asset-authorization-delete','DELETE','资产授权','2026-07-21 13:19:01.074','2026-12-04 22:26:46.202'),(1378,17,'修改基本设置','system-setting:basic:update','system-setting-basic-update','PUT','基本设置','2026-07-22 15:09:26.721','2026-12-04 22:26:46.196'),(1379,17,'修改安全设置','system-setting:security:update','system-setting-security-update','PUT','安全设置','2026-07-22 15:09:26.723','2026-12-04 22:26:46.197'),(1380,17,'新建主机凭据','host-credential:create','host-credential-create','POST','主机凭据','2026-07-22 15:09:26.724','2026-12-04 22:26:46.197'),(1381,17,'修改主机凭据','host-credential:update','host-credential-update','PUT','主机凭据','2026-07-22 15:09:26.724','2026-12-04 22:26:46.197'),(1382,17,'删除主机凭据','host-credential:delete','host-credential-delete','DELETE','主机凭据','2026-07-22 15:09:26.725','2026-12-04 22:26:46.198'),(1383,17,'查看主机凭据明文','host-credential:reveal','host-credential-reveal','POST','主机凭据','2026-07-22 15:09:26.725','2026-12-04 22:26:46.198'),(1384,17,'新建密钥凭据','secret-key:create','secret-key-create','POST','密钥凭据','2026-07-22 15:09:26.726','2026-12-04 22:26:46.198'),(1385,17,'修改密钥凭据','secret-key:update','secret-key-update','PUT','密钥凭据','2026-07-22 15:09:26.726','2026-12-04 22:26:46.198'),(1386,17,'删除密钥凭据','secret-key:delete','secret-key-delete','DELETE','密钥凭据','2026-07-22 15:09:26.726','2026-12-04 22:26:46.199'),(1387,17,'查看密钥凭据明文','secret-key:reveal','secret-key-reveal','POST','密钥凭据','2026-07-22 15:09:26.727','2026-12-04 22:26:46.199'),(1388,17,'新建通用凭据','common-credential:create','common-credential-create','POST','通用凭据','2026-07-22 15:09:26.727','2026-12-04 22:26:46.199'),(1389,17,'修改通用凭据','common-credential:update','common-credential-update','PUT','通用凭据','2026-07-22 15:09:26.728','2026-12-04 22:26:46.199'),(1390,17,'删除通用凭据','common-credential:delete','common-credential-delete','DELETE','通用凭据','2026-07-22 15:09:26.728','2026-12-04 22:26:46.200'),(1391,17,'查看通用凭据明文','common-credential:reveal','common-credential-reveal','POST','通用凭据','2026-07-22 15:09:26.728','2026-12-04 22:26:46.200'),(1392,17,'测试通知配置','notification:test','notification-test','POST','通知管理','2026-07-22 15:09:26.729','2026-12-04 22:26:46.201'),(1393,17,'新建通知模板','notification-template:create','notification-template-create','POST','通知管理','2026-07-22 15:09:26.730','2026-12-04 22:26:46.201'),(1394,17,'修改通知模板','notification-template:update','notification-template-update','PUT','通知管理','2026-07-22 15:09:26.730','2026-12-04 22:26:46.201'),(1395,17,'删除通知模板','notification-template:delete','notification-template-delete','DELETE','通知管理','2026-07-22 15:09:26.731','2026-12-04 22:26:46.201'),(1396,18,'安装工具','ops-tool:install','ops-tool-install','POST','工具列表','2026-07-22 15:09:26.733','2026-12-04 22:26:46.204'),(1397,18,'卸载工具','ops-tool:uninstall','ops-tool-uninstall','POST','工具列表','2026-07-22 15:09:26.733','2026-12-04 22:26:46.205'),(1398,18,'删除部署记录','ops-tool:delete','ops-tool-deployment-delete','DELETE','工具列表','2026-07-22 15:09:26.734','2026-12-04 22:26:46.205'),(1399,18,'安装Agent','ops-agent:install','ops-agent-install','POST','Agent列表','2026-07-22 15:09:26.734','2026-12-04 22:26:46.205'),(1400,18,'卸载Agent','ops-agent:uninstall','ops-agent-uninstall','POST','Agent列表','2026-07-22 15:09:26.735','2026-12-04 22:26:46.205'),(1401,18,'删除Agent记录','ops-agent:delete','ops-agent-delete','DELETE','Agent列表','2026-07-22 15:09:26.735','2026-12-04 22:26:46.206'),(1402,18,'检测Agent状态','ops-agent:check','ops-agent-check','POST','Agent列表','2026-07-22 15:09:26.735','2026-12-04 22:26:46.206'),(1403,12,'会话记录列表','ssh-session-log:list','ssh-session-log-list','GET','会话记录','2026-07-22 15:09:26.738','2026-12-04 22:26:46.207'),(1404,12,'下载会话回放','ssh-session-log:download','ssh-session-log-download','GET','会话记录','2026-07-22 15:09:26.738','2026-12-04 22:26:46.208'),(1405,12,'删除会话记录','ssh-session-log:delete','ssh-session-log-delete','DELETE','会话记录','2026-07-22 15:09:26.739','2026-12-04 22:26:46.208'),(1406,12,'清空会话记录','ssh-session-log:clear','ssh-session-log-clear','DELETE','会话记录','2026-07-22 15:09:26.739','2026-12-04 22:26:46.208'),(1407,12,'上传记录列表','file-operation-log:list','file-operation-log-list','GET','上传记录','2026-07-22 15:09:26.739','2026-12-04 22:26:46.208'),(1408,12,'下载上传回放','file-operation-log:download','file-operation-log-download','GET','上传记录','2026-07-22 15:09:26.739','2026-12-04 22:26:46.208'),(1409,12,'删除上传记录','file-operation-log:delete','file-operation-log-delete','DELETE','上传记录','2026-07-22 15:09:26.740','2026-12-04 22:26:46.208'),(1410,12,'清空上传记录','file-operation-log:clear','file-operation-log-clear','DELETE','上传记录','2026-07-22 15:09:26.740','2026-12-04 22:26:46.209'),(1411,13,'新建应用','application:create','application-create','POST','应用管理','2026-07-22 15:39:33.307','2026-12-04 22:26:46.178'),(1412,13,'修改应用','application:update','application-update','PUT','应用管理','2026-07-22 15:39:33.310','2026-12-04 22:26:46.178'),(1413,13,'删除应用','application:delete','application-delete','DELETE','应用管理','2026-07-22 15:39:33.310','2026-12-04 22:26:46.178'),(1414,23,'添加证书监控','monitor:certificate:create','monitor-certificate-create','POST','证书监控','2026-07-22 15:39:33.315','2026-12-04 22:26:46.187'),(1415,23,'检查证书监控','monitor:certificate:check','monitor-certificate-check','POST','证书监控','2026-07-22 15:39:33.316','2026-12-04 22:26:46.187'),(1416,23,'新建告警策略','monitor:alert-policy:create','monitor-alert-policy-create','POST','告警管理','2026-07-22 15:39:33.317','2026-12-04 22:26:46.188'),(1417,23,'修改告警策略','monitor:alert-policy:update','monitor-alert-policy-update','PUT','告警管理','2026-07-22 15:39:33.317','2026-12-04 22:26:46.188'),(1418,23,'删除告警策略','monitor:alert-policy:delete','monitor-alert-policy-delete','DELETE','告警管理','2026-07-22 15:39:33.317','2026-12-04 22:26:46.189'),(1419,23,'新建告警模板','monitor:alert-template:create','monitor-alert-template-create','POST','告警管理','2026-07-22 15:39:33.317','2026-12-04 22:26:46.189'),(1420,23,'修改告警模板','monitor:alert-template:update','monitor-alert-template-update','PUT','告警管理','2026-07-22 15:39:33.318','2026-12-04 22:26:46.189'),(1421,23,'删除告警模板','monitor:alert-template:delete','monitor-alert-template-delete','DELETE','告警管理','2026-07-22 15:39:33.318','2026-12-04 22:26:46.189'),(1422,23,'处理告警历史','monitor:alert-history:handle','monitor-alert-history-handle','POST','告警管理','2026-07-22 15:39:33.319','2026-12-04 22:26:46.190'),(1423,23,'删除告警历史','monitor:alert-history:delete','monitor-alert-history-delete','DELETE','告警管理','2026-07-22 15:39:33.319','2026-12-04 22:26:46.190'),(1424,23,'清空告警历史','monitor:alert-history:clear','monitor-alert-history-clear','DELETE','告警管理','2026-07-22 15:39:33.320','2026-12-04 22:26:46.190'),(1425,23,'新建API监控','monitor:api:create','monitor-api-create','POST','API监控','2026-07-22 15:39:33.321','2026-12-04 22:26:46.191'),(1426,23,'检查API监控','monitor:api:check','monitor-api-check','POST','API监控','2026-07-22 15:39:33.321','2026-12-04 22:26:46.191'),(1427,23,'删除API监控','monitor:api:delete','monitor-api-delete','DELETE','API监控','2026-07-22 15:39:33.321','2026-12-04 22:26:46.192'),(1428,22,'删除证书申请记录','ssl-certificate-application:delete','ssl-certificate-application-delete','DELETE','证书申请','2026-07-22 15:39:33.322','2026-12-04 22:26:46.192'),(1451,15,'新建公司','company:create','company-create','POST','公司管理','2026-07-24 14:12:24.472','2026-12-04 22:26:46.179'),(1452,15,'编辑公司','company:update','company-update','PUT','公司管理','2026-07-24 14:12:24.475','2026-12-04 22:26:46.179'),(1453,15,'删除公司','company:delete','company-delete','DELETE','公司管理','2026-07-24 14:12:24.476','2026-12-04 22:26:46.179'),(1454,16,'查看我的工单','work-order:my:view','work-order-my-view','GET','我的工单','2026-07-24 14:12:24.477','2026-12-04 22:26:46.180'),(1455,16,'编辑我的工单','work-order:my:update','work-order-my-update','PUT','我的工单','2026-07-24 14:12:24.479','2026-12-04 22:26:46.180'),(1456,16,'完成我的工单','work-order:my:complete','work-order-my-complete','PUT','我的工单','2026-07-24 14:12:24.483','2026-12-04 22:26:46.180'),(1457,16,'转交我的工单','work-order:my:transfer','work-order-my-transfer','PUT','我的工单','2026-07-24 14:12:24.483','2026-12-04 22:26:46.181'),(1458,16,'查看所有工单','work-order:all:view','work-order-all-view','GET','所有工单','2026-07-24 14:12:24.484','2026-12-04 22:26:46.181'),(1459,16,'转交所有工单','work-order:all:transfer','work-order-all-transfer','PUT','所有工单','2026-07-24 14:12:24.484','2026-12-04 22:26:46.181'),(1460,16,'导出所有工单','work-order:all:export','work-order-all-export','GET','所有工单','2026-07-24 14:12:24.485','2026-12-04 22:26:46.181'),(1461,8,'云主机列表','host-cloud:list','host-cloud-list','GET','云主机管理','2026-07-24 14:12:24.488','2026-12-04 22:26:46.182'),(1462,8,'新建云主机','host-cloud:create','host-cloud-create','POST','云主机管理','2026-07-24 14:12:24.488','2026-12-04 22:26:46.182'),(1463,8,'修改云主机','host-cloud:update','host-cloud-update','PUT','云主机管理','2026-07-24 14:12:24.488','2026-12-04 22:26:46.183'),(1464,8,'删除云主机','host-cloud:delete','host-cloud-delete','DELETE','云主机管理','2026-07-24 14:12:24.489','2026-12-04 22:26:46.183'),(1465,8,'物理主机列表','host-physical:list','host-physical-list','GET','物理主机管理','2026-07-24 14:12:24.489','2026-12-04 22:26:46.183'),(1466,8,'新建物理主机','host-physical:create','host-physical-create','POST','物理主机管理','2026-07-24 14:12:24.490','2026-12-04 22:26:46.183'),(1467,8,'修改物理主机','host-physical:update','host-physical-update','PUT','物理主机管理','2026-07-24 14:12:24.490','2026-12-04 22:26:46.183'),(1468,8,'删除物理主机','host-physical:delete','host-physical-delete','DELETE','物理主机管理','2026-07-24 14:12:24.490','2026-12-04 22:26:46.183'),(1469,8,'虚拟主机列表','host-virtual:list','host-virtual-list','GET','虚拟主机管理','2026-07-24 14:12:24.491','2026-12-04 22:26:46.184'),(1470,8,'新建虚拟主机','host-virtual:create','host-virtual-create','POST','虚拟主机管理','2026-07-24 14:12:24.492','2026-12-04 22:26:46.184'),(1471,8,'修改虚拟主机','host-virtual:update','host-virtual-update','PUT','虚拟主机管理','2026-07-24 14:12:24.492','2026-12-04 22:26:46.184'),(1472,8,'删除虚拟主机','host-virtual:delete','host-virtual-delete','DELETE','虚拟主机管理','2026-07-24 14:12:24.492','2026-12-04 22:26:46.184'),(1474,25,'日志查询页访问','log-search:list','log-search-list','GET','日志查询','2026-07-26 19:56:12.373','2026-12-04 22:26:46.210'),(1475,25,'日志分析页访问','log-analysis:list','log-analysis-list','GET','日志分析','2026-07-26 19:56:12.373','2026-12-04 22:26:46.210'),(1476,25,'AI故障分析页访问','log-ai-analysis:list','log-ai-analysis-list','POST','日志故障分析（AI）','2026-07-26 19:56:12.374','2026-12-04 22:26:46.210'),(1477,25,'日志告警页访问','log-alert:list','log-alert-list','GET','日志告警','2026-07-26 19:56:12.374','2026-12-04 22:26:46.210'),(1478,25,'日志报表页访问','log-report:list','log-report-list','GET','日志报表','2026-07-26 19:56:12.374','2026-12-04 22:26:46.211'),(1479,25,'日志配置页访问','log-config:list','log-config-list','GET','日志配置','2026-07-26 19:56:12.375','2026-12-04 22:26:46.211'),(1480,25,'更新日志配置','log-config:update','log-config-update','PUT','日志配置','2026-07-26 19:56:12.375','2026-12-04 22:26:46.211'),(1481,26,'发布平台菜单访问','release:list','release-list','GET','发布中心','2026-07-26 22:27:06.385','2026-12-04 22:26:46.211'),(1482,26,'创建发布','release:create','release-create','POST','发布中心','2026-07-26 22:27:06.386','2026-12-04 22:26:46.211'),(1483,26,'执行发布','release:execute','release-execute','POST','发布中心','2026-07-26 22:27:06.386','2026-12-04 22:26:46.212'),(1484,26,'发布审批页访问','release-approval:list','release-approval-list','GET','发布审批','2026-07-26 22:27:06.386','2026-12-04 22:26:46.212'),(1485,26,'审批发布','release-approval:approve','release-approval-approve','POST','发布审批','2026-07-26 22:27:06.387','2026-12-04 22:26:46.212'),(1486,26,'发布记录页访问','release-record:list','release-record-list','GET','发布记录','2026-07-26 22:27:06.387','2026-12-04 22:26:46.212'),(1487,26,'回滚中心页访问','release-rollback:list','release-rollback-list','GET','回滚中心','2026-07-26 22:27:06.387','2026-12-04 22:26:46.212'),(1488,26,'执行回滚','release-rollback:execute','release-rollback-execute','POST','回滚中心','2026-07-26 22:27:06.388','2026-12-04 22:26:46.212'),(1489,26,'流水线模板查看','release-template:list','release-template-list','GET','发布中心','2026-07-26 22:27:06.388','2026-12-04 22:26:46.213'),(1490,26,'流水线模板管理','release-template:manage','release-template-manage','POST','发布中心','2026-07-26 22:27:06.388','2026-12-04 22:26:46.213'),(1491,25,'日志集群列表','log-management:list','log-cluster-list','GET','日志管理','2026-08-26 08:50:23.661','2026-12-04 22:26:46.209'),(1492,25,'创建日志集群','log-management:create','log-cluster-create','POST','日志管理','2026-08-26 08:50:23.662','2026-12-04 22:26:46.209'),(1493,25,'修改日志集群','log-management:update','log-cluster-update','PUT','日志管理','2026-08-26 08:50:23.663','2026-12-04 22:26:46.209'),(1494,25,'删除日志集群','log-management:delete','log-cluster-delete','DELETE','日志管理','2026-08-26 08:50:23.663','2026-12-04 22:26:46.209'),(1495,25,'测试日志集群','log-management:test','log-cluster-test','POST','日志管理','2026-08-26 08:50:23.663','2026-12-04 22:26:46.210'),(1496,23,'编辑API监控','monitor:api:update','monitor-api-update','PUT','API监控','2026-09-05 16:46:09.482','2026-12-04 22:26:46.191'),(1497,27,'数据库管理菜单访问','database:list','database-menu','GET','数据库管理','2026-09-07 09:33:20.159','2026-12-04 22:26:46.175'),(1498,27,'数据库资产页访问','database-asset:list','database-asset-list','GET','数据库资产','2026-09-07 09:33:20.160','2026-12-04 22:26:46.175'),(1499,27,'SQL查询页访问','database-query:list','database-query-list','GET','SQL查询','2026-09-07 09:33:20.160','2026-12-04 22:26:46.176'),(1500,27,'SQL审核页访问','database-audit:list','database-audit-list','GET','SQL审核','2026-09-07 09:33:20.161','2026-12-04 22:26:46.176'),(1501,27,'慢日志分析页访问','database-slow-log:list','database-slow-log-list','GET','慢日志分析','2026-09-07 09:33:20.161','2026-12-04 22:26:46.177'),(1502,27,'新建数据库资产','database-asset:create','database-asset-list','POST','数据库资产','2026-09-07 19:54:03.612','2026-12-04 22:26:46.175'),(1503,27,'修改数据库资产','database-asset:update','database-asset-detail','PUT','数据库资产','2026-09-07 19:54:03.613','2026-12-04 22:26:46.175'),(1504,27,'删除数据库资产','database-asset:delete','database-asset-detail','DELETE','数据库资产','2026-09-07 19:54:03.614','2026-12-04 22:26:46.176'),(1505,27,'创建SQL查询记录','database-query:create','database-query-list','POST','SQL查询','2026-09-07 19:54:03.615','2026-12-04 22:26:46.176'),(1506,27,'创建SQL审核工单','database-audit:create','database-audit-list','POST','SQL审核','2026-09-07 19:54:03.616','2026-12-04 22:26:46.177'),(1507,27,'创建慢日志任务','database-slow-log:create','database-slow-log-list','POST','慢日志分析','2026-09-07 19:54:03.617','2026-12-04 22:26:46.177'),(1508,27,'查看全部SQL审核工单','database-audit:list-all','database-audit-all','GET','SQL审核','2026-09-11 17:07:46.110','2026-12-04 22:26:46.176'),(1509,17,'查看系统授权','system-license:view','system-license','GET','授权管理','2026-09-15 11:18:42.503','2026-12-04 22:26:46.195'),(1510,17,'激活系统授权','system-license:activate','system-license-activate','POST','授权管理','2026-09-15 11:18:42.504','2026-12-04 22:26:46.196'),(1511,18,'查看巡检','inspection:list','inspection-list','GET','运维自动化巡检','2026-09-15 16:30:44.585','2026-12-04 22:26:46.204'),(1512,18,'管理巡检计划','inspection:manage','inspection-plan','POST','运维自动化巡检','2026-09-15 16:30:44.585','2026-12-04 22:26:46.204'),(1513,18,'执行巡检','inspection:execute','inspection-run','POST','运维自动化巡检','2026-09-15 16:30:44.586','2026-12-04 22:26:46.204'),(1514,18,'导出巡检报告','inspection:export','inspection-report','GET','运维自动化巡检','2026-09-15 16:30:44.586','2026-12-04 22:26:46.204'),(1515,17,'新建通知配置','notification:create','notification-create','POST','通知管理','2026-09-22 09:04:22.503','2026-12-04 22:26:46.200'),(1516,23,'Nginx监控页访问','monitor:nginx:list','monitor-nginx-list','GET','Nginx监控','2026-09-24 13:48:48.354','2026-12-04 22:26:46.186'),(1517,23,'Linux监控页访问','monitor:linux:list','monitor-linux-list','GET','Linux监控','2026-09-28 08:47:19.619','2026-12-04 22:26:46.186'),(1518,22,'部署证书','ssl-certificate:deploy','ssl-certificate-deploy','POST','证书管理','2026-10-09 19:31:37.218','2026-12-04 22:26:46.193'),(1519,28,'查看云费用','cloud-billing:list','cloud-billing-overview','GET','云费用管理','2026-10-12 18:59:19.630','2026-12-04 22:26:46.194'),(1520,28,'同步云账单','cloud-billing:sync','cloud-billing-sync','POST','云费用管理','2026-10-12 18:59:19.630','2026-12-04 22:26:46.195'),(1521,29,'资产总览','asset-inventory:overview','/asset-inventory/ledger','*','资产台账','2026-10-16 02:53:34.327','2026-12-04 22:26:46.224'),(1522,29,'查看','asset-inventory:list','/asset-inventory/ledger','*','资产台账','2026-10-16 02:53:34.328','2026-12-04 22:26:46.224'),(1523,29,'新增 / 执行','asset-inventory:create','/asset-inventory/ledger','*','资产台账','2026-10-16 02:53:34.328','2026-12-04 22:26:46.224'),(1524,29,'修改','asset-inventory:update','/asset-inventory/ledger','*','资产台账','2026-10-16 02:53:34.329','2026-12-04 22:26:46.225'),(1525,29,'删除','asset-inventory:delete','/asset-inventory/ledger','*','资产台账','2026-10-16 02:53:34.329','2026-12-04 22:26:46.225'),(1526,29,'Excel 导入','asset-inventory:import','/asset-inventory/ledger','*','资产台账','2026-10-16 02:53:34.329','2026-12-04 22:26:46.225'),(1527,29,'Excel 导出','asset-inventory:export','/asset-inventory/ledger','*','资产台账','2026-10-16 02:53:34.330','2026-12-04 22:26:46.225'),(1528,30,'查看','asset-category:list','/asset-inventory/categories','*','资产分类','2026-10-16 02:53:34.330','2026-12-04 22:26:46.226'),(1529,30,'新增 / 执行','asset-category:create','/asset-inventory/categories','*','资产分类','2026-10-16 02:53:34.331','2026-12-04 22:26:46.226'),(1530,30,'修改','asset-category:update','/asset-inventory/categories','*','资产分类','2026-10-16 02:53:34.331','2026-12-04 22:26:46.226'),(1531,30,'删除','asset-category:delete','/asset-inventory/categories','*','资产分类','2026-10-16 02:53:34.331','2026-12-04 22:26:46.226'),(1532,31,'查看','asset-relation:list','/asset-inventory/relations','*','资产关系','2026-10-16 02:53:34.332','2026-12-04 22:26:46.226'),(1533,31,'新增 / 执行','asset-relation:create','/asset-inventory/relations','*','资产关系','2026-10-16 02:53:34.332','2026-12-04 22:26:46.227'),(1534,31,'删除','asset-relation:delete','/asset-inventory/relations','*','资产关系','2026-10-16 02:53:34.332','2026-12-04 22:26:46.227'),(1535,32,'查看','asset-lifecycle:list','/asset-inventory/lifecycle','*','生命周期','2026-10-16 02:53:34.333','2026-12-04 22:26:46.227'),(1536,32,'新增 / 执行','asset-lifecycle:create','/asset-inventory/lifecycle','*','生命周期','2026-10-16 02:53:34.334','2026-12-04 22:26:46.227'),(1537,33,'查看','asset-stocktake:list','/asset-inventory/stocktakes','*','资产盘点','2026-10-16 02:53:34.334','2026-12-04 22:26:46.228'),(1538,33,'新增 / 执行','asset-stocktake:create','/asset-inventory/stocktakes','*','资产盘点','2026-10-16 02:53:34.335','2026-12-04 22:26:46.228'),(1539,33,'修改','asset-stocktake:update','/asset-inventory/stocktakes','*','资产盘点','2026-10-16 02:53:34.335','2026-12-04 22:26:46.228'),(1540,33,'完成盘点','asset-stocktake:complete','/asset-inventory/stocktakes','*','资产盘点','2026-10-16 02:53:34.335','2026-12-04 22:26:46.228'),(1541,34,'查看','asset-request:list','/asset-inventory/requests','*','资产申请','2026-10-22 14:27:11.198','2026-12-04 22:26:46.223'),(1542,34,'新增 / 执行','asset-request:create','/asset-inventory/requests','*','资产申请','2026-10-22 14:27:11.199','2026-12-04 22:26:46.223'),(1543,34,'审批申请','asset-request:approve','/asset-inventory/requests','*','资产申请','2026-10-22 14:27:11.199','2026-12-04 22:26:46.223'),(1544,34,'采购登记 / 验收入库','asset-request:receive','/asset-inventory/requests','*','资产申请','2026-10-22 14:27:11.200','2026-12-04 22:26:46.224'),(1545,35,'查看','asset-approval-flow:list','/asset-inventory/approval-flows','*','审批流配置','2026-10-26 16:38:40.771','2026-12-04 22:26:46.222'),(1546,35,'修改','asset-approval-flow:update','/asset-inventory/approval-flows','*','审批流配置','2026-10-26 16:38:40.771','2026-12-04 22:26:46.222'),(1547,36,'查看扩容策略','cloud-scaling:list','cloud-scaling','GET','云主机自动扩容','2026-10-30 15:16:24.088','2026-12-04 22:26:46.194'),(1548,36,'管理扩容策略','cloud-scaling:manage','cloud-scaling','PUT','云主机自动扩容','2026-10-30 15:16:24.089','2026-12-04 22:26:46.194'),(1549,36,'生成镜像和启停扩容','cloud-scaling:execute','cloud-scaling-toggle','POST','云主机自动扩容','2026-10-30 15:16:24.089','2026-12-04 22:26:46.194'),(1550,23,'云账户余额页访问','monitor:balance:list','cloud-balance','GET','云账户余额','2026-11-03 10:43:18.479','2026-12-04 22:26:46.187'),(1551,23,'管理余额告警配置','monitor:balance:manage','cloud-balance','PUT','云账户余额','2026-11-03 10:43:18.479','2026-12-04 22:26:46.188'),(1552,23,'查询云账户余额','monitor:balance:check','cloud-balance-query','POST','云账户余额','2026-11-03 10:43:18.479','2026-12-04 22:26:46.188'),(1553,17,'查看SSL部署账号','ssl-deploy-account:list','ssl-deployment-accounts','GET','SSL部署账号','2026-11-12 16:54:45.520','2026-12-04 22:26:46.196'),(1554,17,'管理SSL部署账号','ssl-deploy-account:manage','ssl-deployment-accounts','PUT','SSL部署账号','2026-11-12 16:54:45.521','2026-12-04 22:26:46.196'),(1555,23,'删除证书监控','monitor:certificate:delete','monitor-certificate-detail','DELETE','证书监控','2026-11-16 14:39:46.162','2026-12-04 22:26:46.187'),(1556,23,'K8s监控页访问','monitor:k8s:list','monitor-k8s-list','GET','K8s监控','2026-11-16 16:36:15.013','2026-12-04 22:26:46.186'),(1560,21,'续期控制平面证书','k8s-cluster:renew-certificates','k8s-cluster-renew-certificates','POST','集群管理','2026-12-01 21:53:44.539','2026-12-04 22:26:46.215'),(1561,21,'部署 kubeadm 集群','k8s-cluster:deploy','k8s-cluster-deploy','POST','集群部署','2026-12-03 14:06:35.171','2026-12-04 22:26:46.214');
INSERT INTO `roles` (`id`, `name`, `display_name`, `created_at`, `updated_at`, `project_groups`) VALUES (1,'admin','管理员','2024-01-31 13:37:21.000','2026-12-04 22:26:46.232',NULL),(3,'test','测试','2026-07-22 13:24:16.750','2026-11-03 13:30:37.406','[]');
INSERT INTO `role_permission_actions` (`role_id`, `permission_action_id`) VALUES (1,101),(3,101),(1,102),(3,102),(1,103),(3,103),(1,104),(3,104),(1,105),(3,105),(1,201),(3,201),(1,202),(3,202),(1,203),(3,203),(1,204),(3,204),(1,205),(3,205),(1,301),(3,301),(1,302),(3,302),(1,303),(3,303),(1,304),(3,304),(1,305),(3,305),(1,401),(3,401),(1,402),(3,402),(1,403),(3,403),(1,404),(3,404),(1,405),(3,405),(1,501),(3,501),(1,502),(3,502),(1,503),(3,503),(1,504),(3,504),(1,601),(3,601),(1,602),(3,602),(1,603),(3,603),(1,604),(3,604),(1,701),(3,701),(1,702),(3,702),(1,703),(3,703),(1,704),(3,704),(1,801),(3,801),(1,805),(3,805),(1,901),(3,901),(1,902),(3,902),(1,903),(3,903),(1,904),(3,904),(1,1001),(3,1001),(1,1002),(3,1002),(1,1003),(3,1003),(1,1004),(3,1004),(1,1101),(3,1101),(1,1102),(3,1102),(1,1103),(3,1103),(1,1104),(3,1104),(1,1201),(3,1201),(1,1202),(3,1202),(1,1203),(3,1203),(1,1204),(3,1204),(1,1205),(3,1205),(1,1206),(3,1206),(1,1301),(3,1301),(1,1302),(3,1302),(1,1304),(3,1304),(1,1305),(3,1305),(1,1306),(3,1306),(1,1307),(3,1307),(1,1308),(1,1309),(1,1310),(3,1310),(1,1311),(3,1311),(1,1312),(3,1312),(1,1313),(3,1313),(1,1314),(3,1314),(1,1315),(3,1315),(1,1316),(1,1317),(3,1317),(1,1318),(3,1318),(1,1319),(3,1319),(1,1320),(3,1320),(1,1321),(3,1321),(1,1322),(3,1322),(1,1323),(3,1323),(1,1324),(3,1324),(1,1325),(3,1325),(1,1326),(3,1326),(1,1327),(3,1327),(1,1328),(3,1328),(1,1329),(3,1329),(1,1330),(3,1330),(1,1331),(3,1331),(1,1332),(3,1332),(1,1333),(3,1333),(1,1334),(3,1334),(1,1335),(3,1335),(1,1336),(3,1336),(1,1337),(3,1337),(1,1338),(3,1338),(1,1339),(3,1339),(1,1340),(3,1340),(1,1341),(3,1341),(1,1342),(3,1342),(1,1343),(3,1343),(1,1344),(3,1344),(1,1345),(3,1345),(1,1346),(3,1346),(1,1347),(1,1348),(1,1349),(3,1349),(1,1350),(3,1350),(1,1351),(3,1351),(1,1352),(3,1352),(1,1353),(3,1353),(1,1354),(3,1354),(1,1355),(3,1355),(1,1356),(3,1356),(1,1357),(3,1357),(1,1358),(3,1358),(1,1359),(3,1359),(1,1360),(3,1360),(1,1361),(3,1361),(1,1362),(3,1362),(1,1363),(3,1363),(1,1364),(3,1364),(1,1365),(3,1365),(1,1367),(3,1367),(1,1368),(3,1368),(1,1369),(1,1370),(1,1371),(1,1372),(3,1372),(1,1373),(3,1373),(1,1374),(3,1374),(1,1375),(3,1375),(1,1376),(3,1376),(1,1377),(3,1377),(1,1378),(1,1379),(1,1380),(1,1381),(1,1382),(1,1383),(1,1384),(1,1385),(1,1386),(1,1387),(1,1388),(1,1389),(1,1390),(1,1391),(1,1392),(1,1393),(1,1394),(1,1395),(1,1396),(3,1396),(1,1397),(3,1397),(1,1398),(3,1398),(1,1399),(3,1399),(1,1400),(3,1400),(1,1401),(3,1401),(1,1402),(3,1402),(1,1403),(3,1403),(1,1404),(3,1404),(1,1405),(3,1405),(1,1406),(3,1406),(1,1407),(3,1407),(1,1408),(3,1408),(1,1409),(3,1409),(1,1410),(3,1410),(1,1411),(3,1411),(1,1412),(3,1412),(1,1413),(3,1413),(1,1414),(3,1414),(1,1415),(3,1415),(1,1416),(3,1416),(1,1417),(3,1417),(1,1418),(3,1418),(1,1419),(3,1419),(1,1420),(3,1420),(1,1421),(3,1421),(1,1422),(3,1422),(1,1423),(3,1423),(1,1424),(3,1424),(1,1425),(3,1425),(1,1426),(3,1426),(1,1427),(3,1427),(1,1428),(3,1428),(1,1451),(3,1451),(1,1452),(3,1452),(1,1453),(3,1453),(1,1454),(3,1454),(1,1455),(3,1455),(1,1456),(3,1456),(1,1457),(3,1457),(1,1458),(3,1458),(1,1459),(3,1459),(1,1460),(3,1460),(1,1461),(3,1461),(1,1462),(3,1462),(1,1463),(3,1463),(1,1464),(3,1464),(1,1465),(3,1465),(1,1466),(3,1466),(1,1467),(3,1467),(1,1468),(3,1468),(1,1469),(3,1469),(1,1470),(3,1470),(1,1471),(3,1471),(1,1472),(3,1472),(1,1474),(3,1474),(1,1475),(3,1475),(1,1476),(3,1476),(1,1477),(3,1477),(1,1478),(3,1478),(1,1479),(3,1479),(1,1480),(3,1480),(1,1481),(3,1481),(1,1482),(3,1482),(1,1483),(3,1483),(1,1484),(3,1484),(1,1485),(3,1485),(1,1486),(3,1486),(1,1487),(3,1487),(1,1488),(3,1488),(1,1489),(3,1489),(1,1490),(3,1490),(1,1491),(3,1491),(1,1492),(3,1492),(1,1493),(3,1493),(1,1494),(3,1494),(1,1495),(3,1495),(1,1496),(3,1496),(1,1497),(3,1497),(1,1498),(3,1498),(1,1499),(3,1499),(1,1500),(3,1500),(1,1501),(3,1501),(1,1502),(3,1502),(1,1503),(3,1503),(1,1504),(3,1504),(1,1505),(3,1505),(1,1506),(3,1506),(1,1507),(3,1507),(1,1508),(3,1508),(1,1509),(1,1510),(1,1511),(3,1511),(1,1512),(3,1512),(1,1513),(3,1513),(1,1514),(3,1514),(1,1515),(1,1516),(3,1516),(1,1517),(3,1517),(1,1518),(3,1518),(1,1519),(3,1519),(1,1520),(3,1520),(1,1521),(3,1521),(1,1522),(3,1522),(1,1523),(3,1523),(1,1524),(3,1524),(1,1525),(3,1525),(1,1526),(3,1526),(1,1527),(3,1527),(1,1528),(3,1528),(1,1529),(3,1529),(1,1530),(3,1530),(1,1531),(3,1531),(1,1532),(3,1532),(1,1533),(3,1533),(1,1534),(3,1534),(1,1535),(3,1535),(1,1536),(3,1536),(1,1537),(3,1537),(1,1538),(3,1538),(1,1539),(3,1539),(1,1540),(3,1540),(1,1541),(3,1541),(1,1542),(3,1542),(1,1543),(3,1543),(1,1544),(3,1544),(1,1545),(3,1545),(1,1546),(1,1547),(3,1547),(1,1548),(3,1548),(1,1549),(3,1549),(1,1550),(3,1550),(1,1551),(3,1551),(1,1552),(3,1552),(1,1553),(1,1554),(1,1555),(1,1556),(1,1560),(1,1561);
INSERT INTO `menus` (`id`, `title`, `path`, `icon`, `is_menu`, `level`, `sort_order`, `parent_id`, `permission_code`, `created_at`, `updated_at`) VALUES (1,'首页','/','',0,1,1,NULL,'dashboard:view','2024-01-31 11:37:42.000','2026-10-19 16:49:13.608'),(2,'仪表盘','/dashboard','House',1,1,2,NULL,'dashboard:view','2024-02-04 14:36:47.000','2026-10-19 16:49:13.620'),(3,'主机管理','/hosts','Monitor',1,1,6,NULL,'host:list','2024-03-15 17:22:43.000','2026-10-19 16:49:13.656'),(5,'系统管理','/access-control','Avatar',1,1,16,NULL,'user:list','2024-01-31 11:40:37.000','2026-12-04 22:26:46.129'),(6,'系统设置','/system-settings','Setting',1,1,18,NULL,'system-setting:list','2024-03-26 14:21:40.000','2026-12-04 22:26:46.093'),(7,'操作审计','/audit','Bell',1,1,17,NULL,'operation-log:list','2024-04-18 10:05:28.000','2026-10-19 16:49:13.760'),(51,'用户管理','/access-control/users','User',1,2,1,5,'user:list','2024-03-11 11:24:51.000','2026-12-04 22:26:46.130'),(52,'角色管理','/access-control/roles','Security',1,2,2,5,'role:list','2024-03-11 11:25:22.000','2026-12-04 22:26:46.130'),(53,'权限管理','/access-control/permissions','Key',1,2,3,5,'permission:list','2024-03-11 11:40:38.000','2026-12-04 22:26:46.131'),(54,'菜单管理','/access-control/menus','Menu',1,2,4,5,'menu:list','2024-03-11 11:41:05.000','2026-12-04 22:26:46.132'),(71,'操作日志','/audit/operation-logs','Document',1,2,1,7,'operation-log:list','2024-04-18 10:05:53.000','2026-12-04 22:26:46.132'),(72,'登录日志','/audit/login-logs','Tickets',1,2,2,7,'login-log:list','2024-04-18 10:06:19.000','2026-12-04 22:26:46.133'),(75,'主机凭据','/system/host-credentials','Connection',0,2,3,6,'host-credential:list','2026-04-25 16:06:28.382','2026-12-04 22:26:46.152'),(76,'密钥凭据','/system/secret-keys','Key',0,2,5,6,'secret-key:list','2026-04-25 16:06:28.384','2026-12-04 22:26:46.152'),(78,'组织管理','/organization','Avatar',1,1,3,NULL,'organization:list','2026-04-25 16:35:05.483','2026-10-19 16:49:13.628'),(79,'公司管理','/organization/companies','OfficeBuilding',1,2,1,78,'company:list','2026-04-25 16:35:05.483','2026-12-04 22:26:46.134'),(80,'部门管理','/organization/departments','Postcard',1,2,2,78,'department:list','2026-04-25 16:35:05.484','2026-12-04 22:26:46.134'),(81,'项目管理','/organization/projects','Collection',1,2,3,78,'project:list','2026-04-25 16:35:05.484','2026-12-04 22:26:46.135'),(82,'工单系统','/work-orders','Grid',1,1,5,NULL,'work-order:list','2026-04-25 16:35:05.485','2026-10-19 16:49:13.646'),(83,'工单申请','/work-orders/apply','EditPen',1,2,1,82,'work-order:apply','2026-04-25 16:35:05.485','2026-12-04 22:26:46.137'),(84,'所有工单','/work-orders/all','Tickets',1,2,2,82,'work-order:all','2026-04-25 16:35:05.486','2026-05-27 16:19:55.181'),(85,'我的工单','/work-orders/my','DocumentChecked',1,2,3,82,'work-order:my','2026-04-25 16:35:05.487','2026-05-27 16:19:55.182'),(86,'机房管理','/assets?view=idc','OfficeBuilding',1,2,1,3,'idc:list','2026-04-25 16:35:05.488','2026-12-04 22:26:46.138'),(87,'云主机管理','/assets','Cloudy',1,2,2,3,'host-cloud:list','2026-04-25 16:35:05.489','2026-12-04 22:26:46.139'),(88,'物理主机管理','/assets?view=physical','Cpu',1,2,3,3,'host-physical:list','2026-04-25 16:35:05.489','2026-12-04 22:26:46.139'),(89,'虚拟主机管理','/assets?view=virtual','Monitor',1,2,4,3,'host-virtual:list','2026-04-25 16:35:05.490','2026-12-04 22:26:46.140'),(90,'域控管理','/domain-center','InfoFilled',1,1,7,NULL,'domain-menu:list','2026-04-25 16:35:05.490','2026-12-04 22:26:46.143'),(92,'运维工具','/ops-tools','Tools',1,1,15,NULL,'ops-tools:list','2026-04-25 16:35:05.492','2026-10-19 16:49:13.740'),(93,'工具列表','/ops-tools/tools','Tools',1,2,1,92,'ops-tool:list','2026-04-25 16:35:05.492','2026-05-27 16:19:55.185'),(94,'Agent列表','/ops-tools/agents','Connection',1,2,3,92,'ops-agent:list','2026-04-25 16:35:05.493','2026-05-27 16:19:55.185'),(95,'会话记录','/audit/ssh-session-logs','DocumentChecked',1,2,3,7,'ssh-session-log:list','2026-04-25 17:16:20.346','2026-12-04 22:26:46.133'),(96,'凭据中心','/system/common-credentials','Key',1,2,3,6,'common-credential:list','2026-04-25 17:37:51.022','2026-12-04 22:26:46.152'),(97,'Kubernetes 管理','/k8s','Kubernetes',1,1,10,NULL,'k8s:list','2026-04-26 11:00:00.000','2026-12-04 22:26:46.158'),(971,'集群管理','/k8s/clusters','Grid',1,2,1,97,'k8s-cluster:list','2026-04-26 11:00:00.000','2026-05-27 16:19:55.188'),(972,'节点管理','/k8s/nodes','Cpu',1,2,2,97,'k8s-node:list','2026-04-26 11:00:00.000','2026-05-27 16:19:55.188'),(973,'命名空间','/k8s/namespaces','Postcard',1,2,3,97,'k8s-namespace:list','2026-04-26 11:00:00.000','2026-05-27 16:19:55.188'),(974,'工作负载','/k8s/workloads','Collection',1,2,4,97,'k8s-workload:list','2026-04-26 11:00:00.000','2026-05-27 16:19:55.188'),(975,'服务管理','/k8s/network','Link',1,2,5,97,'k8s-network:list','2026-04-26 11:00:00.000','2026-05-28 19:21:43.244'),(976,'存储卷','/k8s/Storage_volume','Connection',1,2,7,97,'k8s-storage:list','2026-04-26 11:00:00.000','2026-08-09 20:05:16.672'),(977,'配置管理','/k8s/config','Setting',1,2,8,97,'k8s-config:list','2026-04-26 11:00:00.000','2026-08-09 20:05:16.673'),(978,'通知管理','/system/notifications','Bell',1,2,6,6,'notification:list','2026-04-30 13:53:34.503','2026-12-04 22:26:46.100'),(980,'域名管理','/domains','Link',1,2,1,90,'domain:list','2026-05-20 14:07:17.060','2026-05-27 16:19:55.184'),(981,'域名解析','/domain-analyses','Connection',1,2,2,90,'domain-analysis:list','2026-05-20 17:11:17.376','2026-05-27 16:19:55.185'),(982,'上传记录','/audit/file-operation-logs','FolderOpened',1,2,4,7,'file-operation-log:list','2026-05-23 10:30:26.685','2026-12-04 22:26:46.133'),(983,'存储类','/k8s/Storage_class','Collection',1,2,6,97,'k8s-storage-class:list','2026-05-28 15:40:00.000','2026-08-09 20:05:16.672'),(984,'证书中心','/ssl-certificates','Key',1,1,13,NULL,'ssl-certificate:list','2026-06-14 02:01:36.530','2026-10-19 16:49:13.720'),(985,'证书申请','/ssl-certificates/apply','EditPen',1,2,1,984,'ssl-certificate:apply','2026-06-14 02:01:36.532','2026-06-14 02:01:36.532'),(986,'证书管理','/ssl-certificates/manage','DocumentChecked',1,2,2,984,'ssl-certificate:list','2026-06-14 02:01:36.532','2026-06-14 02:01:36.532'),(987,'监控中心','/monitor','Monitor',1,1,14,NULL,'monitor:list','2026-06-18 09:40:33.041','2026-10-19 16:49:13.729'),(988,'证书监控','/monitor/certificate','Connection',1,2,1,987,'monitor:certificate:list','2026-06-18 09:40:33.043','2026-12-04 22:26:46.144'),(989,'告警管理','/monitor/alert','Warning',1,2,2,987,'monitor:alert:list','2026-06-18 09:40:33.044','2026-07-14 13:07:50.000'),(990,'API监控','/monitor/api','DataBoard',1,2,3,987,'monitor:api:list','2026-06-18 09:40:33.046','2026-06-18 09:40:33.046'),(991,'基本设置','/system/basic-settings','Setting',1,2,1,6,'system-setting:basic','2026-06-25 16:06:18.875','2026-12-04 22:26:46.095'),(992,'安全设置','/system/security-settings','Lock',1,2,2,6,'system-setting:security','2026-06-25 16:06:18.877','2026-12-04 22:26:46.096'),(993,'证书监控','/monitor/certificate','Connection',1,2,1,987,'monitor:certificate:list','2026-06-28 20:27:44.607','2026-06-28 20:27:44.607'),(994,'资产授权','/access-control/asset-authorization','Connection',1,2,5,5,'asset-authorization:list','2026-07-21 13:19:01.056','2026-12-04 22:26:46.132'),(995,'日志中心','/logs','DataAnalysis',1,1,6,NULL,'log-management:list','2026-07-26 19:56:12.320','2026-12-04 22:26:46.145'),(997,'日志查询','/logs/search','Search',1,2,2,995,'log-search:list','2026-07-26 19:56:12.321','2026-12-04 22:26:46.146'),(1003,'发布平台','/release','Promotion',1,1,12,NULL,'release:list','2026-07-26 22:27:06.329','2026-12-04 22:26:46.149'),(1004,'应用管理','/release/applications','Apps',1,2,1,1003,'application:view','2026-07-26 22:27:06.330','2026-12-04 22:26:46.147'),(1005,'发布中心','/release/center','Promotion',1,2,3,1003,'release:list','2026-07-26 22:27:06.331','2026-12-04 22:26:46.148'),(1006,'发布审批','/release/approvals','DocumentChecked',1,2,4,1003,'release-approval:list','2026-07-26 22:27:06.331','2026-12-04 22:26:46.149'),(1007,'发布记录','/release/records','Tickets',1,2,5,1003,'release-record:list','2026-07-26 22:27:06.332','2026-12-04 22:26:46.149'),(1008,'回滚中心','/release/rollback','RefreshLeft',1,2,6,1003,'release-rollback:list','2026-07-26 22:27:06.333','2026-12-04 22:26:46.149'),(1009,'流水线','/release/pipelines','SetUp',1,2,2,1003,'release-template:list','2026-08-06 15:22:11.138','2026-12-04 22:26:46.148'),(1010,'日志管理','/logs/manage','Grid',1,2,1,995,'log-management:list','2026-08-26 11:10:49.759','2026-12-04 22:26:46.145'),(1011,'数据库管理','/database','Coin',1,1,9,NULL,'database:list','2026-09-07 09:33:20.121','2026-12-04 22:26:46.141'),(1012,'数据库资产','/database/assets','Coin',1,2,1,1011,'database-asset:list','2026-09-07 09:33:20.124','2026-12-04 22:26:46.141'),(1013,'SQL查询','/database/query','Search',1,2,2,1011,'database-query:list','2026-09-07 09:33:20.125','2026-12-04 22:26:46.142'),(1014,'SQL审核','/database/audit','DocumentChecked',1,2,3,1011,'database-audit:list','2026-09-07 09:33:20.127','2026-12-04 22:26:46.142'),(1015,'慢日志分析','/database/slow-logs','TrendCharts',1,2,4,1011,'database-slow-log:list','2026-09-07 09:33:20.128','2026-12-04 22:26:46.142'),(1016,'授权管理','/system/license','Key',1,2,1,6,'system-license:view','2026-09-15 11:18:42.449','2026-12-04 22:26:46.094'),(1017,'运维自动化巡检','/ops-tools/inspections','DocumentChecked',1,2,4,92,'inspection:list','2026-09-15 16:30:44.537','2026-09-15 16:30:44.537'),(1018,'Nginx监控','/monitor/nginx','TrendCharts',1,2,1,987,'monitor:nginx:list','2026-09-24 13:48:48.318','2026-09-24 13:48:48.318'),(1019,'Linux监控','/monitor/linux','Cpu',1,2,1,987,'monitor:linux:list','2026-09-28 08:47:19.581','2026-09-28 08:47:19.581'),(1020,'云费用管理','/cloud-billing','Wallet',1,1,11,NULL,'cloud-billing:list','2026-10-12 18:59:19.593','2026-12-04 22:26:46.157'),(1021,'资产管理','/asset-inventory','Collection',1,1,4,NULL,'','2026-10-16 02:53:34.258','2026-10-19 16:49:13.636'),(1022,'资产总览','/asset-inventory/overview','Collection',1,2,1,1021,'asset-inventory:overview','2026-10-16 02:53:34.259','2026-12-04 22:26:46.153'),(1023,'资产台账','/asset-inventory/ledger','Collection',1,2,6,1021,'asset-inventory:list','2026-10-16 02:53:34.259','2026-12-04 22:26:46.154'),(1024,'资产分类','/asset-inventory/categories','Collection',1,2,7,1021,'asset-category:list','2026-10-16 02:53:34.259','2026-12-04 22:26:46.155'),(1025,'资产关系','/asset-inventory/relations','Collection',1,2,8,1021,'asset-relation:list','2026-10-16 02:53:34.259','2026-12-04 22:26:46.155'),(1026,'生命周期','/asset-inventory/lifecycle','Collection',1,2,9,1021,'asset-lifecycle:list','2026-10-16 02:53:34.260','2026-12-04 22:26:46.155'),(1027,'资产盘点','/asset-inventory/stocktakes','Collection',1,2,10,1021,'asset-stocktake:list','2026-10-16 02:53:34.260','2026-12-04 22:26:46.156'),(1028,'部署执行记录','/ssl-deployment-runs','Document',1,2,4,984,'ssl-certificate:list','2026-10-16 09:25:29.631','2026-12-04 22:26:46.151'),(1029,'资产申请','/asset-inventory/requests','Collection',0,2,2,1021,'asset-request:list','2026-10-22 14:27:11.121','2026-12-04 22:26:46.156'),(1030,'我的资产','/asset-inventory/mine','Collection',1,2,5,1021,'asset-request:list','2026-10-22 16:47:06.384','2026-12-04 22:26:46.154'),(1031,'CoreDNS配置','/k8s/coredns','Setting',1,2,9,97,'k8s-config:list','2026-10-26 00:00:00.000','2026-10-26 00:00:00.000'),(1032,'工单审批流配置','/system/work-order-approval-flows','Collection',1,2,8,6,'asset-approval-flow:list','2026-10-26 16:38:40.655','2026-12-04 22:26:46.105'),(1033,'采购与入库','/asset-inventory/purchases','Collection',1,2,3,1021,'asset-request:receive','2026-10-27 12:36:26.739','2026-12-04 22:26:46.153'),(1034,'报废处置','/asset-inventory/retirements','Collection',1,2,4,1021,'asset-lifecycle:create','2026-10-27 12:36:26.740','2026-12-04 22:26:46.154'),(1035,'飞书工单集成','/system/feishu','Connection',1,2,9,6,'system-setting:security','2026-10-28 16:04:32.159','2026-10-28 16:04:32.159'),(1036,'云主机自动扩容','/cloud-scaling','ScaleToOriginal',1,2,5,3,'cloud-scaling:list','2026-10-30 15:16:24.039','2026-12-04 22:26:46.141'),(1037,'云账户余额','/monitor/cloud-balance','Wallet',1,2,6,987,'monitor:balance:list','2026-11-03 10:43:18.431','2026-11-03 10:43:18.431'),(1038,'自动部署任务','/ssl-certificates/automation-tasks','Connection',1,2,3,984,'ssl-certificate:list','2026-11-12 16:54:45.464','2026-12-04 22:26:46.150'),(1039,'自动续签设置','/ssl-certificates/renewal-settings','Refresh',1,2,5,984,'ssl-certificate:apply','2026-11-12 16:54:45.467','2026-12-04 22:26:46.151'),(1040,'SSL部署账号','/ssl-certificates/deployment-accounts','Key',1,2,6,984,'ssl-deploy-account:list','2026-11-12 16:54:45.467','2026-12-04 22:26:46.152'),(1041,'K8s监控','/monitor/k8s','Kubernetes',1,2,7,987,'monitor:k8s:list','2026-11-16 16:36:14.964','2026-11-16 16:36:14.964'),(1042,'自动伸缩','/k8s/autoscaling','ScaleToOriginal',1,2,10,97,'k8s-workload:list','2026-11-25 19:26:12.675','2026-11-25 19:26:12.675'),(1044,'集群部署','/k8s/deployments','SetUp',1,2,11,97,'k8s-cluster:deploy','2026-12-03 00:00:00.000','2026-12-03 00:00:00.000');

-- 项目管理中的全部项目（含停用项目）。
INSERT INTO `shared_options` (`id`, `category`, `name`, `sort_order`, `enabled`, `created_at`, `updated_at`, `provider`) VALUES (8,'projectGroup','CMDB 项目组',1,1,'2026-04-15 21:55:10.888','2026-06-13 00:31:12.001',''),(9,'projectGroup','统一认证项目组',2,1,'2026-04-15 21:55:10.888','2026-06-13 00:31:12.002',''),(10,'projectGroup','订单中台项目组',3,1,'2026-04-15 21:55:10.888','2026-06-13 00:31:12.002',''),(11,'projectGroup','安全审计项目组',4,1,'2026-04-15 21:55:10.888','2026-06-13 00:31:12.003',''),(15,'projectGroup','测试',5,1,'2026-04-17 14:04:46.439','2026-04-17 14:04:46.439',NULL);

-- 告警触发和恢复通知模板，以及供目标环境配置的渠道。
INSERT INTO `alert_rule_templates` (`id`, `name`, `category`, `description`, `metric_key`, `unit`, `value_type`, `enabled`, `created_at`, `updated_at`, `promql`, `condition`, `severity`) VALUES (1,'CPU使用率','CPU','CPU总使用率，兼容 Windows / Node Exporter 与 CMDB Agent','node_cpu_usage_percent','%','number',1,'2026-07-13 16:55:25.960','2026-12-04 22:26:45.983','(clamp_min(clamp_max(100 - avg by (instance, cluster, cmdb_instance, host_type, asset_id) (rate(windows_cpu_time_total{mode=\"idle\"}[5m])) * 100, 100), 0)) or (clamp_min(clamp_max(100 - avg by (instance, cluster, cmdb_instance, host_type, asset_id) (rate(node_cpu_seconds_total{mode=\"idle\"}[5m])) * 100, 100), 0))','',''),(2,'用户空间CPU占用比率','CPU','用户空间CPU占用，兼容 Windows / Node Exporter 与 CMDB Agent','node_cpu_user_percent','%','number',1,'2026-07-13 16:55:25.961','2026-12-04 22:26:45.984','(avg by (instance, cluster, cmdb_instance, host_type, asset_id) (rate(windows_cpu_time_total{mode=\"user\"}[5m])) * 100) or (avg by (instance, cluster, cmdb_instance, host_type, asset_id) (rate(node_cpu_seconds_total{mode=\"user\"}[5m])) * 100)','',''),(3,'内核空间CPU占用比率','CPU','内核空间CPU占用，兼容 Windows / Node Exporter 与 CMDB Agent','node_cpu_system_percent','%','number',1,'2026-07-13 16:55:25.962','2026-12-04 22:26:45.985','(avg by (instance, cluster, cmdb_instance, host_type, asset_id) (rate(windows_cpu_time_total{mode=\"privileged\"}[5m])) * 100) or (avg by (instance, cluster, cmdb_instance, host_type, asset_id) (rate(node_cpu_seconds_total{mode=\"system\"}[5m])) * 100)','',''),(4,'内存使用率','内存','内存使用率，兼容 Windows / Node Exporter 与 CMDB Agent','node_memory_usage_percent','%','number',1,'2026-07-13 16:55:25.963','2026-12-04 22:26:45.985','(clamp_min(clamp_max((1 - windows_memory_available_bytes / windows_cs_physical_memory_bytes) * 100, 100), 0)) or (clamp_min(clamp_max((1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes) * 100, 100), 0))','',''),(5,'已用内存实际大小GB','内存','已用内存GB，兼容 Windows / Node Exporter 与 CMDB Agent','node_memory_used_gb','GB','number',1,'2026-07-13 16:55:25.963','2026-12-04 22:26:45.986','((windows_cs_physical_memory_bytes - windows_memory_available_bytes) / 1024 / 1024 / 1024) or ((node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / 1024 / 1024 / 1024)','',''),(6,'可用内存实际大小GB','内存','可用内存GB，兼容 Windows / Node Exporter 与 CMDB Agent','node_memory_available_gb','GB','number',1,'2026-07-13 16:55:25.964','2026-12-04 22:26:45.987','(windows_memory_available_bytes / 1024 / 1024 / 1024) or (node_memory_MemAvailable_bytes / 1024 / 1024 / 1024)','',''),(7,'使用交换分区GB','内存','交换分区GB，兼容 Windows / Node Exporter 与 CMDB Agent','node_memory_swap_used_gb','GB','number',1,'2026-07-13 16:55:25.964','2026-12-04 22:26:45.987','(node_memory_SwapTotal_bytes - node_memory_SwapFree_bytes) / 1024 / 1024 / 1024','',''),(8,'系统1分钟平均负载','负载','系统1分钟平均负载，兼容 Windows / Node Exporter 与 CMDB Agent','node_load1','负载值','number',1,'2026-07-13 16:55:25.965','2026-12-04 22:26:45.988','node_load1','',''),(9,'系统5分钟平均负载','负载','系统5分钟平均负载，兼容 Windows / Node Exporter 与 CMDB Agent','node_load5','负载值','number',1,'2026-07-13 16:55:25.965','2026-12-04 22:26:45.989','node_load5','',''),(10,'系统15分钟平均负载','负载','系统15分钟平均负载，兼容 Windows / Node Exporter 与 CMDB Agent','node_load15','负载值','number',1,'2026-07-13 16:55:25.966','2026-12-04 22:26:45.990','node_load15','',''),(11,'系统1分钟负载比','负载','1分钟负载与CPU核数比，兼容 Windows / Node Exporter 与 CMDB Agent','node_load_ratio_1min','%','number',1,'2026-07-13 16:55:25.966','2026-12-04 22:26:45.991','node_load1 / on(instance, cluster, cmdb_instance, host_type, asset_id) count by (instance, cluster, cmdb_instance, host_type, asset_id) (node_cpu_seconds_total{mode=\"idle\"}) * 100','',''),(12,'系统5分钟负载比','负载','5分钟负载与CPU核数比，兼容 Windows / Node Exporter 与 CMDB Agent','node_load_ratio_5min','%','number',1,'2026-07-13 16:55:25.966','2026-12-04 22:26:45.991','node_load5 / on(instance, cluster, cmdb_instance, host_type, asset_id) count by (instance, cluster, cmdb_instance, host_type, asset_id) (node_cpu_seconds_total{mode=\"idle\"}) * 100','',''),(13,'系统15分钟负载比','负载','15分钟负载与CPU核数比，兼容 Windows / Node Exporter 与 CMDB Agent','node_load_ratio_15min','%','number',1,'2026-07-13 16:55:25.967','2026-12-04 22:26:45.991','node_load15 / on(instance, cluster, cmdb_instance, host_type, asset_id) count by (instance, cluster, cmdb_instance, host_type, asset_id) (node_cpu_seconds_total{mode=\"idle\"}) * 100','',''),(14,'磁盘使用率','磁盘','根分区磁盘使用率，兼容 Windows / Node Exporter 与 CMDB Agent','node_filesystem_usage_percent','%','number',1,'2026-07-13 16:55:25.967','2026-12-04 22:26:45.992','((1 - windows_logical_disk_free_bytes{volume=\"C:\"} / windows_logical_disk_size_bytes{volume=\"C:\"}) * 100) or ((1 - node_filesystem_avail_bytes{mountpoint=\"/\"} / node_filesystem_size_bytes{mountpoint=\"/\"}) * 100)','',''),(15,'/根分区已用磁盘空间GB','磁盘','根分区已用空间GB，兼容 Windows / Node Exporter 与 CMDB Agent','node_filesystem_used_gb','GB','number',1,'2026-07-13 16:55:25.968','2026-12-04 22:26:45.992','((windows_logical_disk_size_bytes{volume=\"C:\"} - windows_logical_disk_free_bytes{volume=\"C:\"}) / 1024 / 1024 / 1024) or ((node_filesystem_size_bytes{mountpoint=\"/\"} - node_filesystem_avail_bytes{mountpoint=\"/\"}) / 1024 / 1024 / 1024)','',''),(16,'根分区磁盘inode使用率','磁盘','根分区 inode 使用率，兼容 Windows / Node Exporter 与 CMDB Agent','node_filesystem_inode_usage_percent','%','number',1,'2026-07-13 16:55:25.968','2026-12-04 22:26:45.992','(1 - node_filesystem_files_free{mountpoint=\"/\"} / node_filesystem_files{mountpoint=\"/\"}) * 100','',''),(17,'磁盘IO读取速率','IO','磁盘IO读取吞吐量，兼容 Windows / Node Exporter 与 CMDB Agent','node_disk_read_kb_per_second','KB/s','number',1,'2026-07-13 16:55:25.969','2026-12-04 22:26:45.993','(rate(windows_logical_disk_read_bytes_total[5m]) / 1024) or (rate(node_disk_read_bytes_total[5m]) / 1024)','',''),(18,'磁盘IO写入速率','IO','磁盘IO写入吞吐量，兼容 Windows / Node Exporter 与 CMDB Agent','node_disk_write_kb_per_second','KB/s','number',1,'2026-07-13 16:55:25.969','2026-12-04 22:26:45.993','(rate(windows_logical_disk_write_bytes_total[5m]) / 1024) or (rate(node_disk_written_bytes_total[5m]) / 1024)','',''),(19,'磁盘IO操作次数-读','IO','磁盘每秒读取次数，兼容 Windows / Node Exporter 与 CMDB Agent','node_disk_read_iops','次/秒','number',1,'2026-07-13 16:55:25.969','2026-12-04 22:26:45.994','rate(windows_logical_disk_reads_total[5m]) or rate(node_disk_reads_completed_total[5m])','',''),(20,'磁盘IO操作次数-写','IO','磁盘每秒写入次数，兼容 Windows / Node Exporter 与 CMDB Agent','node_disk_write_iops','次/秒','number',1,'2026-07-13 16:55:25.970','2026-12-04 22:26:45.995','rate(windows_logical_disk_writes_total[5m]) or rate(node_disk_writes_completed_total[5m])','',''),(21,'网络接收速率','网络','入站流量速度，兼容 Windows / Node Exporter 与 CMDB Agent','node_network_receive_kb_per_second','KB/s','number',1,'2026-07-13 16:55:25.970','2026-12-04 22:26:45.995','(rate(windows_net_bytes_received_total{nic!~\"(?i).*loopback.*\"}[5m]) / 1024) or (rate(node_network_receive_bytes_total{device!=\"lo\"}[5m]) / 1024)','',''),(22,'网络发送速率','网络','出站流量速度，兼容 Windows / Node Exporter 与 CMDB Agent','node_network_send_kb_per_second','KB/s','number',1,'2026-07-13 16:55:25.970','2026-12-04 22:26:45.995','(rate(windows_net_bytes_sent_total{nic!~\"(?i).*loopback.*\"}[5m]) / 1024) or (rate(node_network_transmit_bytes_total{device!=\"lo\"}[5m]) / 1024)','',''),(23,'TCP连接总数','连接数','当前TCP连接总数，兼容 Windows / Node Exporter 与 CMDB Agent','node_sockstat_TCP_inuse','个','number',1,'2026-07-13 16:55:25.970','2026-12-04 22:26:45.996','windows_tcp_connections_established or node_sockstat_TCP_inuse','',''),(24,'UDP连接总数','连接数','当前UDP连接总数，兼容 Windows / Node Exporter 与 CMDB Agent','node_sockstat_UDP_inuse','个','number',1,'2026-07-13 16:55:25.971','2026-12-04 22:26:45.997','node_sockstat_UDP_inuse','',''),(25,'TCP端口监听状态','服务','当前监听端口值为1；固定端口停服告警需在策略规则中填写带端口基线的自定义PromQL','tcp_port_listening','布尔值','number',1,'2026-07-13 16:55:25.971','2026-12-04 22:26:45.998','','',''),(26,'系统进程总数','服务','系统进程总数，兼容 Windows / Node Exporter 与 CMDB Agent','node_procs_running','个','number',1,'2026-07-13 16:55:25.971','2026-12-04 22:26:45.998','windows_system_processes or node_procs_running','',''),(27,'系统重启监控持续运行天数','自定义','系统持续运行天数，兼容 Windows / Node Exporter 与 CMDB Agent','node_uptime_days','天','number',1,'2026-07-13 16:55:25.972','2026-12-04 22:26:45.998','(windows_system_system_up_time / 86400) or ((node_time_seconds - node_boot_time_seconds) / 86400)','',''),(28,'打开的文件句柄数','自定义','打开的文件句柄数，兼容 Windows / Node Exporter 与 CMDB Agent','node_filefd_allocated','个','number',1,'2026-07-13 16:55:25.972','2026-12-04 22:26:45.999','node_filefd_allocated','',''),(29,'Kafka服务不可用','Kafka','Kafka Exporter 服务不可用','up{job=\"kafka-exporter\"}','状态','number',1,'2026-09-02 09:43:00.141','2026-12-04 22:26:45.999','up{job=\"kafka-exporter\"} == 0','==0','严重'),(30,'Kafka消费积压','Kafka','Kafka 消费组消息积压超过 10000','sum(kafka_consumergroup_lag_sum) by (consumergroup)','条','number',1,'2026-09-02 09:43:00.142','2026-12-04 22:26:46.000','sum(kafka_consumergroup_lag_sum) by (consumergroup) > 10000','>10000','警告'),(31,'Kafka严重积压','Kafka','Kafka 消费组消息严重积压','sum(kafka_consumergroup_lag_sum) by (consumergroup)','条','number',1,'2026-09-02 09:43:00.142','2026-12-04 22:26:46.001','sum(kafka_consumergroup_lag_sum) by (consumergroup) > 100000','>100000','严重'),(32,'Kafka Broker数量异常','Kafka','Kafka Broker 数量不足','kafka_brokers','个','number',1,'2026-09-02 09:43:00.143','2026-12-04 22:26:46.001','kafka_brokers < 3','<3','严重'),(33,'Kafka分区无Leader','Kafka','Kafka 分区未分配 Leader','kafka_topic_partition_leader','个','number',1,'2026-09-02 09:43:00.143','2026-12-04 22:26:46.003','kafka_topic_partition_leader < 0','<0','严重'),(34,'Kafka副本不同步','Kafka','Kafka 分区副本不同步','sum(kafka_topic_partition_under_replicated_partition) by(topic)','个','number',1,'2026-09-02 09:43:00.143','2026-12-04 22:26:46.003','sum(kafka_topic_partition_under_replicated_partition) by(topic) > 0','>0','严重'),(35,'Kafka消费组无消费者','Kafka','Kafka 消费组没有在线消费者','kafka_consumergroup_members','个','number',1,'2026-09-02 09:43:00.143','2026-12-04 22:26:46.004','kafka_consumergroup_members == 0','==0','警告'),(36,'Kafka Topic副本数不足','Kafka','Kafka Topic 副本数不足','kafka_topic_partition_replicas','个','number',1,'2026-09-02 09:43:00.144','2026-12-04 22:26:46.004','kafka_topic_partition_replicas < 3','<3','警告'),(37,'Redis服务不可用','Redis','Redis Exporter 服务不可用','redis_up','状态','number',1,'2026-09-02 09:43:00.144','2026-12-04 22:26:46.005','redis_up == 0','==0','严重'),(38,'Redis内存使用率高','Redis','Redis 内存使用率超过 80%','(redis_memory_used_bytes / redis_memory_max_bytes) * 100','%','number',1,'2026-09-02 09:43:00.144','2026-12-04 22:26:46.006','(redis_memory_used_bytes / redis_memory_max_bytes) * 100 > 80 and redis_memory_max_bytes > 0','>80%','警告'),(39,'Redis内存使用率严重','Redis','Redis 内存使用率超过 90%','(redis_memory_used_bytes / redis_memory_max_bytes) * 100','%','number',1,'2026-09-02 09:43:00.145','2026-12-04 22:26:46.007','(redis_memory_used_bytes / redis_memory_max_bytes) * 100 > 90 and redis_memory_max_bytes > 0','>90%','严重'),(40,'Redis连接数过高','Redis','Redis 客户端连接数过高','redis_connected_clients','个','number',1,'2026-09-02 09:43:00.145','2026-12-04 22:26:46.007','redis_connected_clients > 10000','>10000','警告'),(41,'Redis阻塞客户端','Redis','Redis 阻塞客户端数量异常','redis_blocked_clients','个','number',1,'2026-09-02 09:43:00.145','2026-12-04 22:26:46.008','redis_blocked_clients > 0','>0','警告'),(42,'Redis缓存命中率低','Redis','Redis 缓存命中率低于 80%','rate(redis_keyspace_hits_total[5m]) / (rate(redis_keyspace_hits_total[5m]) + rate(redis_keyspace_misses_total[5m])) * 100','%','number',1,'2026-09-02 09:43:00.145','2026-12-04 22:26:46.009','rate(redis_keyspace_hits_total[5m]) / (rate(redis_keyspace_hits_total[5m]) + rate(redis_keyspace_misses_total[5m])) * 100 < 80','<80%','警告'),(43,'Redis Key淘汰','Redis','Redis Key 淘汰速率异常','rate(redis_evicted_keys_total[5m])','个/秒','number',1,'2026-09-02 09:43:00.146','2026-12-04 22:26:46.009','rate(redis_evicted_keys_total[5m]) > 0','>0','警告'),(44,'Redis集群状态异常','Redis','Redis 集群状态异常','redis_cluster_state','状态','number',1,'2026-09-02 09:43:00.146','2026-12-04 22:26:46.010','redis_cluster_state == 0','==0','严重'),(45,'ES服务不可用','Elasticsearch','Elasticsearch 服务不可用','elasticsearch_cluster_health_up','状态','number',1,'2026-09-02 09:43:00.146','2026-12-04 22:26:46.010','elasticsearch_cluster_health_up == 0','==0','严重'),(46,'ES集群状态Red','Elasticsearch','Elasticsearch 集群状态为 Red','elasticsearch_cluster_health_status{color=\"red\"}','状态','number',1,'2026-09-02 09:43:00.146','2026-12-04 22:26:46.011','elasticsearch_cluster_health_status{color=\"red\"} == 1','==1','严重'),(47,'ES集群状态Yellow','Elasticsearch','Elasticsearch 集群状态为 Yellow','elasticsearch_cluster_health_status{color=\"yellow\"}','状态','number',1,'2026-09-02 09:43:00.147','2026-12-04 22:26:46.011','elasticsearch_cluster_health_status{color=\"yellow\"} == 1','==1','警告'),(48,'ES节点数量异常','Elasticsearch','Elasticsearch 节点数量不足','elasticsearch_cluster_health_number_of_nodes','个','number',1,'2026-09-02 09:43:00.147','2026-12-04 22:26:46.012','elasticsearch_cluster_health_number_of_nodes < 3','<3','严重'),(49,'ES未分配分片','Elasticsearch','Elasticsearch 未分配分片数量异常','elasticsearch_cluster_health_unassigned_shards','个','number',1,'2026-09-02 09:43:00.147','2026-12-04 22:26:46.013','elasticsearch_cluster_health_unassigned_shards > 0','>0','警告'),(50,'ES主分片未分配','Elasticsearch','Elasticsearch 主分片未分配','elasticsearch_cluster_health_active_primary_shards','个','number',1,'2026-09-02 09:43:00.147','2026-12-04 22:26:46.015','elasticsearch_cluster_health_active_primary_shards < 1','<1','严重'),(51,'ES堆内存过高','Elasticsearch','JVM heap 使用率过高','elasticsearch_jvm_heap_usage_percent','%','number',1,'2026-09-02 09:43:00.148','2026-12-04 22:26:46.016','elasticsearch_jvm_heap_usage_percent','>85%','警告'),(52,'ES CPU过高','Elasticsearch','Elasticsearch 进程 CPU 使用率过高','elasticsearch_process_cpu_percent','%','number',1,'2026-09-02 09:43:00.148','2026-12-04 22:26:46.016','elasticsearch_process_cpu_percent','>80%','警告'),(53,'Nginx服务不可用','Nginx','Nginx Exporter 服务不可用','up{job=\"nginx\"}','状态','number',1,'2026-09-02 09:43:00.148','2026-12-04 22:26:46.019','up{job=\"nginx\"} == 0','==0','严重'),(54,'Nginx连接数过高','Nginx','Nginx 活跃连接数过高','nginx_connections_active','个','number',1,'2026-09-02 09:43:00.148','2026-12-04 22:26:46.023','nginx_connections_active > 10000','>10000','警告'),(55,'Nginx Waiting连接过高','Nginx','Nginx Waiting 连接数过高','nginx_connections_waiting','个','number',1,'2026-09-02 09:43:00.148','2026-12-04 22:26:46.027','nginx_connections_waiting > 5000','>5000','警告'),(56,'Nginx Accepted速率异常','Nginx','Nginx Accepted 连接速率异常','rate(nginx_connections_accepted[5m])','个/秒','number',1,'2026-09-02 09:43:00.149','2026-12-04 22:26:46.029','rate(nginx_connections_accepted[5m])','自定义','警告'),(57,'Nginx请求数过高','Nginx','Nginx HTTP 请求速率过高','rate(nginx_http_requests_total[5m])','个/秒','number',1,'2026-09-02 09:43:00.149','2026-12-04 22:26:46.032','rate(nginx_http_requests_total[5m]) > 10000','>10000','警告'),(58,'RabbitMQ服务不可用','RabbitMQ','RabbitMQ 服务不可用','rabbitmq_up','状态','number',1,'2026-09-02 09:43:00.149','2026-12-04 22:26:46.033','rabbitmq_up == 0','==0','严重'),(59,'RabbitMQ连接数过高','RabbitMQ','RabbitMQ 连接数过高','rabbitmq_connections','个','number',1,'2026-09-02 09:43:00.149','2026-12-04 22:26:46.041','rabbitmq_connections > 1000','>1000','警告'),(60,'RabbitMQ队列消息积压','RabbitMQ','RabbitMQ 队列消息积压','rabbitmq_queue_messages','条','number',1,'2026-09-02 09:43:00.150','2026-12-04 22:26:46.044','rabbitmq_queue_messages > 10000','>10000','警告'),(61,'RabbitMQ未确认消息过多','RabbitMQ','RabbitMQ 未确认消息过多','rabbitmq_queue_messages_unacked','条','number',1,'2026-09-02 09:43:00.150','2026-12-04 22:26:46.045','rabbitmq_queue_messages_unacked > 5000','>5000','警告'),(62,'RabbitMQ消费者为0','RabbitMQ','RabbitMQ 队列没有消费者','rabbitmq_queue_consumers','个','number',1,'2026-09-02 09:43:00.150','2026-12-04 22:26:46.047','rabbitmq_queue_consumers == 0','==0','严重'),(63,'RabbitMQ队列增长','RabbitMQ','RabbitMQ 队列增长速率异常','rate(rabbitmq_queue_messages[5m])','条/秒','number',1,'2026-09-02 09:43:00.150','2026-12-04 22:26:46.047','rate(rabbitmq_queue_messages[5m]) > 100','>100/s','警告'),(64,'MySQL服务不可用','MySQL','MySQL Exporter 服务不可用','mysql_up','状态','number',1,'2026-09-02 09:43:00.150','2026-12-04 22:26:46.048','mysql_up == 0','==0','严重'),(65,'MySQL连接使用率高','MySQL','MySQL 连接使用率超过 80%','(mysql_global_status_threads_connected / mysql_global_variables_max_connections) * 100','%','number',1,'2026-09-02 09:43:00.151','2026-12-04 22:26:46.049','(mysql_global_status_threads_connected / mysql_global_variables_max_connections) * 100 > 80','>80%','警告'),(66,'MySQL连接使用率严重','MySQL','MySQL 连接使用率超过 90%','(mysql_global_status_threads_connected / mysql_global_variables_max_connections) * 100','%','number',1,'2026-09-02 09:43:00.151','2026-12-04 22:26:46.050','(mysql_global_status_threads_connected / mysql_global_variables_max_connections) * 100 > 90','>90%','严重'),(67,'MySQL运行线程过高','MySQL','MySQL 运行线程数过高','mysql_global_status_threads_running','个','number',1,'2026-09-02 09:43:00.151','2026-12-04 22:26:46.051','mysql_global_status_threads_running > 100','>100','警告'),(68,'MySQL QPS过高','MySQL','MySQL QPS 超过 5000','rate(mysql_global_status_queries[5m])','次/秒','number',1,'2026-09-02 09:43:00.151','2026-12-04 22:26:46.052','rate(mysql_global_status_queries[5m]) > 5000','>5000','警告'),(69,'MySQL QPS严重','MySQL','MySQL QPS 超过 10000','rate(mysql_global_status_queries[5m])','次/秒','number',1,'2026-09-02 09:43:00.151','2026-12-04 22:26:46.053','rate(mysql_global_status_queries[5m]) > 10000','>10000','严重'),(70,'MySQL慢查询增加','MySQL','MySQL 慢查询增长速率异常','rate(mysql_global_status_slow_queries[5m])','次/秒','number',1,'2026-09-02 09:43:00.152','2026-12-04 22:26:46.055','rate(mysql_global_status_slow_queries[5m]) > 1','>1/s','警告'),(71,'MySQL临时表落盘过多','MySQL','MySQL 临时表落盘速率过高','rate(mysql_global_status_created_tmp_disk_tables[5m])','次/秒','number',1,'2026-09-02 09:43:00.152','2026-12-04 22:26:46.056','rate(mysql_global_status_created_tmp_disk_tables[5m]) > 10','>10/s','警告'),(72,'MySQL线程创建过快','MySQL','MySQL 线程创建速率过高','rate(mysql_global_status_threads_created[5m])','次/秒','number',1,'2026-09-02 09:43:00.152','2026-12-04 22:26:46.057','rate(mysql_global_status_threads_created[5m]) > 10','>10/s','警告'),(73,'MySQL主从复制异常','MySQL','MySQL 主从复制线程异常','mysql_replication_running','状态','number',1,'2026-09-02 09:43:00.152','2026-12-04 22:26:46.057','mysql_slave_status_slave_io_running == 0 or mysql_slave_status_slave_sql_running == 0','==0','严重'),(74,'MongoDB服务不可用','MongoDB','MongoDB 服务不可用','mongodb_up','状态','number',1,'2026-09-02 09:43:00.153','2026-12-04 22:26:46.058','mongodb_up','==0','严重'),(75,'MongoDB连接数过高','MongoDB','MongoDB 当前连接数过高','mongodb_connections{state=\"current\"}','个','number',1,'2026-09-02 09:43:00.153','2026-12-04 22:26:46.058','mongodb_connections{state=\"current\"}','>1000','警告'),(76,'MongoDB操作延迟高','MongoDB','MongoDB 操作延迟过高','mongodb_operation_latency_ms','ms','number',1,'2026-09-02 09:43:00.153','2026-12-04 22:26:46.059','mongodb_operation_latency_ms','>500ms','警告'),(77,'MongoDB查询过高','MongoDB','MongoDB 操作速率过高','rate(mongodb_op_counters_total[5m])','次/秒','number',1,'2026-09-02 09:43:00.153','2026-12-04 22:26:46.059','rate(mongodb_op_counters_total[5m])','自定义','警告'),(78,'MongoDB复制延迟','MongoDB','MongoDB 复制延迟过高','mongodb_replication_lag_seconds','s','number',1,'2026-09-02 09:43:00.154','2026-12-04 22:26:46.060','mongodb_replication_lag_seconds','>60s','严重'),(79,'MongoDB WiredTiger缓存高','MongoDB','MongoDB WiredTiger 缓存使用率过高','mongodb_wiredtiger_cache_usage_percent','%','number',1,'2026-09-02 09:43:00.154','2026-12-04 22:26:46.060','mongodb_wiredtiger_cache_usage_percent','>80%','警告'),(80,'PostgreSQL服务不可用','PostgreSQL','PostgreSQL服务不可用；指标来源：postgres_exporter','pg_up','状态','number',1,'2026-11-16 16:36:14.938','2026-12-04 22:26:46.060','pg_up','==0','严重'),(81,'PostgreSQL连接数过高','PostgreSQL','PostgreSQL连接数过高；指标来源：postgres_exporter/stat_database','sum by (instance, job, cluster) (pg_stat_database_numbackends)','个','number',1,'2026-11-16 16:36:14.940','2026-12-04 22:26:46.061','sum by (instance, job, cluster) (pg_stat_database_numbackends)','>100','警告'),(82,'PostgreSQL死锁增加','PostgreSQL','PostgreSQL死锁增加；指标来源：postgres_exporter/stat_database','increase(pg_stat_database_deadlocks[5m])','次','number',1,'2026-11-16 16:36:14.940','2026-12-04 22:26:46.062','increase(pg_stat_database_deadlocks[5m])','>0','严重'),(83,'PostgreSQL事务回滚比例过高','PostgreSQL','PostgreSQL事务回滚比例过高；指标来源：postgres_exporter/stat_database','100 * rate(pg_stat_database_xact_rollback[5m]) / clamp_min(rate(pg_stat_database_xact_commit[5m]) + rate(pg_stat_database_xact_rollback[5m]), 0.001)','%','number',1,'2026-11-16 16:36:14.941','2026-12-04 22:26:46.063','100 * rate(pg_stat_database_xact_rollback[5m]) / clamp_min(rate(pg_stat_database_xact_commit[5m]) + rate(pg_stat_database_xact_rollback[5m]), 0.001)','>10','警告'),(84,'PostgreSQL缓存命中率低','PostgreSQL','PostgreSQL缓存命中率低；指标来源：postgres_exporter/stat_database；无读请求时不返回有效比率','100 * rate(pg_stat_database_blks_hit[5m]) / (rate(pg_stat_database_blks_hit[5m]) + rate(pg_stat_database_blks_read[5m]))','%','number',1,'2026-11-16 16:36:14.941','2026-12-04 22:26:46.064','100 * rate(pg_stat_database_blks_hit[5m]) / (rate(pg_stat_database_blks_hit[5m]) + rate(pg_stat_database_blks_read[5m]))','<95','警告'),(85,'PostgreSQL临时文件写入过高','PostgreSQL','PostgreSQL临时文件写入过高；指标来源：postgres_exporter/stat_database','rate(pg_stat_database_temp_bytes[5m]) / 1024 / 1024','MB/s','number',1,'2026-11-16 16:36:14.941','2026-12-04 22:26:46.065','rate(pg_stat_database_temp_bytes[5m]) / 1024 / 1024','>10','警告'),(86,'PostgreSQL数据库冲突增加','PostgreSQL','PostgreSQL数据库冲突增加；指标来源：postgres_exporter/stat_database','increase(pg_stat_database_conflicts[5m])','次','number',1,'2026-11-16 16:36:14.941','2026-12-04 22:26:46.066','increase(pg_stat_database_conflicts[5m])','>0','警告'),(87,'PostgreSQL数据库容量过大','PostgreSQL','PostgreSQL数据库容量过大；指标来源：postgres_exporter/database collector','pg_database_size_bytes / 1024 / 1024 / 1024','GB','number',1,'2026-11-16 16:36:14.941','2026-12-04 22:26:46.066','pg_database_size_bytes / 1024 / 1024 / 1024','>100','警告'),(88,'Kubernetes节点未就绪','Node','Kubernetes节点未就绪；指标来源：kube-state-metrics','kube_node_status_condition{condition=\"Ready\",status=\"true\"}','状态','number',1,'2026-11-16 16:36:14.942','2026-12-04 22:26:46.067','kube_node_status_condition{condition=\"Ready\",status=\"true\"}','==0','严重'),(89,'Kubernetes节点内存压力','Node','Kubernetes节点内存压力；指标来源：kube-state-metrics','kube_node_status_condition{condition=\"MemoryPressure\",status=\"true\"}','状态','number',1,'2026-11-16 16:36:14.942','2026-12-04 22:26:46.069','kube_node_status_condition{condition=\"MemoryPressure\",status=\"true\"}','==1','严重'),(90,'Kubernetes节点磁盘压力','Node','Kubernetes节点磁盘压力；指标来源：kube-state-metrics','kube_node_status_condition{condition=\"DiskPressure\",status=\"true\"}','状态','number',1,'2026-11-16 16:36:14.942','2026-12-04 22:26:46.072','kube_node_status_condition{condition=\"DiskPressure\",status=\"true\"}','==1','严重'),(91,'Kubernetes节点PID压力','Node','Kubernetes节点PID压力；指标来源：kube-state-metrics','kube_node_status_condition{condition=\"PIDPressure\",status=\"true\"}','状态','number',1,'2026-11-16 16:36:14.942','2026-12-04 22:26:46.074','kube_node_status_condition{condition=\"PIDPressure\",status=\"true\"}','==1','严重'),(92,'Kubernetes节点网络不可用','Node','Kubernetes节点网络不可用；指标来源：kube-state-metrics','kube_node_status_condition{condition=\"NetworkUnavailable\",status=\"true\"}','状态','number',1,'2026-11-16 16:36:14.942','2026-12-04 22:26:46.075','kube_node_status_condition{condition=\"NetworkUnavailable\",status=\"true\"}','==1','严重'),(93,'Kubernetes Pod持续Pending','Pod','Kubernetes Pod持续Pending；指标来源：kube-state-metrics；建议持续至少300秒','kube_pod_status_phase{phase=\"Pending\"}','状态','number',1,'2026-11-16 16:36:14.943','2026-12-04 22:26:46.076','kube_pod_status_phase{phase=\"Pending\"}','==1','警告'),(94,'Kubernetes Pod运行失败','Pod','Kubernetes Pod运行失败；指标来源：kube-state-metrics','kube_pod_status_phase{phase=\"Failed\"}','状态','number',1,'2026-11-16 16:36:14.943','2026-12-04 22:26:46.076','kube_pod_status_phase{phase=\"Failed\"}','==1','严重'),(95,'Kubernetes Pod未就绪','Pod','Kubernetes Pod未就绪；指标来源：kube-state-metrics；排除已完成的Job Pod','max by (cluster, namespace, pod) (kube_pod_status_ready{condition=\"true\"} == bool 0) * on (cluster, namespace, pod) max by (cluster, namespace, pod) (kube_pod_status_phase{phase=~\"Pending|Running\"})','状态','number',1,'2026-11-16 16:36:14.943','2026-12-04 22:26:46.077','max by (cluster, namespace, pod) (kube_pod_status_ready{condition=\"true\"} == bool 0) * on (cluster, namespace, pod) max by (cluster, namespace, pod) (kube_pod_status_phase{phase=~\"Pending|Running\"})','>0','警告'),(96,'Kubernetes Pod频繁重启','Pod','Kubernetes Pod频繁重启；指标来源：kube-state-metrics','sum by (cluster, namespace, pod) (increase(kube_pod_container_status_restarts_total[5m]))','次','number',1,'2026-11-16 16:36:14.944','2026-12-04 22:26:46.077','sum by (cluster, namespace, pod) (increase(kube_pod_container_status_restarts_total[5m]))','>3','警告'),(97,'Kubernetes Deployment副本不足','Deployment','Kubernetes Deployment副本不足；指标来源：kube-state-metrics；建议持续至少300秒，避免正常滚动更新误报','kube_deployment_spec_replicas - kube_deployment_status_replicas_available','个','number',1,'2026-11-16 16:36:14.944','2026-12-04 22:26:46.078','kube_deployment_spec_replicas - kube_deployment_status_replicas_available','>0','严重'),(98,'Kubernetes Deployment更新副本不足','Deployment','Kubernetes Deployment更新副本不足；指标来源：kube-state-metrics；建议持续至少300秒','kube_deployment_spec_replicas - kube_deployment_status_replicas_updated','个','number',1,'2026-11-16 16:36:14.944','2026-12-04 22:26:46.078','kube_deployment_spec_replicas - kube_deployment_status_replicas_updated','>0','警告'),(99,'Kubernetes Deployment配置未同步','Deployment','Kubernetes Deployment配置未同步；指标来源：kube-state-metrics','kube_deployment_metadata_generation - kube_deployment_status_observed_generation','代','number',1,'2026-11-16 16:36:14.944','2026-12-04 22:26:46.080','kube_deployment_metadata_generation - kube_deployment_status_observed_generation','>0','警告'),(100,'Kubernetes Deployment发布超时','Deployment','Kubernetes Deployment发布超时；指标来源：kube-state-metrics','kube_deployment_status_condition{condition=\"Progressing\",status=\"false\",reason=\"ProgressDeadlineExceeded\"}','状态','number',1,'2026-11-16 16:36:14.944','2026-12-04 22:26:46.081','kube_deployment_status_condition{condition=\"Progressing\",status=\"false\",reason=\"ProgressDeadlineExceeded\"}','==1','严重'),(101,'Kubernetes容器CrashLoopBackOff','Container','Kubernetes容器CrashLoopBackOff；指标来源：kube-state-metrics','kube_pod_container_status_waiting_reason{reason=\"CrashLoopBackOff\"}','状态','number',1,'2026-11-16 16:36:14.945','2026-12-04 22:26:46.082','kube_pod_container_status_waiting_reason{reason=\"CrashLoopBackOff\"}','==1','严重'),(102,'Kubernetes容器镜像拉取失败','Container','Kubernetes容器镜像拉取失败；指标来源：kube-state-metrics','kube_pod_container_status_waiting_reason{reason=~\"ImagePullBackOff|ErrImagePull\"}','状态','number',1,'2026-11-16 16:36:14.945','2026-12-04 22:26:46.083','kube_pod_container_status_waiting_reason{reason=~\"ImagePullBackOff|ErrImagePull\"}','==1','严重'),(103,'Kubernetes容器OOM终止','Container','Kubernetes容器OOM终止；指标来源：kube-state-metrics；仅关联最近5分钟重启，避免陈旧OOM原因持续告警','kube_pod_container_status_last_terminated_reason{reason=\"OOMKilled\"} * on (cluster, namespace, pod, container, uid) (increase(kube_pod_container_status_restarts_total[5m]) > bool 0)','状态','number',1,'2026-11-16 16:36:14.945','2026-12-04 22:26:46.086','kube_pod_container_status_last_terminated_reason{reason=\"OOMKilled\"} * on (cluster, namespace, pod, container, uid) (increase(kube_pod_container_status_restarts_total[5m]) > bool 0)','>0','严重'),(104,'Kubernetes容器CPU使用率过高','Container','Kubernetes容器CPU使用率过高；指标来源：kubelet/cAdvisor + kube-state-metrics；相对CPU limit，需一致cluster标签','100 * sum by (cluster, namespace, pod, container) (rate(container_cpu_usage_seconds_total{container!=\"\",container!=\"POD\"}[5m])) / sum by (cluster, namespace, pod, container) (kube_pod_container_resource_limits{resource=\"cpu\",unit=\"core\"} > 0)','%','number',1,'2026-11-16 16:36:14.946','2026-12-04 22:26:46.089','100 * sum by (cluster, namespace, pod, container) (rate(container_cpu_usage_seconds_total{container!=\"\",container!=\"POD\"}[5m])) / sum by (cluster, namespace, pod, container) (kube_pod_container_resource_limits{resource=\"cpu\",unit=\"core\"} > 0)','>80','警告'),(105,'Kubernetes容器内存使用率过高','Container','Kubernetes容器内存使用率过高；指标来源：kubelet/cAdvisor + kube-state-metrics；相对内存limit，需一致cluster标签','100 * sum by (cluster, namespace, pod, container) (container_memory_working_set_bytes{container!=\"\",container!=\"POD\"}) / sum by (cluster, namespace, pod, container) (kube_pod_container_resource_limits{resource=\"memory\",unit=\"byte\"} > 0)','%','number',1,'2026-11-16 16:36:14.946','2026-12-04 22:26:46.091','100 * sum by (cluster, namespace, pod, container) (container_memory_working_set_bytes{container!=\"\",container!=\"POD\"}) / sum by (cluster, namespace, pod, container) (kube_pod_container_resource_limits{resource=\"memory\",unit=\"byte\"} > 0)','>85','警告');
INSERT INTO notification_configs (id, channel_type, display_name, sort_order, enabled) VALUES (1,UNHEX('666569736875'),UNHEX('E9A39EE4B9A6'),1,0);
INSERT INTO notification_configs (id, channel_type, display_name, sort_order, enabled) VALUES (3,UNHEX('656D61696C'),UNHEX('E982AEE4BBB6'),3,0);
INSERT INTO notification_configs (id, channel_type, display_name, sort_order, enabled) VALUES (6,UNHEX('7765636F6D'),UNHEX('E4BC81E4B89AE5BEAEE4BFA1'),5,0);
-- 补齐未被告警模板引用的内置渠道，接入参数由新环境填写。
INSERT INTO notification_configs (channel_type, display_name, sort_order, enabled)
SELECT defaults.channel_type, defaults.display_name, defaults.sort_order, 0
FROM (
  SELECT 'feishu' AS channel_type, '飞书' AS display_name, 1 AS sort_order
  UNION ALL SELECT 'dingtalk', '钉钉', 2
  UNION ALL SELECT 'email', '邮件', 3
  UNION ALL SELECT 'sms', '短信', 4
  UNION ALL SELECT 'wecom', '企业微信', 5
) AS defaults
WHERE NOT EXISTS (
  SELECT 1 FROM notification_configs AS existing
  WHERE existing.channel_type = defaults.channel_type
)
ORDER BY defaults.sort_order;
INSERT INTO `notification_templates` (`id`, `name`, `scene_code`, `channel_type`, `notification_config_id`, `render_mode`, `recipient_mode`, `title_template`, `body_template`, `enabled`, `is_default`, `note`, `sort_order`, `created_at`, `updated_at`) VALUES (10,'告警触发 - 飞书文本','alert_firing','feishu',1,'text','default','[{{ .Severity }}] {{ .PolicyName }} - {{ .RuleName }}','CMDB 告警触发通知\n告警级别：{{ .Severity }}\n策略名称：{{ .PolicyName }}\n规则名称：{{ .RuleName }}\n项目管理：{{ .ProjectGroup }}\n目标名称：{{ .TargetName }}\n当前值：{{ .CurrentValue }}\n触发条件：{{ .Threshold }}\n开始时间：{{ .StartedAt }}\n告警信息：{{ .Message }}',1,1,'告警触发后默认通过飞书文本发送通知。',7,'2026-07-14 15:10:34.819','2026-09-23 11:12:10.345'),(11,'告警触发 - 邮件 HTML','alert_firing','email',3,'html','default','[{{ .Severity }}] {{ .PolicyName }} - {{ .RuleName }}','<h2>CMDB 告警触发通知</h2><p><strong>告警级别：</strong>{{ .Severity }}</p><p><strong>策略名称：</strong>{{ .PolicyName }}</p><p><strong>规则名称：</strong>{{ .RuleName }}</p><p><strong>项目管理：</strong>{{ .ProjectGroup }}</p><p><strong>目标名称：</strong>{{ .TargetName }}</p><p><strong>当前值：</strong>{{ .CurrentValue }}</p><p><strong>触发条件：</strong>{{ .Threshold }}</p><p><strong>开始时间：</strong>{{ .StartedAt }}</p><p><strong>告警信息：</strong>{{ .Message }}</p><p><strong>指标标签：</strong>{{ .Labels }}</p>',1,1,'告警触发后默认通过 HTML 邮件发送通知。',8,'2026-07-14 15:10:34.820','2026-07-14 15:10:34.820'),(12,'告警恢复 - 飞书文本','alert_recovered','feishu',1,'text','default','[恢复] {{ .PolicyName }} - {{ .RuleName }}','CMDB 告警恢复通知\n策略名称：{{ .PolicyName }}\n规则名称：{{ .RuleName }}\n项目管理：{{ .ProjectGroup }}\n目标名称：{{ .TargetName }}\n告警级别：{{ .Severity }}\n开始时间：{{ .StartedAt }}\n恢复时间：{{ .RecoveredAt }}\n持续时长：{{ .DurationText }}\n最终状态：{{ .Status }}',1,1,'告警恢复后默认通过飞书文本发送通知。',9,'2026-07-14 15:10:34.821','2026-09-23 11:12:27.041'),(13,'告警恢复 - 邮件 HTML','alert_recovered','email',3,'html','default','[恢复] {{ .PolicyName }} - {{ .RuleName }}','<h2>CMDB 告警恢复通知</h2><p><strong>策略名称：</strong>{{ .PolicyName }}</p><p><strong>规则名称：</strong>{{ .RuleName }}</p><p><strong>项目管理：</strong>{{ .ProjectGroup }}</p><p><strong>目标名称：</strong>{{ .TargetName }}</p><p><strong>告警级别：</strong>{{ .Severity }}</p><p><strong>开始时间：</strong>{{ .StartedAt }}</p><p><strong>恢复时间：</strong>{{ .RecoveredAt }}</p><p><strong>持续时长：</strong>{{ .DurationText }}</p><p><strong>最终状态：</strong>{{ .Status }}</p><p><strong>指标标签：</strong>{{ .Labels }}</p>',1,1,'告警恢复后默认通过 HTML 邮件发送通知。',10,'2026-07-14 15:10:34.821','2026-07-14 15:10:34.821'),(20,'告警触发 - 企业微信文本','alert_firing','wecom',6,'text','default','{{ .PlatformName }}系统告警下发请勿回复','{{ .PlatformName }} 告警触发通知\n告警级别：{{ .Severity }}\n策略名称：{{ .PolicyName }}\n规则名称：{{ .RuleName }}\n项目管理：{{ .ProjectGroup }}\n目标名称：{{ .TargetName }}\n当前值：{{ .CurrentValue }}\n触发条件：{{ .Threshold }}\n开始时间：{{ .StartedAt }}\n告警信息：{{ .Message }}',1,1,'',15,'2026-12-05 15:18:39.716','2026-12-05 15:18:39.716'),(21,'告警恢复 - 企业微信文本','alert_recovered','wecom',6,'text','default','{{ .PlatformName }}系统告警下发请勿回复','{{ .PlatformName }} 告警恢复通知\n策略名称：{{ .PolicyName }}\n规则名称：{{ .RuleName }}\n项目管理：{{ .ProjectGroup }}\n目标名称：{{ .TargetName }}\n告警级别：{{ .Severity }}\n开始时间：{{ .StartedAt }}\n恢复时间：{{ .RecoveredAt }}\n持续时长：{{ .DurationText }}\n最终状态：{{ .Status }}',1,1,'',16,'2026-12-05 15:18:39.719','2026-12-05 15:18:39.719');

-- 初始化 admin，部署时设置本环境的密码。
INSERT INTO `users` (`account`, `username`, `enabled`, `role_id`, `password`, `created_at`, `updated_at`) VALUES ('admin','管理员',0,1,NULL,NOW(),NOW());
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

