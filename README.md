# HCCDP Solution Architect | Windows Terraform lab

## Safety gates
The supplied KooLabs Highly Reliable Database Solution is a 2-hour exercise. Preset vpc-primary, subnet-web, sg-web and ecs-web are NOT managed by Terraform. It explicitly describes subnet-db, sg-db, RDS, DRS, replica and DCS; it does not authorize a second ECS or confirm local API access. Ask the instructor to approve each resource and credential method before provisioning. If programmatic access is not permitted, finish the offline lab and follow the official KooLabs console tutorial. Never use a personal cloud account or try to evade restrictions. Do not create extra copies or use console and Terraform to create the same resource.

## Before opening the timed lab
Install from https://developer.hashicorp.com/terraform/install (Windows AMD64 on a typical x64 PC); extract terraform.exe to C:\Terraform and add that directory to the user PATH via Windows Environment Variables. Or run `winget install --id Hashicorp.Terraform --exact` if available. Reopen PowerShell and run `terraform version`. Extract this ZIP to C:\HCCDP (folder terraform_lab inside).

```powershell
cd C:\HCCDP\terraform_lab\00-offline
terraform init
terraform validate
terraform plan -out=offline.tfplan
terraform apply offline.tfplan
terraform output
terraform plan -var='message=HCCDP Terraform Lab v2' -out=update.tfplan
terraform apply update.tfplan
terraform plan -destroy -out=cleanup.tfplan
terraform apply cleanup.tfplan
cd ..\01-huawei
Copy-Item terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
```
Stop if any command exits nonzero. `terraform init` downloads the pinned Huawei provider (1.99.0). Keep the generated .terraform.lock.hcl. Instructor: run init/validate on one Windows PC before class. Keep .terraform and lock file on the same machine; do not share state or credentials. No Terraform CLI or provider binaries included.

