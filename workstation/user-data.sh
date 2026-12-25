#!/bin/bash
set -euxo pipefail
CODE_SERVER_PASSWORD='여기를내비밀번호로'
# 부팅 직후에는 네트워크(DNS)가 준비되기 전일 수 있어, 패키지 저장소에 닿을 때까지 재시도
for i in $(seq 1 30); do dnf makecache -q && break; sleep 10; done
dnf install -y git jq unzip python3-pip dnf-plugins-core
# 스왑 2GB: 메모리 부족으로 브라우저 VS Code가 끊기는 것을 방지
fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab
# Terraform 1.17.x (HashiCorp 공식 저장소)
dnf config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
dnf install -y 'terraform-1.17.*'
# tflint
TL=v0.66.0
curl -fsSL -o /tmp/tflint.zip https://github.com/terraform-linters/tflint/releases/download/$TL/tflint_linux_amd64.zip
unzip -o -q /tmp/tflint.zip -d /usr/local/bin
# Checkov (전용 가상환경)
python3 -m venv /opt/checkov && /opt/checkov/bin/pip install -q checkov && ln -sf /opt/checkov/bin/checkov /usr/local/bin/checkov
# Trivy
TV=0.77.0
dnf install -y https://github.com/aquasecurity/trivy/releases/download/v$TV/trivy_${TV}_Linux-64bit.rpm
# code-server (브라우저 VS Code)
CV=$(curl -fsSL https://api.github.com/repos/coder/code-server/releases/latest | jq -r .tag_name | tr -d v)
dnf install -y https://github.com/coder/code-server/releases/download/v$CV/code-server-${CV}-amd64.rpm
mkdir -p /home/ec2-user/.config/code-server
cat > /home/ec2-user/.config/code-server/config.yaml <<CFG
bind-addr: 0.0.0.0:8080
auth: password
password: ${CODE_SERVER_PASSWORD}
cert: false
CFG
echo 'export AWS_REGION=ap-northeast-2 AWS_DEFAULT_REGION=ap-northeast-2' > /etc/profile.d/aws-region.sh
chown -R ec2-user:ec2-user /home/ec2-user/.config
systemctl enable --now code-server@ec2-user
sudo -u ec2-user code-server --install-extension hashicorp.terraform || true
echo done > /var/tmp/workstation-ready
