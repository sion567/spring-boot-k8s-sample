#!/bin/bash

# 配置变量
APP_NAME="my-spring-app"
VERSION="1.0.0"
NAMESPACE="default"

# 1. 部署基础设施 (MySQL)
echo "🗄️ Deploying Infrastructure (MySQL)..."
kubectl apply -k infrastructure/mysql/overlays/test

# 4. 等待 MySQL 就绪 (生产环境建议增加此步骤)
echo "⏳ Waiting for MySQL to be ready..."
kubectl rollout status statefulset/mysql --timeout=60s

# 5. 部署应用本体 (使用 Kustomize 注入镜像版本)
echo "🚀 Deploying Application..."
cd deploy/overlays/test
kustomize edit set image my-app-image=${IMAGE_NAME}
kubectl apply -k .

echo "✅ Deployment finished!"
echo "Check status: kubectl get pods -l app=${APP_NAME}"