## Timed sandbox
1. Start Highly Reliable Database Solution and Preset Lab if needed. Sign in as assigned IAM user using the exercise credentials. Select AP-Singapore (`ap-southeast-3`). Confirm your account/project, preset VPC, web subnet, SG and ECS. Record CIDR; subnet-db 192.168.2.0/24 must be within VPC and unused. If already created by console, do not run network create. Do not delete preset resources.
2. If sandbox offers approved AK/SK (My Credentials > Access Keys only if expressly allowed) or temporary AK/SK + token, paste `auth-commands.txt` into the same PowerShell session. If only console password, keys blocked or API limited to lab desktop, stop cloud Terraform; no personal account. Temporary keys require token and expire. Ensure `HW_PROJECT_NAME` is correct if explicitly assigned.
3. Initial `terraform.tfvars` must have every create flag false. Run:
```powershell
terraform plan -out=preflight.tfplan
```
Expect successful lookup of all three preset objects; zero resource additions/changes/deletions (output changes are normal). Do NOT proceed if a different account, region or VPC appears. No apply needed at this step.
4. Open `notepad terraform.tfvars`; set only `create_network = true`. Save. Run:
```powershell
terraform validate
terraform plan -out=network.tfplan
terraform apply network.tfplan
terraform output
terraform state list
```
Review plan BEFORE apply: 4 resources (subnet, SG, MySQL ingress and egress). No deletions. Verify in console: subnet-db 192.168.2.0/24; sg-db TCP 3306 only from sg-web; outbound allowed. State includes data sources too.
5. OPTIONAL ECS: only when the sandbox explicitly permits an additional pay-per-use ECS. Choose allowed Linux image ID (password-capable), flavor ID, AZ code and disk type/size (template SAS 40 GB; instructor must confirm or edit to approved values). IDs must come from the sandbox's authorized configuration, Image Management Service / ECS specifications, or approved provider data lookups. Fill ecs_az, ecs_image_id, ecs_flavor_id; set create_ecs=true, keep network flag as before. Paste the ECS password command in auth-commands.txt (without #); use unique 12–26-character mixed-case/digit/special password per image requirements. Plan/inspect/apply as below. No EIP is created. Verify via ECS console status and remote login if authorized; no public SSH rule. If extra ECS is denied, inspect preset ecs-web and skip creation.
```powershell
terraform plan -out=ecs.tfplan
terraform apply ecs.tfplan
terraform output
```
6. OPTIONAL RDS: keep create_network=true. Instructor confirms exact Dedicated 2vCPU/4GB MySQL 5.7 HA flavor code, AZ1/AZ5 codes, CLOUDSSD 40 GB, pay-per-use. Use actual codes, not labels. Set rds_flavor, rds_azs=["<actual AZ1 code>","<actual AZ5 code>"], and create_rds=true; enter unique password using the commented RDS command. Plan only 1 new RDS; apply if approved and time permits. Verify private floating IP, available status, primary/standby and sg-db. Use preset ecs-web Discuz installer (http://preset-EIP:80), DB IP/DB root password and unique admin password; verify login. Do not create another rds-primary in console.
7. OPTIONAL DCS: instructor confirms Redis 5.0 master/standby flavor redis.ha.xu1.tiny.r2.512, 0.5 GB, AZ1/AZ2 actual codes, pay-per-use; set dcs_azs, web_private_ip (not EIP), and create_dcs=true. Template uses no Redis password to match sandbox, but restricts access to ecs-web private IP via whitelist; if policy requires passwords, stop and adapt config/application with instructor. Plan only 1 new DCS and apply if approved. Verify status and private IP. The supplied tutorial connects Redis by SSH from sandbox terminal, `yum install php-redis -y`, `systemctl restart httpd`, then edit `/var/www/html/config/config_global.php` CONFIG MEMORY Redis server. Follow official tutorial; do not reset passwords unless approved. No public cache port.
```powershell
terraform plan -out=service.tfplan
terraform apply service.tfplan
terraform output
```
Use a fresh plan for each change; never reuse a stale plan. Keep all previously enabled flags true until ready to destroy. Optional RDS/DCS templates are documentation-checked, not live-tested. If SKU not available or time insufficient, use the original tutorial console path only for resources NOT created by Terraform. Delete those manual dependent resources before Terraform network cleanup.

## Advanced console-only extension
Follow official lab to create separate rds-standby (same MySQL HA spec) and DRS-discuz (VPC, out of cloud, full+incremental, source rds-primary, destination rds-standby), test both connections and precheck before starting, then replica-discuz (read replica for rds-primary). These are not Terraform-managed. DRS migration is not automatic failover. Verify incremental synchronization and replica status. This is a separate advanced exercise if time permits. Never use the same names for console and Terraform duplicates.

## Cleanup (reserve at least 20 min; start earlier for DB)
Stop/delete console-created DRS task, replica, standby and any other console-created resources that depend on the Terraform network; follow tutorial and instructor policy. Do not delete preset resources. With unchanged flags and live credentials:
```powershell
terraform state list
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
terraform state list
```
Review destroy plan: only your Terraform-created resources. Check console. State may show data sources until destroy; no managed resource addresses should remain. If expiry or partial failure occurs, keep state, report to instructor, confirm actual resources and sandbox reclamation; do not retry blindly or use state rm. Then clear session secrets:
```powershell
Get-ChildItem Env: | Where-Object { $_.Name -like 'HW_*' -or $_.Name -like 'TF_VAR_*' } | ForEach-Object { Remove-Item "Env:$($_.Name)" }
```
Close PowerShell. Revoke any lab-created keys if authorized. State and saved plans may contain passwords; keep private, do not send or commit. After confirmed cleanup, delete saved plan/state files per instructor policy. Don't delete lock file for repeatable builds.

## Troubleshooting
Command not found: reopen shell after PATH edit. Init error: check proxy/firewall registry access, don't disable TLS. 401: refresh sandbox AK/SK/token and verify account. 403: permission denied, stop and ask instructor. Not found: verify preset completed, region/project/name. Quota or invalid flavor: use explicitly approved spec only or skip. CIDR conflict: stop; verify existing subnet and don't duplicate. Apply failed halfway: keep state, check console and `terraform state list`; make a fresh plan once resolved. Dependency during destroy: remove only your manual dependents first.

## Sources / limitations
Supplied KooLabs Highly Reliable Database Solution tutorial (course handout); Terraform install: https://developer.hashicorp.com/terraform/install ; Huawei provider: https://registry.terraform.io/providers/huaweicloud/huaweicloud/1.99.0/docs ; provider release: https://github.com/huaweicloud/terraform-provider-huaweicloud/releases/tag/v1.99.0 ; credentials: https://support.huaweicloud.com/intl/en-us/iam_faq/iam_01_0620.html . Live sandbox access and provider execution are not verified; instructor pilot is mandatory before mass distribution.
