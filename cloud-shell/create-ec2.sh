#!/bin/bash

set -euo pipefail

# ============================================================
# Laravel Apache + Nginx
# AWS EC2 Creation Script
# ============================================================

# -----------------------------
# Configuration
# -----------------------------

AWS_REGION="${AWS_REGION:-ap-south-1}"

KEY_NAME="laravel-apache-nginx-key"
SG_NAME="laravel-apache-nginx-sg"
INSTANCE_NAME="Laravel-Apache-Nginx"

INSTANCE_TYPE="t3.small"

# Change this to your own public IP/CIDR for better SSH security.
SSH_CIDR="${SSH_CIDR:-$(curl -fsS https://checkip.amazonaws.com)/32}"
WEB_CIDR="${WEB_CIDR:-0.0.0.0/0}"

echo "=============================================="
echo " Laravel AWS EC2 Deployment"
echo "=============================================="
echo
echo "Region       : $AWS_REGION"
echo "Instance     : $INSTANCE_TYPE"
echo "Key Pair     : $KEY_NAME"
echo "SecurityGrp  : $SG_NAME"
echo

export AWS_DEFAULT_REGION="$AWS_REGION"

# -----------------------------
# Check AWS authentication
# -----------------------------

echo "[1/8] Checking AWS authentication..."

aws sts get-caller-identity > /dev/null

echo "AWS authentication: OK"

# -----------------------------
# Find default VPC
# -----------------------------

echo
echo "[2/8] Finding default VPC..."

VPC_ID=$(aws ec2 describe-vpcs \
    --filters "Name=is-default,Values=true" \
    --query 'Vpcs[0].VpcId' \
    --output text)

if [ "$VPC_ID" = "None" ] || [ -z "$VPC_ID" ]; then
    echo "ERROR: No default VPC found."
    echo "Create/select a VPC and subnet before running this script."
    exit 1
fi

echo "VPC: $VPC_ID"

# -----------------------------
# Find default subnet
# -----------------------------

echo
echo "[3/8] Finding default subnet..."

SUBNET_ID=$(aws ec2 describe-subnets \
    --filters \
        "Name=vpc-id,Values=$VPC_ID" \
        "Name=default-for-az,Values=true" \
    --query 'Subnets[0].SubnetId' \
    --output text)

if [ "$SUBNET_ID" = "None" ] || [ -z "$SUBNET_ID" ]; then
    echo "ERROR: No default subnet found."
    exit 1
fi

echo "Subnet: $SUBNET_ID"

# -----------------------------
# Find latest Ubuntu 24.04 LTS
# -----------------------------

echo
echo "[4/8] Finding latest Ubuntu 24.04 LTS AMI..."

AMI_ID=$(aws ec2 describe-images \
    --owners 099720109477 \
    --filters \
        "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" \
        "Name=state,Values=available" \
        "Name=root-device-type,Values=ebs" \
        "Name=virtualization-type,Values=hvm" \
    --query 'sort_by(Images,&CreationDate)[-1].ImageId' \
    --output text)

if [ "$AMI_ID" = "None" ] || [ -z "$AMI_ID" ]; then
    echo "ERROR: Ubuntu 24.04 AMI not found."
    exit 1
fi

echo "AMI: $AMI_ID"

# -----------------------------
# Create key pair
# -----------------------------

echo
echo "[5/8] Checking EC2 key pair..."

if aws ec2 describe-key-pairs \
    --key-names "$KEY_NAME" \
    >/dev/null 2>&1; then

    echo "Key pair already exists: $KEY_NAME"
    echo "Existing private key will NOT be downloaded again."

else

    echo "Creating key pair: $KEY_NAME"

    aws ec2 create-key-pair \
        --key-name "$KEY_NAME" \
        --key-type ed25519 \
        --key-format pem \
        --query 'KeyMaterial' \
        --output text > "${KEY_NAME}.pem"

    chmod 400 "${KEY_NAME}.pem"

    echo "Private key saved as:"
    echo "${KEY_NAME}.pem"
fi

# -----------------------------
# Create Security Group
# -----------------------------

echo
echo "[6/8] Creating Security Group..."

SG_ID=$(aws ec2 describe-security-groups \
    --filters \
        "Name=group-name,Values=$SG_NAME" \
        "Name=vpc-id,Values=$VPC_ID" \
    --query 'SecurityGroups[0].GroupId' \
    --output text)

if [ "$SG_ID" = "None" ] || [ -z "$SG_ID" ]; then

    SG_ID=$(aws ec2 create-security-group \
        --group-name "$SG_NAME" \
        --description "Laravel Apache Nginx application server" \
        --vpc-id "$VPC_ID" \
        --query 'GroupId' \
        --output text)

    echo "Created Security Group: $SG_ID"

else

    echo "Security Group already exists: $SG_ID"

fi

# -----------------------------
# Security Group Rules
# -----------------------------

echo
echo "Configuring Security Group rules..."

add_rule() {

    local PORT="$1"
    local CIDR="$2"
    local DESCRIPTION="$3"

    if aws ec2 describe-security-groups \
        --group-ids "$SG_ID" \
        --query "SecurityGroups[0].IpPermissions[?FromPort==\`${PORT}\` && ToPort==\`${PORT}\` && IpProtocol=='tcp']" \
        --output text | grep -q "$PORT"; then

        echo "Port $PORT already configured."

    else

        aws ec2 authorize-security-group-ingress \
            --group-id "$SG_ID" \
            --protocol tcp \
            --port "$PORT" \
            --cidr "$CIDR" \
            >/dev/null 2>&1 || true

        echo "Port $PORT configured: $DESCRIPTION"
    fi
}

# SSH: restrict to the administrator's IP.
add_rule 22 "$SSH_CIDR" "SSH"

# Public web/application ports.
add_rule 80 "$WEB_CIDR" "HTTP"
add_rule 8080 "$WEB_CIDR" "Existing WordPress Nginx"
add_rule 8081 "$WEB_CIDR" "Laravel Apache"
add_rule 8082 "$WEB_CIDR" "Laravel Nginx"

# -----------------------------
# Launch EC2
# -----------------------------

echo
echo "[7/8] Launching EC2 instance..."

INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --instance-type "$INSTANCE_TYPE" \
    --key-name "$KEY_NAME" \
    --security-group-ids "$SG_ID" \
    --subnet-id "$SUBNET_ID" \
    --associate-public-ip-address \
    --tag-specifications \
    "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]" \
    --query 'Instances[0].InstanceId' \
    --output text)

echo "Instance ID: $INSTANCE_ID"

# -----------------------------
# Wait for running state
# -----------------------------

echo
echo "[8/8] Waiting for EC2 instance..."

aws ec2 wait instance-running \
    --instance-ids "$INSTANCE_ID"

PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids "$INSTANCE_ID" \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)

echo
echo "=============================================="
echo " EC2 CREATED SUCCESSFULLY"
echo "=============================================="
echo
echo "Instance ID : $INSTANCE_ID"
echo "Public IP   : $PUBLIC_IP"
echo "Region      : $AWS_REGION"
echo "Instance    : $INSTANCE_TYPE"
echo
echo "SSH command:"
echo
echo "ssh -i ${KEY_NAME}.pem ubuntu@${PUBLIC_IP}"
echo
echo "=============================================="
