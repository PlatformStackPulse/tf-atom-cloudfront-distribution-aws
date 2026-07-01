# Unit Tests for tf-atom-cloudfront-distribution-aws
#
# These tests use a mock AWS provider — no real AWS calls are made and no
# credentials are required. Assertions target plan-KNOWN values only
# (the tf-label id string, resource-count length, input pass-throughs) —
# never computed arn/id/domain_name, which are unknown under a mock provider.
#
# Run:         terraform test -test-directory=tests/unit
# Run verbose: terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  # tf-label context (required for module.this.id / tags)
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Module-required inputs
  origins = [
    {
      domain_name = "example-bucket.s3.amazonaws.com"
      origin_id   = "s3-origin"
    }
  ]

  default_cache_behavior = {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "s3-origin"
    viewer_protocol_policy = "redirect-to-https"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates the distribution when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_cloudfront_distribution.this) == 1
    error_message = "Expected exactly one CloudFront distribution when enabled"
  }

  assert {
    condition     = output.enabled == true
    error_message = "Expected the module to report enabled = true"
  }

  assert {
    condition     = aws_cloudfront_distribution.this[0].comment == "eg-test-thing"
    error_message = "Expected the distribution comment to equal the tf-label id 'eg-test-thing'"
  }

  assert {
    condition     = aws_cloudfront_distribution.this[0].enabled == true
    error_message = "Expected the distribution to be enabled by default"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_cloudfront_distribution.this) == 0
    error_message = "Expected no CloudFront distribution when enabled = false"
  }

  assert {
    condition     = output.id == null
    error_message = "Expected id output to be null when the module is disabled"
  }

  assert {
    condition     = output.arn == null
    error_message = "Expected arn output to be null when the module is disabled"
  }
}
