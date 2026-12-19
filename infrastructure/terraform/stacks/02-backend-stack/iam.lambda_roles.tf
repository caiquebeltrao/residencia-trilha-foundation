# Uma role de execução por Lambda, sempre sob a permissions boundary do laboratório.
# A boundary é um teto: as permissões efetivas vêm das policies inline em iam.lambda_policies.tf.
resource "aws_iam_role" "lambda" {
  for_each = local.lambda_functions

  name                 = "${each.value}-role"
  path                 = local.runtime_role_path
  assume_role_policy   = data.aws_iam_policy_document.lambda_assume_role.json
  permissions_boundary = local.runtime_permissions_boundary
}
