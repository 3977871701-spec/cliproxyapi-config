#!/bin/bash

echo "🧪 测试 ClipProxyAPI 连接"
echo ""

# 测试健康检查
echo "1️⃣  健康检查..."
curl -s http://localhost:8787/health | jq . 2>/dev/null || echo "请先启动服务"
echo ""

# 测试模型列表
echo "2️⃣  获取模型列表..."
curl -s http://localhost:8787/v1/models \
  -H "Authorization: Bearer sk-test" | jq '.data[].id' 2>/dev/null
echo ""

# 测试对话
echo "3️⃣  测试对话请求..."
curl -s http://localhost:8787/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer sk-test" \
  -d '{
    "model": "claude-opus-4-8",
    "messages": [{"role": "user", "content": "Hi"}],
    "max_tokens": 100
  }' | jq '.choices[0].message.content' 2>/dev/null
echo ""

# 测试账户轮询状态
echo "4️⃣  账户使用统计..."
curl -s http://localhost:8788/api/stats 2>/dev/null | jq . || echo "Web UI 未启用"
echo ""

echo "✅ 测试完成"
