#!/bin/bash

echo "🚀 启动 ClipProxyAPI..."

# 检查配置文件
if [ ! -f "config/config.json" ]; then
    echo "❌ 配置文件不存在: config/config.json"
    exit 1
fi

# 检查至少有一个认证文件
auth_count=$(ls -1 auth/*.json 2>/dev/null | wc -l)
if [ "$auth_count" -eq 0 ]; then
    echo "❌ 请先配置账户认证文件（auth/*.json）"
    echo "📖 查看 auth/README.md 了解如何配置"
    exit 1
fi

# 启动 Docker
if command -v docker-compose &> /dev/null; then
    docker-compose up -d
elif command -v docker &> /dev/null && docker compose version &> /dev/null; then
    docker compose up -d
else
    echo "❌ 请先安装 Docker 和 Docker Compose"
    exit 1
fi

echo ""
echo "✅ ClipProxyAPI 已启动"
echo ""
echo "📊 服务地址:"
echo "   API 端点: http://localhost:8787"
echo "   Web UI:   http://localhost:8788"
echo ""
echo "📝 查看日志:"
echo "   docker logs -f cliproxyapi"
echo ""
echo "🛑 停止服务:"
echo "   docker-compose down"
