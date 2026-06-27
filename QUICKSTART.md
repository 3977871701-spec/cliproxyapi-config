# 快速开始（5 分钟）

## 步骤1: 配置账户 (2 分钟)

```bash
cd ~/cliproxyapi-config

# 获取 Claude 凭证
cat ~/.claude/auth.json

# 创建认证文件
cat > auth/claude1.json << JSON
{
  "sessionKey": "YOUR_SESSION_KEY",
  "organizationId": "YOUR_ORG_ID"
}
JSON

# 复制创建多个账户
cp auth/claude1.json auth/claude2.json
# 修改 claude2.json 填入不同账户凭证
```

## 步骤2: 启动服务 (1 分钟)

```bash
./start.sh
```

## 步骤3: 测试连接 (1 分钟)

```bash
./test_api.sh
```

## 步骤4: 集成 Hermes (1 分钟)

在你的 Hermes 配置中添加：

```json
{
  "baseUrl": "http://localhost:8787/v1"
}
```

## 完成！

现在所有请求将通过多账户轮询，不再受单账户限流限制。
