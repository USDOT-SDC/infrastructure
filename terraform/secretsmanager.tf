# === External domain certificate secrets ===
resource "aws_secretsmanager_secret" "certificate_external_private_key" {
  name                           = "/certificates/external/private_key"
  description                    = "Private key for the external domain certificate (unencrypted PEM — required by ACM)"
  force_overwrite_replica_secret = false
  recovery_window_in_days        = 30
  tags                           = local.default_tags
}

# The *.key.plain file only exists on disk briefly, during a cert rotation: prep-cert.cmd
# (infrastructure-secrets repo) decrypts it right before `terraform apply` and the operator
# deletes it right after, per that script's own instructions. It is also gitignored, so most
# clones/plans never have it. Reading it with a bare file() therefore fails for everyone except
# the person mid-rotation.
#
# data.*_current reads the secret's existing value from Secrets Manager, and try() falls back
# to that value when the file is missing. Net effect: file present -> push the new value
# (normal rotation); file absent -> write the same value back (no-op, clean plan). This never
# destroys the secret version, unlike a count = fileexists(...) ? 1 : 0 guard would once the
# file is deleted post-rotation.
data "aws_secretsmanager_secret_version" "certificate_external_private_key_current" {
  secret_id = aws_secretsmanager_secret.certificate_external_private_key.id
}

resource "aws_secretsmanager_secret_version" "certificate_external_private_key" {
  secret_id     = aws_secretsmanager_secret.certificate_external_private_key.id
  secret_string = try(file("${local.certificates_path}/external/${var.ext_fqdn}.key.plain"), data.aws_secretsmanager_secret_version.certificate_external_private_key_current.secret_string)
}

resource "aws_secretsmanager_secret" "certificate_external_passphrase" {
  name                           = "/certificates/external/passphrase"
  description                    = "Passphrase used to encrypt the on-disk <CN>.key for the external domain certificate"
  force_overwrite_replica_secret = false
  recovery_window_in_days        = 30
  tags                           = local.default_tags
}

# Same fallback pattern as certificate_external_private_key above: *.passphrase.txt is also
# gitignored and only present during a rotation, so fall back to the secret's current value
# when it's missing instead of erroring.
data "aws_secretsmanager_secret_version" "certificate_external_passphrase_current" {
  secret_id = aws_secretsmanager_secret.certificate_external_passphrase.id
}

resource "aws_secretsmanager_secret_version" "certificate_external_passphrase" {
  secret_id     = aws_secretsmanager_secret.certificate_external_passphrase.id
  secret_string = try(file("${local.certificates_path}/external/${var.ext_fqdn}.passphrase.txt"), data.aws_secretsmanager_secret_version.certificate_external_passphrase_current.secret_string)
}

# === Internal domain certificate secrets ===
resource "aws_secretsmanager_secret" "certificate_internal_private_key" {
  name                           = "/certificates/internal/private_key"
  description                    = "Private key for the internal domain certificate (unencrypted PEM — required by ACM)"
  force_overwrite_replica_secret = false
  recovery_window_in_days        = 30
  tags                           = local.default_tags
}

# Same fallback pattern as certificate_external_private_key above (see that comment for why):
# fall back to the secret's current value when the ephemeral *.key.plain file is missing.
data "aws_secretsmanager_secret_version" "certificate_internal_private_key_current" {
  secret_id = aws_secretsmanager_secret.certificate_internal_private_key.id
}

resource "aws_secretsmanager_secret_version" "certificate_internal_private_key" {
  secret_id     = aws_secretsmanager_secret.certificate_internal_private_key.id
  secret_string = try(file("${local.certificates_path}/internal/${var.int_fqdn}.key.plain"), data.aws_secretsmanager_secret_version.certificate_internal_private_key_current.secret_string)
}

resource "aws_secretsmanager_secret" "certificate_internal_passphrase" {
  name                           = "/certificates/internal/passphrase"
  description                    = "Passphrase used to encrypt the on-disk <CN>.key for the internal domain certificate"
  force_overwrite_replica_secret = false
  recovery_window_in_days        = 30
  tags                           = local.default_tags
}

# Same fallback pattern as certificate_external_private_key above (see that comment for why):
# fall back to the secret's current value when the ephemeral *.passphrase.txt file is missing.
data "aws_secretsmanager_secret_version" "certificate_internal_passphrase_current" {
  secret_id = aws_secretsmanager_secret.certificate_internal_passphrase.id
}

resource "aws_secretsmanager_secret_version" "certificate_internal_passphrase" {
  secret_id     = aws_secretsmanager_secret.certificate_internal_passphrase.id
  secret_string = try(file("${local.certificates_path}/internal/${var.int_fqdn}.passphrase.txt"), data.aws_secretsmanager_secret_version.certificate_internal_passphrase_current.secret_string)
}

# === Internal AD domain certificate secrets ===
resource "aws_secretsmanager_secret" "certificate_internal_ad_private_key" {
  name                           = "/certificates/internal-ad/private_key"
  description                    = "Private key for the internal AD domain certificate (unencrypted PEM — required by ACM)"
  force_overwrite_replica_secret = false
  recovery_window_in_days        = 30
  tags                           = local.default_tags
}

# Same fallback pattern as certificate_external_private_key above (see that comment for why):
# fall back to the secret's current value when the ephemeral *.key.plain file is missing.
data "aws_secretsmanager_secret_version" "certificate_internal_ad_private_key_current" {
  secret_id = aws_secretsmanager_secret.certificate_internal_ad_private_key.id
}

resource "aws_secretsmanager_secret_version" "certificate_internal_ad_private_key" {
  secret_id     = aws_secretsmanager_secret.certificate_internal_ad_private_key.id
  secret_string = try(file("${local.certificates_path}/internal-ad/${var.int_ad_fqdn}.key.plain"), data.aws_secretsmanager_secret_version.certificate_internal_ad_private_key_current.secret_string)
}

resource "aws_secretsmanager_secret" "certificate_internal_ad_passphrase" {
  name                           = "/certificates/internal-ad/passphrase"
  description                    = "Passphrase used to encrypt the on-disk <CN>.key for the internal AD domain certificate"
  force_overwrite_replica_secret = false
  recovery_window_in_days        = 30
  tags                           = local.default_tags
}

# Same fallback pattern as certificate_external_private_key above (see that comment for why):
# fall back to the secret's current value when the ephemeral *.passphrase.txt file is missing.
data "aws_secretsmanager_secret_version" "certificate_internal_ad_passphrase_current" {
  secret_id = aws_secretsmanager_secret.certificate_internal_ad_passphrase.id
}

resource "aws_secretsmanager_secret_version" "certificate_internal_ad_passphrase" {
  secret_id     = aws_secretsmanager_secret.certificate_internal_ad_passphrase.id
  secret_string = try(file("${local.certificates_path}/internal-ad/${var.int_ad_fqdn}.passphrase.txt"), data.aws_secretsmanager_secret_version.certificate_internal_ad_passphrase_current.secret_string)
}
