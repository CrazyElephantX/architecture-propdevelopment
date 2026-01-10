#!/bin/bash
# deploy-services.sh - Развертывание 4 сервисов с метками для NetworkPolicy

echo "Подготовка Minikube"

# 1. Подготовка Minikube
minikube start
kubectl create ns propdevelopment
kubectl config set-context --current --namespace=propdevelopment

echo "Подготовка Minikube"

echo "Развертывание сервисов PropDevelopment..."

# 2. Развертывание сервисов PropDevelopment
# 2.1 Front-end
kubectl run front-end-app \
  --image=nginx \
  --labels="role=front-end" \
  --expose \
  --port=80 \
  --overrides='{"spec":{"containers":[{"name":"nginx","ports":[{"containerPort":80}]}]}}' \
  --restart=Never

# 2.2 Back-end API  
kubectl run back-end-api-app \
  --image=nginx \
  --labels="role=back-end-api" \
  --expose \
  --port=80 \
  --overrides='{"spec":{"containers":[{"name":"nginx","ports":[{"containerPort":80}]}]}}' \
  --restart=Never

# 2.3 Admin Front-end
kubectl run admin-front-end-app \
  --image=nginx \
  --labels="role=admin-front-end" \
  --expose \
  --port=80 \
  --overrides='{"spec":{"containers":[{"name":"nginx","ports":[{"containerPort":80}]}]}}' \
  --restart=Never

# 2.4 Admin Back-end API
kubectl run admin-back-end-api-app \
  --image=nginx \
  --labels="role=admin-back-end-api" \
  --expose \
  --port=80 \
  --overrides='{"spec":{"containers":[{"name":"nginx","ports":[{"containerPort":80}]}]}}' \
  --restart=Never

echo "Сервисы развернуты!"

# 3. Применить политики
echo "Применить политики"
kubectl apply -f non-admin-api-allow.yaml
echo "Политики применены"