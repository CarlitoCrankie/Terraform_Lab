output "data_engineer_role_arn"    { value = aws_iam_role.data_engineer.arn }
output "glue_service_role_arn"     { value = aws_iam_role.glue_service.arn }
output "lambda_execution_role_arn" { value = aws_iam_role.lambda_execution.arn }
output "redshift_role_arn"         { value = aws_iam_role.redshift.arn }
output "analyst_readonly_role_arn" { value = aws_iam_role.analyst_readonly.arn }
output "data_lake_policy_arn"      { value = aws_iam_policy.data_lake_access.arn }