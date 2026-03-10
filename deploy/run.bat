@echo off
SETLOCAL Enabledelayedexpansion

:: --- 配置变量 ---
SET APP_NAME=my-spring-app
SET VERSION=1.0.0
SET IMAGE_NAME=%APP_NAME%:%VERSION%

echo ----------------------------------------------------
echo [1/3] 🗄️ Deploying Infrastructure (MySQL)...
kubectl apply -k infrastructure/mysql/overlays/test

echo ----------------------------------------------------
echo [2/3] ⏳ Waiting for MySQL to be ready...
:: 注意：这里对应你之前配置的 StatefulSet 名称
kubectl rollout status statefulset/mysql --timeout=60s

echo ----------------------------------------------------
echo [3/3] 🚀 Deploying Application...
:: 进入目录以执行 kustomize
pushd deploy\overlays\test
kustomize edit set image my-app-image=%IMAGE_NAME%
kubectl apply -k .
popd

echo ----------------------------------------------------
echo ✅ Deployment finished!
echo Check status: kubectl get pods -l app=%APP_NAME%
pause
