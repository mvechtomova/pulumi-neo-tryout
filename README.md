# DynamoDB Infrastructure with Pulumi

This repository contains Pulumi infrastructure as code for deploying a DynamoDB table on AWS.

## Infrastructure Overview

The project deploys:
- **DynamoDB Table** with:
  - Pay-per-request billing mode (cost-effective for variable workloads)
  - Server-side encryption enabled
  - Point-in-time recovery enabled
  - Proper tagging for resource management

## Prerequisites

1. **Pulumi Account**: Sign up at https://app.pulumi.com
2. **AWS Account**: Account ID `354918379455`
3. **GitHub Repository**: This repository
4. **AWS CLI**: For initial OIDC setup

## Setup Instructions

### Step 1: Set Up AWS OIDC Authentication

To enable secure, temporary credentials for Pulumi, you need to set up AWS OIDC:

#### Option A: Automated Setup (Recommended)

If you have AWS CLI configured with appropriate permissions:

```bash
./setup-oidc.sh
```

#### Option B: Manual Setup

Follow the detailed instructions in [setup-aws-oidc.md](./setup-aws-oidc.md)

### Step 2: Create Pulumi ESC Environment

After setting up AWS OIDC, create the Pulumi ESC environment:

```bash
# Create the environment
pulumi env init mcauchy-org/aws-dev

# Set the environment configuration
pulumi env set mcauchy-org/aws-dev --file esc-aws-dev.yaml
```

### Step 3: Configure the Stack

Link the ESC environment to your stack:

```bash
# Select the dev stack
pulumi stack select dev

# Add the ESC environment
pulumi config env add mcauchy-org/aws-dev
```

### Step 4: Test Locally

```bash
# Install dependencies
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Run a preview
pulumi preview
```

### Step 5: Configure GitHub Actions

1. Go to your repository settings: https://github.com/mvechtomova/pulumi-neo-tryout/settings/secrets/actions
2. Click "New repository secret"
3. Add `PULUMI_ACCESS_TOKEN`:
   - Name: `PULUMI_ACCESS_TOKEN`
   - Value: Get your token from https://app.pulumi.com/account/tokens
4. Click "Add secret"

### Step 6: Deploy

Once everything is configured:

1. Create a pull request with your changes
2. GitHub Actions will automatically run `pulumi preview`
3. Review the preview in the PR comments
4. Merge the PR to deploy (GitHub Actions will run `pulumi up`)

## Project Structure

```
.
├── __main__.py              # Main Pulumi program (DynamoDB table)
├── Pulumi.yaml              # Pulumi project configuration
├── Pulumi.dev.yaml          # Stack configuration for dev environment
├── requirements.txt         # Python dependencies
├── esc-aws-dev.yaml        # Pulumi ESC environment configuration
├── setup-oidc.sh           # Automated OIDC setup script
├── setup-aws-oidc.md       # Detailed OIDC setup instructions
└── .github/
    └── workflows/
        └── pulumi.yml      # GitHub Actions CI/CD pipeline

```

## Outputs

After deployment, the following outputs are available:

- `table_name`: The name of the DynamoDB table
- `table_arn`: The ARN of the DynamoDB table

View outputs with:
```bash
pulumi stack output
```

## CI/CD Pipeline

The GitHub Actions workflow automatically:
- Runs `pulumi preview` on pull requests
- Runs `pulumi up` when changes are merged to main
- Posts preview results as PR comments

## Security Notes

- Uses OIDC for temporary AWS credentials (no long-lived access keys)
- DynamoDB table has encryption at rest enabled
- Point-in-time recovery enabled for data protection
- Minimal IAM permissions following least privilege principle

## Troubleshooting

### "No AWS credentials" error

Make sure you've completed Steps 1-3 to set up AWS OIDC and link the ESC environment.

### GitHub Actions failing

Ensure you've added the `PULUMI_ACCESS_TOKEN` secret to your repository (Step 5).

### OIDC setup issues

Check that:
- Your AWS account ID is correct (354918379455)
- You have IAM permissions to create OIDC providers and roles
- The Pulumi organization name is correct (mcauchy-org)

## Additional Resources

- [Pulumi Documentation](https://www.pulumi.com/docs/)
- [Pulumi ESC Documentation](https://www.pulumi.com/docs/esc/)
- [AWS DynamoDB Documentation](https://docs.aws.amazon.com/dynamodb/)
- [Pulumi AWS Provider](https://www.pulumi.com/registry/packages/aws/)
