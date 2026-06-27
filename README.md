# ClipProxyAPI - 避开 Hermes 限流方案

## 🎯 核心原理

通过配置多个账户并使用 round-robin 轮询策略，将请求分散到不同账户，避免单账户触发限流。

```
原始请求流 (单账户):
Hermes → Claude API → 限流 ❌

优化后流 (多账户轮询):
Hermes → ClipProxyAPI → 账户1 (33%)
                      → 账户2 (33%) → 绕过限流 ✅
                      → 账户3 (34%)
```

## 📦 快速部署

### 方式1: 使用部署向导（推荐）

```bash
cd ~/cliproxyapi-config
./deploy_guide.sh
```

### 方式2: 手动部署

```bash
# 1. 配置账户认证
cp auth/claude1.json.template auth/claude1.json
vi auth/claude1.json  # 填入真实凭证

# 2. 启动服务
./start.sh

# 3. 测试连接
./test_api.sh

# 4. 集成到 Hermes
./integrate_hermes.sh
```

## 🔐 获取账户凭证

### Claude Code

```bash
# 登录 Claude CLI
claude auth login

# 查看凭证
cat ~/.claude/auth.json

# 复制 sessionKey 到配置文件
```

### OpenAI Codex

```bash
# 1. 访问 https://chatgpt.com
# 2. 打开开发者工具 (F12)
# 3. Network 标签页 → 找到任意请求
# 4. 复制 Authorization header 中的 Bearer token
```

### Antigravity

```bash
# 1. 访问 https://antigravity.ai
# 2. 进入 Settings → API Keys
# 3. 生成新的 API Key
```

## ⚙️ 配置说明

### 多账户轮询策略

```json
{
  "providers": {
    "claude-code": {
      "accounts": [
        {"name": "account-1", "authFile": "claude1.json"},
        {"name": "account-2", "authFile": "claude2.json"},
        {"name": "account-3", "authFile": "claude3.json"}
      ],
      "scheduler": "round-robin"  // 轮询策略
    }
  }
}
```

支持的调度策略：
- `round-robin`: 平均分配（默认，推荐）
- `random`: 随机选择
- `least-loaded`: 选择负载最低的账户
- `weighted`: 加权分配

### 限流配置

```json
{
  "rateLimiting": {
    "perAccount": {
      "requests": 50,    // 每个账户每分钟 50 次
      "window": "1m"
    },
    "global": {
      "requests": 200,   // 全局每分钟 200 次
      "window": "1m"
    }
  }
}
```

## 🔌 集成到 Hermes

### 方式1: 修改 API 端点（推荐）

找到 Hermes 配置文件并修改：

```json
{
  "apiBaseUrl": "http://localhost:8787/v1",
  "apiKey": "sk-any-key"
}
```

### 方式2: 环境变量

```bash
export OPENAI_API_BASE="http://localhost:8787/v1"
export OPENAI_API_KEY="sk-any-key"
```

### 方式3: 代码级修改

```python
# Python
import openai
openai.api_base = "http://localhost:8787/v1"
openai.api_key = "sk-any-key"

# Node.js
const openai = new OpenAI({
  baseURL: 'http://localhost:8787/v1',
  apiKey: 'sk-any-key'
});
```

## 📊 监控和调试

### 查看日志

```bash
# 实时日志
./logs.sh

# 或直接使用 Docker
docker logs -f cliproxyapi
```

### 查看账户使用统计

```bash
# Web UI
open http://localhost:8788

# API 方式
curl http://localhost:8788/api/stats | jq
```

### 测试各账户状态

```bash
curl http://localhost:8787/v1/models \
  -H "Authorization: Bearer sk-test" | jq
```

## 🛠️ 故障排查

### 问题1: 服务无法启动

```bash
# 检查日志
docker logs cliproxyapi

# 常见原因:
# - 端口被占用: 修改 docker-compose.yml 中的端口
# - 配置文件错误: 检查 config/config.json 格式
# - 认证文件缺失: 确保 auth/*.json 存在
```

### 问题2: 账户认证失败

```bash
# 查看详细错误
docker logs cliproxyapi | grep -i "auth"

# 检查认证文件格式
cat auth/claude1.json | jq .

# 重新获取凭证并更新
```

### 问题3: 仍然遇到限流

可能原因：
1. 账户数量不足（建议 ≥3 个）
2. 所有账户共享同一 IP（部分服务按 IP 限流）
3. 单账户请求频率过高

解决方案：
- 增加更多账户
- 使用代理池分散 IP
- 降低请求频率或增加重试间隔

## 📈 性能优化

### 增加账户数量

账户越多，单账户压力越小：

| 账户数 | 单账户承载 | 总容量（50 req/min/账户） |
|--------|-----------|---------------------------|
| 1      | 100%      | 50 req/min                |
| 3      | 33%       | 150 req/min               |
| 5      | 20%       | 250 req/min               |
| 10     | 10%       | 500 req/min               |

### 配置缓存

在 config.json 中添加：

```json
{
  "cache": {
    "enabled": true,
    "ttl": 300,           // 5 分钟
    "maxSize": "100MB"
  }
}
```

### 启用请求队列

```json
{
  "queue": {
    "enabled": true,
    "maxConcurrent": 10,   // 最大并发数
    "timeout": 30000       // 超时时间 (ms)
  }
}
```

## 🔒 安全建议

1. **不要暴露公网**: ClipProxyAPI 应仅在本地或内网使用
2. **定期轮换凭证**: 每月更换一次账户凭证
3. **使用环境变量**: 敏感信息存储在 .env 文件中
4. **限制访问**: 配置防火墙规则仅允许信任的 IP

## 📚 相关资源

- 官方文档: https://help.router-for.me/cn/
- GitHub: https://github.com/router-for-me/CLIProxyAPI
- 问题反馈: https://github.com/router-for-me/CLIProxyAPI/issues

## 💡 最佳实践

1. **至少配置 3-5 个账户** - 实现有效的负载分散
2. **监控账户状态** - 及时发现异常并替换失效账户
3. **设置合理的限流阈值** - 避免触发上游限制
4. **定期检查日志** - 提前发现潜在问题
5. **备份配置文件** - 便于快速恢复

## 🎯 效果对比

**使用前:**
- 单账户限流: 50 次/分钟
- 高峰时段频繁 429 错误
- 服务不稳定

**使用后 (5 账户):**
- 总容量: 250 次/分钟
- 无限流错误
- 服务稳定运行

---

需要帮助? 运行 `./deploy_guide.sh` 获取交互式部署指导
