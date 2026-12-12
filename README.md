# Garment Production Tracker on AWS (Serverless)

The same small order-tracking app, built a third way: **with no servers to manage**. A web page on S3 talks to API Gateway, which runs a Python Lambda function that reads and writes orders in DynamoDB. Everything is created with Terraform.

This is part of a set of three projects that build the same app in different ways:

| Version | Repo | How the app runs |
|---|---|---|
| 1. EC2 | [garment-tracker-aws](https://github.com/mohamedkaif071/garment-tracker-aws) | Servers (EC2) in a 3-tier network |
| 2. Containers | [garment-tracker-ecs](https://github.com/mohamedkaif071/garment-tracker-ecs) | Docker containers on ECS Fargate |
| 3. Serverless | this repo | Lambda + API Gateway + DynamoDB |

![The app running](docs/app-screenshot.png)

## How it works

![Architecture diagram](docs/architecture.svg)

```
Browser --> S3 website (the page) --> API Gateway --> Lambda (Python) --> DynamoDB
```

- **S3** serves one static HTML page.
- **API Gateway** (HTTP API) gives the Lambda function a public web address.
- **Lambda** saves an order (POST) or lists all orders (GET).
- **DynamoDB** stores one item per order, keyed by the order number. Saving an order with an existing number replaces that order.
- The Lambda's IAM role can only use this one table (and write its own logs).

## What it shows

- Serverless design on AWS: S3, API Gateway, Lambda, DynamoDB
- Least-privilege IAM: the function's role is limited to one table
- Infrastructure as code with Terraform: 15 resources, no manual steps
- The API address is passed into the web page by Terraform, so nothing is copied by hand

## Files

| File | What it creates |
|---|---|
| `main.tf` | Provider settings and the project name prefix |
| `dynamodb.tf` | The orders table (pay per request) |
| `lambda.tf` | The Lambda function, its IAM role, the table-only policy, and its log group (kept 14 days) |
| `api.tf` | The HTTP API, route, stage, and permission for it to call the function |
| `website.tf` | The S3 bucket, public-read rule, website settings, and the page |
| `outputs.tf` | Prints the website and API addresses |
| `src/lambda_function.py` | The function code |
| `web/index.html.tpl` | The page (Terraform fills in the API address) |
| `.github/workflows/check.yml` | Pull request and `main` checks: format, validate, plan |

## Deploy it yourself

You need an AWS account and Terraform. AWS CloudShell has the AWS CLI already.

```bash
git clone https://github.com/mohamedkaif071/garment-tracker-serverless.git
cd garment-tracker-serverless
terraform init
terraform apply
```

When it finishes, open the `website_url` it prints. To remove everything:

```bash
terraform destroy
```

## Automatic checks

Every pull request, and every change to `main`, runs a GitHub Actions workflow: `terraform fmt -check`, `terraform init`, `terraform validate`, then `terraform plan` against AWS. The plan runs with a read-only AWS role that GitHub assumes through OpenID Connect, so no AWS keys are stored in GitHub, and the role's trust rule only allows this repo's pull requests and `main` branch. The workflow only checks the code; it does not deploy.

## What I tested

- Built every piece by hand first (DynamoDB table, IAM role, Lambda, API Gateway, S3 website) to understand each one, then rebuilt it all with Terraform
- Deployed from a fresh clone of this repo in CloudShell with `terraform apply` (14 resources), then re-tested after adding the Lambda log group (15 resources)
- Saved an order through the web page and saw it appear in the table, using the Terraform-built site
- Opened a pull request and the checks passed (format, validate, plan), then passed again on `main` after the merge
- Ran `terraform destroy` (15 resources destroyed, including the log group), then listed the tables, functions, APIs, buckets, roles and log groups in the account to check that nothing from the project was left

## Known limits

- The page is served over plain HTTP from an S3 website endpoint. A CloudFront distribution would add HTTPS.
- The API has no sign-in: anyone with the address can read and add orders. Amazon Cognito or an API authorizer would fix this.
- CORS allows any origin (`*`), and the bucket is public by design, because it only holds the public web page.
- Terraform state is stored locally, not in a remote backend.
- Deployment is still run by hand: the pipeline checks the code but does not run `terraform apply`.
- Order numbers are not checked for duplicates, so reusing a number overwrites that order.
- I have not measured what this costs to run. There are no hourly servers: Lambda, API Gateway and DynamoDB charge per request.
