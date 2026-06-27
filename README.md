# ClipProxyAPI 配置

CLIProxyAPI 多账户轮询代理配置方案，通过 Docker 部署 ClipProxyAPI 服务，将 AI API 请求分散到多个账户，实现绕过单账户限流的目标。支持 Claude Code、OpenAI Codex、Antigravity 等多个 AI 提供商的统一代理。

## 项目简介

当单个 AI 账户触发 API 限流（如 429 错误）时，ClipProxyAPI 通过 round-robin 轮询策略将请求分散到多个账户，有效提升总吞吐量。本项目提供完整的部署配置、认证模板、启动脚本和 Hermes 集成方案。

```
原始请求流（单账户）：
Hermes → Claude API → 限流 ❌

优化后流（多账户轮询）：
Hermes → ClipProxyAPI → 账户1 (33%)
                       → 账户2 (33%) → 绕过限流 ✅
                       → 账户3 (34%)
```

## 功能特性

- **多账户轮询** — round-robin / random / least-loaded / weighted 四种调度策略
- **多提供商支持** — Claude Code、OpenAI Codex、Antigravity 统一代理
- **限流保护** — 每账户 + 全局双重限流配置
- **Docker 部署** — 一键 Docker Compose 启动
- **Web 管理 UI** — 端口 8788 提供账户使用统计和监控
- **健康检查** — 自动检测服务和账户状态
- **Hermes 集成** — 提供交互式集成脚本
- **安全隔离** — 认证文件独立存储，支持模板配置

## 技术栈

| 类别 | 技术 |
|------|------|
| 容器化 | Docker + Docker Compose |
| 镜像 | `ghcr.io/router-for-me/cliproxyapi:latest` |
| API 端口 | 8787（API）、8788（Web UI） |
| 配置格式 | JSON |
| 脚本 | Bash |

## 安装方法

### 前置要求

- Docker
- Docker Compose
- 至少 1 个 AI 提供商的账户凭证（建议 3-5 个）

### 方式 1：部署向导（推荐）

```bash
cd ~/cliproxyapi-config
./deploy_guide.sh
```

交互式向导会引导完成依赖检查、账户配置、服务启动和连接测试。

### 方式 2：手动部署

```bash
cd ~/cliproxyapi-config

# 1. 配置账户认证
cp auth/claude1.json.template auth/claude1.json
vi auth/claude1.json  # 填入真实凭证
# 重复为其他账户创建认证文件

# 2. 启动服务
./start.sh

# 3. 测试连接
./test_api.sh

# 4. 集成到 Hermes
./integrate_hermes.sh
```

## 使用方法

### 获取账户凭证

**Claude Code：**
```bash
claude auth login
cat ~/.claude/auth.json
# 复制 sessionKey 到认证文件
```

**OpenAI Codex：**
访问 https://chatgpt.com → F12 开发者工具 → Network → 复制 Authorization Bearer token

**Antigravity：**
访问 https://antigravity.ai → Settings → API Keys → 生成新 Key

### 配置文件说明

**config/config.json** — 主配置文件：

```json
{
  "port": 8787,
  "authDir": "/app/auth",
  "providers": {
    "claude-code": {
      "type": "claude-code",
      "accounts": [
        {"name": "claude-account-1", "authFile": "claude1.json"},
        {"name": "claude-account-2", "authFile": "claude2.json"}
      ],
      "scheduler": "round-robin"
    }
  },
  "rateLimiting": {
    "perAccount": {"requests": 50, "window": "1m"},
    "global": {"requests": 200, "window": "1m"}
  }
}
```

**认证文件模板**（`auth/*.json.template`）：

| 模板 | 提供商 |
|------|--------|
| `claude1.json.template` | Claude Code |
| `claude2.json.template` | Claude Code |
| `codex1.json.template` | OpenAI Codex |
| `ag1.json.template` | Antigravity |

### 集成到 Hermes

**方式 1 — 修改 API 端点（推荐）：**

```json
{
  "apiBaseUrl": "http://localhost:8787/v1",
  "apiKey": "sk-any-key"
}
```

**方式 2 — 环境变量：**

```bash
export OPENAI_API_BASE="http://localhost:8787/v1"
export OPENAI_API_KEY="sk-any-key"
```

### 常用命令

```bash
./start.sh          # 启动服务
./stop.sh           # 停止服务
./logs.sh           # 查看实时日志
./test_api.sh       # 测试 API 连接
./deploy_guide.sh   # 交互式部署向导
./integrate_hermes.sh  # Hermes 集成向导
```

### 监控

```bash
# 查看服务状态
docker ps | grep cliproxyapi

# Web 管理界面
open http://localhost:8788

# API 健康检查
curl http://localhost:8787/health

# 查看可用模型
curl http://localhost:8787/v1/models -H "Authorization: Bearer sk-test" | jq
```

## 性能参考

| 账户数 | 单账户承载 | 总容量（50 req/min/账户） |
|--------|-----------|---------------------------|
| 1 | 100% | 50 req/min |
| 3 | 33% | 150 req/min |
| 5 | 20% | 250 req/min |
| 10 | 10% | 500 req/min |

## 项目结构

```
cliproxyapi-config/
├── config/
│   └── config.json              # 主配置文件
├── auth/
│   ├── README.md                # 认证配置说明
│   ├── claude1.json.template    # Claude 认证模板
│   ├── claude2.json.template
│   ├── codex1.json.template     # Codex 认证模板
│   └── ag1.json.template        # Antigravity 认证模板
├── docker-compose.yml           # Docker Compose 编排
├── start.sh                     # 启动脚本
├── stop.sh                      # 停止脚本
├── logs.sh                      # 日志查看脚本
├── test_api.sh                  # API 测试脚本
├── deploy_guide.sh              # 交互式部署向导
├── integrate_hermes.sh          # Hermes 集成脚本
├── QUICKSTART.md                # 快速开始指南
└── README.md
```

## 安全建议

1. **不要暴露公网** — ClipProxyAPI 应仅在本地或内网使用
2. **定期轮换凭证** — 每月更换一次账户凭证
3. **使用 .env 文件** — 敏感信息不入库
4. **限制访问** — 配置防火墙规则仅允许信任的 IP

## 相关资源

- 官方文档: https://help.router-for.me/cn/
- GitHub: https://github.com/router-for-me/CLIProxyAPI
