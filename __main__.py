"""An AWS Python Pulumi program for DynamoDB"""

import pulumi
import pulumi_aws as aws

# Create a DynamoDB table with best practices
table = aws.dynamodb.Table(
    "app-table",
    attributes=[
        {
            "name": "id",
            "type": "S",  # String type
        }
    ],
    hash_key="id",
    billing_mode="PAY_PER_REQUEST",  # Cost-effective for variable workloads
    server_side_encryption={
        "enabled": True,  # Enable encryption at rest
    },
    point_in_time_recovery={
        "enabled": True,  # Enable point-in-time recovery for data protection
    },
    tags={
        "Environment": "dev",
        "ManagedBy": "Pulumi",
    },
)

# Export the table name and ARN
pulumi.export("table_name", table.name)
pulumi.export("table_arn", table.arn)
