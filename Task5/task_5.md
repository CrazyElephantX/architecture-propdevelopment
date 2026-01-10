# Task5 - Network Policies PropDevelopment

## 1. Подготовить инфраструктуру
Выполнить скрипт `deploy-services.sh` из папки task5.

## 2. Проверить роли
kubectl get pods,svc -l role
./test-network.sh

### Ожидаемый результат:
✅ Front-end ↔ Back-end API
✅ Admin Front ↔ Admin Back-end API  
❌ Cross-трафик заблокирован