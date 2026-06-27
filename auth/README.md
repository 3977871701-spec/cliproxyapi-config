# 账户认证配置指南

## 获取 Claude Code 凭证

1. 登录 Claude Code CLI
   ```bash
   claude auth login
   ```

2. 查看认证文件
   ```bash
   cat ~/.claude/auth.json
   ```

3. 复制 sessionKey 和 organizationId 到 auth/claude1.json

## 获取 Antigravity 凭证

1. 登录 https://antigravity.ai
2. 进入 API Keys 页面
3. 创建新的 API Key
4. 复制到 auth/ag1.json

## 获取 OpenAI Codex 凭证

1. 登录 https://chatgpt.com
2. 打开浏览器开发者工具 (F12)
3. 查找请求头中的 Authorization token
4. 复制到 auth/codex1.json

## 配置多账户

为避开限流，建议配置至少 3-5 个账户。将模板文件复制并重命名：

```bash
cp claude1.json.template claude1.json
cp claude2.json.template claude2.json
cp claude3.json.template claude3.json
```

然后填入真实凭证。
