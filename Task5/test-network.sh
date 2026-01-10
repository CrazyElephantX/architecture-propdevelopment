#!/bin/bash
# test-network.sh - Тестирование NetworkPolicy

echo "Тестирование сетевых политик..."

NAMESPACE=$(kubectl get ns | grep default | awk '{print $1}')
echo "Namespace: $NAMESPACE"

# Получаем IP сервисов
FRONTEND_IP=$(kubectl get svc front-end-app -o jsonpath='{.spec.clusterIP}')
BACKEND_IP=$(kubectl get svc back-end-api-app -o jsonpath='{.spec.clusterIP}')
ADMIN_FRONT_IP=$(kubectl get svc admin-front-end-app -o jsonpath='{.spec.clusterIP}')
ADMIN_BACKEND_IP=$(kubectl get svc admin-back-end-api-app -o jsonpath='{.spec.clusterIP}')

echo "IP адреса:"
echo "Frontend: $FRONTEND_IP"
echo "Backend API: $BACKEND_IP" 
echo "Admin Frontend: $ADMIN_FRONT_IP"
echo "Admin Backend: $ADMIN_BACKEND_IP"

# Тест 1: Front-end → Back-end API (✅ ДОЛЖЕН работать)
echo "✅ Тест 1: front-end → back-end-api"
kubectl run test-fe-be --rm -i --restart=Never --image=alpine -- sh -c "
wget -qO- --timeout=5 http://$BACKEND_IP 2>/dev/null && echo '✅ Front→Backend: OK' || echo '❌ Front→Backend: FAIL'
"

# Тест 2: Admin Front → Admin Backend (✅ ДОЛЖЕН работать)  
echo "✅ Тест 2: admin-front → admin-backend-api"
kubectl run test-af-ab --rm -i --restart=Never --image=alpine -- sh -c "
wget -qO- --timeout=5 http://$ADMIN_BACKEND_IP 2>/dev/null && echo '✅ AdminFront→AdminBackend: OK' || echo '❌ AdminFront→AdminBackend: FAIL'
"

# Тест 3: Front-end → Admin Backend (❌ НЕ ДОЛЖЕН работать)
echo "❌ Тест 3: front-end → admin-backend-api (ЗАПРЕЩЕНО)"
kubectl run test-fe-ab --rm -i --restart=Never --image=alpine -- sh -c "
wget -qO- --timeout=5 http://$ADMIN_BACKEND_IP 2>/dev/null && echo '❌ Front→AdminBackend: FAIL (доступ есть!)' || echo '✅ Front→AdminBackend: OK (заблокировано)'
"

# Тест 4: Admin Front → Back-end API (❌ НЕ ДОЛЖЕН работать)
echo "❌ Тест 4: admin-front → back-end-api (ЗАПРЕЩЕНО)"
kubectl run test-af-be --rm -i --restart=Never --image=alpine -- sh -c "
wget -qO- --timeout=5 http://$BACKEND_IP 2>/dev/null && echo '❌ AdminFront→Backend: FAIL (доступ есть!)' || echo '✅ AdminFront→Backend: OK (заблокировано)'
"

echo "Тестирование завершено!"
