# 功能实现
- 多会话之间实现了隔离
  - 根据会话id（curId）
- 单个会话实现了记忆（上下文贯通）
  - ChatMessage的maxMessage(int n)置上下文长度
  - n-1为上文的对话长度，一次对话的形式（一问一答）为1
  
# XCT AI Application
用基于 Spring AI 和 Amazon Bedrock Claude 3 的打造自己的网页ai聊天对话应用。
也可以使用其他大模型ai，或者自己搭建ai，基于SpringAi来访问大模型

## 环境要求
- Java 17+
- Maven 3.6+
- AWS 账户和 Bedrock 访问权限
- Bedrock Apikey
  - access-key: ${AWS_ACCESS_KEY_ID}        
  - secret-key: ${AWS_SECRET_ACCESS_KEY}
- IAM accesskeys
  - bedrock权限角色
        

## 设置步骤
### 1. AWS 配置
```bash
# 设置环境变量
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
```

### 2. AWS Bedrock 模型权限
1. 登录 [AWS Bedrock 控制台](https://console.aws.amazon.com/bedrock/)
2. 进入 "Model access" 页面
3. 启用 Claude 3 Haiku 模型权限

### 3. 构建和运行
```bash
# 清理和构建
mvn clean compile

# 运行应用
mvn spring-boot:run

# 或者打包后运行
mvn package
java -jar target/xctai-0.0.1-SNAPSHOT.jar
```

### 4.测试 API
#### 聊天测试
```bash
# GET 请求
curl "http://localhost:8080/api/chat?prompt=Hello"
# POST 请求
html default post request
```

## 项目结构
- src/
- ├── main/
- │   ├── java/
- │   │   └── com/xct/ai/
- │   │       ├── XctaiApplication.java      # 主启动类
- │   │       ├── config/
- │   │       │   └── CommonConfig.java        # 配置类
- │   │       └── controller/
- │   │           └── ChatController.java    # REST 控制器
- │   └── resources/
- │       └── application.yml                # 配置文件
- └── test/

## 常见问题
### 1. 启动失败
- 检查 AWS 凭证是否正确设置
- 确认 Bedrock 权限已开启
- 查看控制台日志

### 2. 聊天请求失败
- 检查网络连接
- 确认模型 ID 是否正确
- 查看错误日志

### 3. 依赖问题
```bash
# 清理依赖缓存
mvn dependency:purge-local-repository
mvn clean compile
```

## 配置说明

### 支持的模型
- `anthropic.claude-3-haiku-20240307-v1:0` (推荐，成本较低)
- `anthropic.claude-3-sonnet-20240229-v1:0`
- `anthropic.claude-3-5-sonnet-20240620-v1:0`

### 参数调整
在 `application.yml` 中调整：
- `temperature`: 0.0-1.0 (创造性)
- `max-tokens`: 最大输出长度
- `model`: 使用的模型版本
也可以在chatClient的options里面设置ChatOption参数
- 在ChatControl或CommonConfig里面调整ChatClient的ChatOption参数
- getMaxTokens() { return 最大输出长度; }
- getTemperature() { return 0.0-1.0 (创造性); }
- getModel() { return "使用的模型版本";