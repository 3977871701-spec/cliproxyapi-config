#!/bin/bash

echo "🔧 配置 Hermes 接入 ClipProxyAPI"
echo ""

# 检查 Hermes 配置位置
HERMES_LOCATIONS=(
    "$HOME/.hermes/config.json"
    "$HOME/.config/hermes/config.json"
    "$HOME/hermes/config.json"
)

HERMES_CONFIG=""
for loc in "${HERMES_LOCATIONS[@]}"; do
    if [ -f "$loc" ]; then
        HERMES_CONFIG="$loc"
        break
    fi
done

if [ -z "$HERMES_CONFIG" ]; then
    echo "⚠️  未找到 Hermes 配置文件"
    echo "请手动配置以下内容到你的 Hermes 配置中："
    echo ""
fi

# 生成配置示例
cat << 'CONFIG'
📋 Hermes 配置示例：

方式1: 替换 API 端点（推荐）
================================

{
  "providers": {
    "claude": {
      "apiUrl": "http://localhost:8787/v1",
      "apiKey": "sk-cliproxyapi-any-key"
    },
    "openai": {
      "apiUrl": "http://localhost:8787/v1", 
      "apiKey": "sk-cliproxyapi-any-key"
    }
  }
}

方式2: 代理模式
================================

export HTTPS_PROXY=http://localhost:8787
export HTTP_PROXY=http://localhost:8787

方式3: 直接修改 baseURL
================================

# Python SDK
from openai import OpenAI
client = OpenAI(
    base_url="http://localhost:8787/v1",
    api_key="sk-any-key"
)

# Node.js SDK
const openai = new OpenAI({
  baseURL: 'http://localhost:8787/v1',
  apiKey: 'sk-any-key'
});

CONFIG

echo ""
echo "✅ 配置完成后，所有请求将自动通过多账户轮询，避开限流"
echo ""
echo "🧪 测试连接:"
echo "   curl http://localhost:8787/v1/models"
