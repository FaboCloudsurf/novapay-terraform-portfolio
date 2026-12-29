---
name: tf-change
description: Use for any change to NovaPay's infrastructure through Terraform.
---

# Changing NovaPay's infrastructure through Terraform

## Steps
1. Change the code in novapay-cloud-devops/infra.
2. Save a plan to infra/change.tfplan (the repo ignores *.tfplan).
3. Show the plan in plain words, with Terraform's summary line.
4. Wait for the human's OK, and stop if the answer is no.
5. Apply exactly that saved plan.
   Delete infra/change.tfplan after the apply, because it can hold the server's user data.
6. Verify in AWS and in the app.
7. Commit on the current branch.

## Report
Every run ends with five lines, each starting with its label, nothing before or after them:
Change: …
Plan: …
Approved by: …
Applied: …
Verified: …
