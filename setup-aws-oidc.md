# AWS OIDC Setup for Pulumi ESC

This guide will help you set up AWS OIDC authentication for Pulumi ESC.

## Step 1: Create IAM OIDC Provider and Role in AWS

You need to create an IAM OIDC provider and role in your AWS account. Here are two options:

### Option A: Using AWS Console

1. **Create OIDC Provider:**
   - Go to IAM → Identity providers → Add provider
   - Provider type: OpenID Connect
   - Provider URL: `https://api.pulumi.com/oidc`
   - Audience: `mcauchy-org`
   - Click "Add provider"

2. **Create IAM Role:**
   - Go to IAM → Roles → Create role
   - Trusted entity type: Web identity
   - Identity provider: Select the OIDC provider you just created (`api.pulumi.com/oidc`)
   - Audience: `mcauchy-org`
   - Click Next
   - Add permissions: `AmazonDynamoDBFullAccess` (or create a custom policy with minimal permissions)
   - Role name: `pulumi-esc-role`
   - Click "Create role"

3. **Note the Role ARN:**
   - After creating the role, copy the Role ARN (it should look like: `arn:aws:iam::354918379455:role/pulumi-esc-role`)

### Option B: Using AWS CLI

Run these commands in your terminal (requires AWS CLI configured):

```bash
# Create OIDC provider
aws iam create-open-id-connect-provider \
  --url https://api.pulumi.com/oidc \
  --client-id-list mcauchy-org \
  --thumbprint-list 9e99a48a9960b14926bb7f3b02e22da2b0ab7280

# Create trust policy file
cat > trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::354918379455:oidc-provider/api.pulumi.com/oidc"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "api.pulumi.com/oidc:aud": "mcauchy-org"
        }
      }
    }
  ]
}
EOF

# Create IAM role
aws iam create-role \
  --role-name pulumi-esc-role \
  --assume-role-policy-document file://trust-policy.json

# Attach DynamoDB policy
aws iam attach-role-policy \
  --role-name pulumi-esc-role \
  --policy-arn arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess
```

## Step 2: Create Pulumi ESC Environment

After setting up the AWS OIDC provider and role, create the ESC environment:

```bash
# Create the environment
pulumi env init mcauchy-org/aws-dev

# Set the environment definition
pulumi env edit mcauchy-org/aws-dev
```

Then paste the contents of `esc-aws-dev.yaml` into the editor.

Or use the CLI to set it directly:

```bash
pulumi env set mcauchy-org/aws-dev --file esc-aws-dev.yaml
```

## Step 3: Configure Stack to Use ESC Environment

```bash
pulumi config env add mcauchy-org/aws-dev --stack dev
```

## Step 4: Test the Configuration

```bash
# Open the environment to test credentials
pulumi env open mcauchy-org/aws-dev

# Or test with the stack
pulumi preview --stack dev
```

## Step 5: Configure GitHub Actions

Add the `PULUMI_ACCESS_TOKEN` secret to your GitHub repository:

1. Go to your repository settings
2. Navigate to Secrets and variables → Actions
3. Click "New repository secret"
4. Name: `PULUMI_ACCESS_TOKEN`
5. Value: Your Pulumi access token (get it from https://app.pulumi.com/account/tokens)

The GitHub Actions workflow is already configured to use ESC environments automatically through the Pulumi stack configuration.
