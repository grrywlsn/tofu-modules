# scaleway-transactional-email

Terraform module to send transactional email via Scaleway.

## Optional webhook

`webhook_event_types` is empty by default and then creates nothing. One or more event types activate Messaging and Queuing SNS in the provider project, create one topic named after the domain (`mail.nvite.me` becomes `mail-nvite-me`), and attach one TEM webhook that publishes every listed event to that topic.

```hcl
webhook_event_types = [
  "email_dropped",
  "email_mailbox_not_found",
]
```

The topic ARN is `sns_topic_arn`. The same apply creates one queue, subscribes the topic to it, and writes a Secrets Manager secret named `tem--<topic>` (`sns_credentials_secret_id`) whose version is JSON:

```json
{
  "topic_arn": "...",
  "queue_url": "...",
  "sqs_access_key": "...",
  "sqs_secret_key": "..."
}
```

The queue hides a received message from other consumers for 60 seconds. A message that is received 5 times without being deleted moves to a dead-letter queue. Pods use the receive-only keys to pull. The SNS keys that create the topic stay in Terraform state.

## MNQ namespace reuse across stacks

SNS and SQS namespace activations are project-level singletons — only one can exist per project and region. The first stack in a project that enables webhooks creates them (the default, `create_mnq_namespaces = true`). Every subsequent stack in the same project must set `create_mnq_namespaces = false` so the module looks up the existing activations via data sources instead of trying to create them again (which fails with `409 Conflict: resource MnqSNSNamespace/MnqSQSNamespace already exists`).

```hcl
# First stack in the project — creates the namespace activations
module "tem_first" {
  source             = "..."
  email_domain_name  = "mail.example.com"
  webhook_event_types = ["email_dropped"]
  # create_mnq_namespaces defaults to true
}

# Second stack in the same project — reuses the existing activations
module "tem_second" {
  source                 = "..."
  email_domain_name      = "notifications.example.com"
  webhook_event_types    = ["email_dropped"]
  create_mnq_namespaces  = false
}
```

Each stack still gets its own uniquely-named topic, queues, credentials, and Secrets Manager secret (all derived from `email_domain_name`). Only the namespace activations are shared.
