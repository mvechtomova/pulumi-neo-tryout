#!/bin/bash
set -e

ACCOUNT_ID="354918379455"
REGION="eu-west-1"
ORG_NAME="mcauchy-org"
ROLE_NAME="pulumi-esc-role"

echo "Setting up AWS OIDC for Pulumi ESC..."

# Create OIDC provider
echo "Creating OIDC provider..."
aws iam create-open-id-connect-provider \
  --url https://api.pulumi.com/oidc \
  --client-id-list ${ORG_NAME} \
  --thumbprint-list 9e99a48a9960b14926bb7f3b02e22da2b0ab7280 \
  --region ${REGION} 2>&1 || echo "OIDC provider may already exist"

# Create trust policy
cat > /tmp/trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::${ACCOUNT_ID}:oidc-provider/api.pulumi.com/oidc"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "api.pulumi.com/oidc:aud": "${ORG_NAME}"
        }
      }
    }
  ]
}
EOF

# Create IAM role
echo "Creating IAM role..."
aws iam create-role \
  --role-name ${ROLE_NAME} \
  --assume-role-policy-document file:///tmp/trust-policy.json \
  --region ${REGION} 2>&1 || echo "Role may already exist"

# Create custom DynamoDB policy with minimal permissions
cat > /tmp/dynamodb-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:CreateTable",
        "dynamodb:DeleteTable",
        "dynamodb:DescribeTable",
        "dynamodb:DescribeContinuousBackups",
        "dynamodb:DescribeTimeToLive",
        "dynamodb:ListTagsOfResource",
        "dynamodb:TagResource",
        "dynamodb:UntagResource",
        "dynamodb:UpdateTable",
        "dynamodb:UpdateContinuousBackups",
        "dynamodb:UpdateTimeToLive"
      ],
      "Resource": "arn:aws:dynamodb:${REGION}:${ACCOUNT_ID}:table/*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:ListTables"
      ],
      "Resource": "*"
    }
  ]
}
EOF

# Create and attach custom policy
echo "Creating and attaching DynamoDB policy..."
POLICY_ARN=$(aws iam create-policy \
  --policy-name pulumi-dynamodb-policy \
  --policy-document file:///tmp/dynamodb-policy.json \
  --region ${REGION} 2>&1 | grep -o 'arn:aws:iam::[0-9]*:policy/[^"]*' || echo "")

if [ -z "$POLICY_ARN" ]; then
  POLICY_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/pulumi-dynamodb-policy"
  echo "Policy may already exist, using: $POLICY_ARN"
fi

aws iam attach-role-policy \
  --role-name ${ROLE_NAME} \
  --policy-arn ${POLICY_ARN} \
  --region ${REGION} 2>&1 || echo "Policy may already be attached"

echo ""
echo "✅ AWS OIDC setup complete!"
echo ""
echo "Role ARN: arn:aws:iam::${ACCOUNT_ID}:role/${ROLE_NAME}"
echo ""
echo "Next steps:"
echo "1. Create Pulumi ESC environment: pulumi env init ${ORG_NAME}/aws-dev"
echo "2. Set environment config: pulumi env set ${ORG_NAME}/aws-dev --file esc-aws-dev.yaml"
echo "3. Add environment to stack: pulumi config env add ${ORG_NAME}/aws-dev --stack dev"
