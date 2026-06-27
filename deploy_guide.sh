#!/bin/bash

set -e

echo "╔══════════════════════════════════════════════════════════╗"
echo "║   ClipProxyAPI 部署向导 - 避开 Hermes 限流             ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 步骤1: 检查依赖
echo "📦 步骤 1/5: 检查依赖..."
if command -v docker &> /dev/null; then
    echo -e "${GREEN}✓${NC} Docker 已安装: $(docker --version)"
else
    echo -e "${RED}✗${NC} Docker 未安装"
    echo "请访问 https://docs.docker.com/get-docker/ 安装 Docker"
    exit 1
fi

if docker compose version &> /dev/null 2>&1 || command -v docker-compose &> /dev/null; then
    echo -e "${GREEN}✓${NC} Docker Compose 已安装"
else
    echo -e "${RED}✗${NC} Docker Compose 未安装"
    exit 1
fi

echo ""

# 步骤2: 配置账户
echo "🔐 步骤 2/5: 配置账户认证"
echo ""
echo "你需要至少配置 3-5 个账户以实现有效的限流规避"
echo ""
echo "当前可用的认证模板："
ls -1 auth/*.template 2>/dev/null || echo "无模板文件"
echo ""

read -p "是否已经配置好认证文件? (y/n): " configured
if [[ ! "$configured" =~ ^[Yy]$ ]]; then
    echo ""
    echo -e "${YELLOW}⚠️  请先配置账户认证：${NC}"
    echo ""
    echo "1. 查看认证指南:"
    echo "   cat auth/README.md"
    echo ""
    echo "2. 复制模板并填入凭证:"
    echo "   cp auth/claude1.json.template auth/claude1.json"
    echo "   vi auth/claude1.json"
    echo ""
    echo "3. 重新运行此脚本"
    exit 0
fi

# 检查认证文件
auth_count=$(ls -1 auth/*.json 2>/dev/null | grep -v template | wc -l | tr -d ' ')
if [ "$auth_count" -lt 1 ]; then
    echo -e "${RED}✗${NC} 未找到有效的认证文件"
    exit 1
fi

echo -e "${GREEN}✓${NC} 找到 $auth_count 个认证文件"
echo ""

# 步骤3: 配置检查
echo "⚙️  步骤 3/5: 验证配置文件..."
if [ -f "config/config.json" ]; then
    if command -v jq &> /dev/null; then
        if jq empty config/config.json 2>/dev/null; then
            echo -e "${GREEN}✓${NC} 配置文件格式正确"
        else
            echo -e "${RED}✗${NC} 配置文件 JSON 格式错误"
            exit 1
        fi
    else
        echo -e "${YELLOW}⚠${NC}  未安装 jq，跳过格式检查"
    fi
else
    echo -e "${RED}✗${NC} 配置文件不存在"
    exit 1
fi
echo ""

# 步骤4: 启动服务
echo "🚀 步骤 4/5: 启动 ClipProxyAPI..."
if docker ps | grep -q cliproxyapi; then
    echo -e "${YELLOW}⚠${NC}  服务已在运行，重启中..."
    docker-compose down
fi

docker-compose up -d

# 等待服务启动
echo "等待服务启动..."
for i in {1..30}; do
    if curl -s http://localhost:8787/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} 服务启动成功"
        break
    fi
    if [ $i -eq 30 ]; then
        echo -e "${RED}✗${NC} 服务启动超时"
        echo "查看日志: docker logs cliproxyapi"
        exit 1
    fi
    sleep 1
done
echo ""

# 步骤5: 测试连接
echo "🧪 步骤 5/5: 测试服务..."
echo ""

# 测试健康检查
if curl -s http://localhost:8787/health | grep -q "ok" 2>/dev/null; then
    echo -e "${GREEN}✓${NC} 健康检查通过"
else
    echo -e "${YELLOW}⚠${NC}  健康检查异常"
fi

# 测试模型列表
model_count=$(curl -s http://localhost:8787/v1/models -H "Authorization: Bearer sk-test" | grep -o '"id"' | wc -l | tr -d ' ')
if [ "$model_count" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} 模型列表正常 (发现 $model_count 个模型)"
else
    echo -e "${YELLOW}⚠${NC}  模型列表为空"
fi

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║                  🎉 部署完成！                           ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "📊 服务信息:"
echo "   API 端点: http://localhost:8787/v1"
echo "   健康检查: http://localhost:8787/health"
echo "   Web UI:   http://localhost:8788"
echo ""
echo "🔧 Hermes 集成:"
echo "   运行配置向导: ./integrate_hermes.sh"
echo ""
echo "📝 常用命令:"
echo "   查看日志: ./logs.sh"
echo "   停止服务: ./stop.sh"
echo "   重启服务: docker-compose restart"
echo "   测试 API: ./test_api.sh"
echo ""
echo "💡 使用示例:"
echo ""
echo "   # 替换你的 API 调用的 base_url:"
echo "   base_url='http://localhost:8787/v1'"
echo ""
echo "   # 所有请求将自动通过 $auth_count 个账户轮询"
echo "   # 单账户限流 → 多账户分散 → 避开限流 ✓"
echo ""
