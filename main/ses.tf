resource "aws_sesv2_configuration_set" "contact" {
  configuration_set_name = "${local.name}-contact"

  reputation_options {
    reputation_metrics_enabled = true
  }

  sending_options {
    sending_enabled = true
  }

  # AWS returns max_delivery_seconds = 0 when nothing is set, and the provider plans to remove it
  # on every run. Drop this once hashicorp/terraform-provider-aws#51115 is fixed.
  lifecycle {
    ignore_changes = [delivery_options]
  }
}

resource "aws_sesv2_email_identity" "domain" {
  email_identity         = var.domain_name
  configuration_set_name = aws_sesv2_configuration_set.contact.configuration_set_name

  dkim_signing_attributes {
    next_signing_key_length = "RSA_2048_BIT"
  }
}

resource "aws_sesv2_email_identity_mail_from_attributes" "domain" {
  email_identity         = aws_sesv2_email_identity.domain.email_identity
  mail_from_domain       = local.mail_from
  behavior_on_mx_failure = "USE_DEFAULT_VALUE"
}
