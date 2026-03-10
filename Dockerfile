# 第一阶段：编译构建
FROM eclipse-temurin:17-jdk-alpine AS builder
WORKDIR /app
# 复制 Maven 核心文件用于缓存依赖
COPY .mvn/ .mvn
COPY mvnw pom.xml ./
# 只有 pom.xml 变化时才会重新下载依赖
RUN ./mvnw dependency:go-offline

# 复制源码并打包
COPY src ./src
RUN ./mvnw clean package -DskipTests

# 第二阶段：运行环境
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# 从构建阶段只拷贝最终的 jar 包
COPY --from=builder /app/target/*.jar app.jar

# 设置 JVM 参数（支持 K8s 资源限制）
ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"

# 暴露端口
EXPOSE 8080

# 启动命令
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
