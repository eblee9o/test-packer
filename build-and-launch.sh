 #!/bin/bash
 ARTIFACT=`packer build -machine-readable packer-example.json |awk -F, '$0 ~/artifact,0,id/ {print $6}'`
 AMI_ID=`echo $ARTIFACT | cut -d ':' -f2`
 echo 'variable "AMI_ID" { default = "'${AMI_ID}'" }' > amivar.tf


 terraform init
 terraform apply

############# gpt edit


#!/usr/bin/env bash
# build-and-launch.sh (bash 전용)

# set -euo pipefail
# 
# # ---------- helpers ----------
# log() { printf "\n[%s] %s\n" "$(date +'%F %T')" "$*"; }
# die() { echo "❌ $*" >&2; exit 1; }
# 
# # bash로 실행 중인지 확인 (sh로 실행 방지)
# if [ -z "${BASH_VERSION:-}" ]; then
#   die "이 스크립트는 bash 전용입니다. 'bash build-and-launch.sh' 로 실행하세요."
# fi
# 
# # 필수 도구 확인
# for cmd in packer terraform awk cut tee; do
#   command -v "$cmd" >/dev/null 2>&1 || die "'$cmd' 명령을 찾을 수 없습니다. 설치 후 다시 시도하세요."
# done
# 
# # 리전 안내 (동일 리전 권장)
# if command -v aws >/dev/null 2>&1; then
#   AWS_REGION_SHOW="${AWS_REGION:-${AWS_DEFAULT_REGION:-unset}}"
#   log "AWS Region: ${AWS_REGION_SHOW}"
#   if [ "$AWS_REGION_SHOW" = "unset" ]; then
#     echo "ℹ️  AWS_REGION/AWS_DEFAULT_REGION 가 설정되지 않았습니다. Packer/Terraform의 리전이 서로 다르면 실패합니다."
#   fi
# fi
# 
# PACKER_TEMPLATE="packer-example.json"
# [ -f "$PACKER_TEMPLATE" ] || die "Packer 템플릿 파일이 없습니다: $PACKER_TEMPLATE"
# 
# # ---------- 1) Packer Build ----------
# LOG="build.log"
# log "Packer 빌드 시작..."
# # machine-readable 출력 저장
# # (일부 packer 플러그인은 stderr로도 출력하므로 2>&1)
# packer build -machine-readable "$PACKER_TEMPLATE" 2>&1 | tee "$LOG" >/dev/null
# 
# # ---------- 2) AMI ID 파싱 ----------
# # 표준 라인 예: timestamp,ui,artifact,0,id,ap-northeast-2:ami-0abc1234...
# ARTIFACT_LINE="$(awk -F, '/artifact,0,id/ {print; exit}' "$LOG" || true)"
# 
# if [[ -z "${ARTIFACT_LINE:-}" ]]; then
#   # fallback: artifact,id (빌더 인덱스가 다른 경우)
#   ARTIFACT_LINE="$(awk -F, '/artifact,.*id/ {print; exit}' "$LOG" || true)"
# fi
# 
# [[ -n "${ARTIFACT_LINE:-}" ]] || die "Packer 출력에서 artifact id 라인을 찾지 못했습니다. ($LOG 확인)"
# 
# # 쉼표 기준 6번째 필드(REGION:AMI) → 콜론으로 AMI만 추출
# FIELD="$(echo "$ARTIFACT_LINE" | awk -F, '{print $6}')"
# AMI_ID="$(echo "$FIELD" | cut -d':' -f2)"
# 
# # 추가 안전장치: 다른 위치에 있는 경우까지 대비
# if [[ -z "$AMI_ID" || ! "$AMI_ID" =~ ^ami-([0-9a-f]{8,}|[0-9a-f]{17})$ ]]; then
#   # 콜론 오른쪽에서 ami- 패턴 직접 탐색
#   AMI_ID="$(echo "$ARTIFACT_LINE" | grep -o 'ami-[0-9a-f]\{8,17\}' || true)"
# fi
# 
# [[ -n "$AMI_ID" ]] || die "AMI_ID 파싱 실패. 라인: $ARTIFACT_LINE"
# log "✅ Built AMI: $AMI_ID"
# 
# # ---------- 3) Terraform ----------
# log "Terraform 초기화..."
# terraform init -upgrade
# 
# log "Terraform 적용 시작..."
# terraform apply -auto-approve -var="AMI_ID=${AMI_ID}"
# 
# log "완료 🎉"
# 
# 
