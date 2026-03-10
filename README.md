## 编译
### 第一步：把当前终端的 Docker 引擎切换到 Minikube 内部
- Bash
eval $(minikube docker-env)
- powershell
& minikube -p minikube docker-env --shell powershell | Invoke-Expression
- CMD
@FOR /f "tokens=*" %i IN ('minikube -p minikube docker-env --shell cmd') DO @%i

### 第二步：Maven 打包 (生成 target/*.jar)
./mvnw clean package -DskipTests

### 第三步：构建镜像 (注意末尾的点，表示当前目录)
docker build -t my-spring-app:1.0 .
minikube image build -t my-spring-app:1.0 .

minikube image ls --format table | findstr my-spring-app

## Sealed Secrets 
- 准备原始 Secret (本地)
```shell
# 生成一个名为 mysql-pass 的 Secret 声明（切记不要提交到 Git）
kubectl create secret generic mysql-pass \
--from-literal=password='YourRealPassword123' \
--dry-run=client -o yaml > my-secret.yaml
```
- 获取集群公钥 (首次使用)
```shell
kubeseal --fetch-cert > pub-cert.pem
```
- 执行加密
```shell
# 使用本地公钥文件加密：
kubeseal --cert pub-cert.pem --format yaml < my-secret.yaml > my-sealedsecret.yaml
# 直接连接集群加密（需保证 kubectl 已连接）：
kubeseal --format yaml < my-secret.yaml > my-sealedsecret.yaml
```

- 部署与验证
1. 提交到 Git：现在你可以安全地将 my-sealedsecret.yaml 提交到仓库。
2. 部署到集群：
```shell
kubectl apply -f my-sealedsecret.yaml
```
3. 验证解密：集群内的 Controller 会自动监测到该对象，并解密生成一个同名的标准 Secret。
```shell
kubectl get secret mysql-pass -o yaml
```

注意：  
作用域 (Scope)：默认情况下（strict 模式），SealedSecret 必须部署在加密时指定的相同 Namespace 且使用相同 Name，否则无法解密。  
删除原文：加密完成后，务必手动删除本地的 my-secret.yaml 或将其加入 .gitignore。  
备份私钥：私钥存在于集群的 Secret 中（通常在 kube-system 命名空间下），务必离线备份该私钥。如果集群崩溃且没有私钥备份，你所有的加密文件将永久无法还原。


## 部署mysql
```shell
spring-boot-k8s-sample>kubectl apply -k infrastructure/mysql/overlays/test
namespace/test-env created
configmap/mysql-init-config created
secret/mysql-pass created
service/mysql-service created
statefulset.apps/mysql created

spring-boot-k8s-sample>kubectl get pods -n test-env -w
NAME      READY   STATUS              RESTARTS   AGE
mysql-0   0/1     ContainerCreating   0          67s
```

这是 Kubernetes 内部的 DNS 服务发现机制。当你在集群内创建一个 Service 时，K8s 会自动为它生成一个全限定域名（FQDN）。
它的标准格式如下：  
[服务名].[命名空间].svc.[集群后缀]  
1. 拆解这个域名
   mysql-service: 你在 service.yaml 中定义的 metadata.name。
   test-env: 你当前部署该 Service 的 Namespace。
   svc: 固定标识，代表这是一个 Service 资源（区别于 Pod 或其他）。
   cluster.local: K8s 集群的默认域名后缀（通常除非公司内网有特殊定制，否则都是这个）。
2. 在 Minikube 验证这个域名？  
   kubectl exec -it mysql-0 -n test-env -- mysql -h mysql-service -u root -ptest_db_password_123 -e "SELECT 1;"


kubectl apply -k k8s/overlays/test

:: 查看 Pod 列表和状态
kubectl get pods -n test-env

:: 查看启动日志 (如果有多个 Pod，随便挑一个)
kubectl logs -f -l app=my-spring-app -n test-env
kubectl delete pods -l app=my-spring-app -n test-env