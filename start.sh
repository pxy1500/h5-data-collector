#!/bin/bash

# H5数据收集系统 - 一键启动脚本
# 支持: 本地启动、Docker部署、生产环境部署

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 项目目录
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKEND_DIR="$PROJECT_DIR/backend"
FRONTEND_DIR="$PROJECT_DIR/frontend"

# 显示帮助信息
show_help() {
    echo -e "${BLUE}H5数据收集系统 - 一键部署工具${NC}"
    echo ""
    echo "用法: ./start.sh [选项]"
    echo ""
    echo "选项:"
    echo "  local       本地开发模式启动 (默认)"
    echo "  docker      Docker容器化部署"
    echo "  build       构建前端生产包"
    echo "  install     安装依赖"
    echo "  stop        停止所有服务"
    echo "  status      查看服务状态"
    echo "  help        显示帮助信息"
    echo ""
    echo "示例:"
    echo "  ./start.sh local     # 本地启动"
    echo "  ./start.sh docker    # Docker部署"
}

# 检查命令是否存在
check_command() {
    if ! command -v "$1" &> /dev/null; then
        echo -e "${RED}错误: 未找到 $1，请先安装${NC}"
        exit 1
    fi
}

# 安装依赖
install_deps() {
    echo -e "${BLUE}📦 正在安装依赖...${NC}"
    
    # 后端依赖
    echo -e "${YELLOW}安装后端依赖...${NC}"
    cd "$BACKEND_DIR"
    npm install
    
    # 前端依赖
    echo -e "${YELLOW}安装前端依赖...${NC}"
    cd "$FRONTEND_DIR"
    npm install
    
    echo -e "${GREEN}✅ 依赖安装完成${NC}"
}

# 构建前端
build_frontend() {
    echo -e "${BLUE}🔨 正在构建前端...${NC}"
    cd "$FRONTEND_DIR"
    npm run build
    echo -e "${GREEN}✅ 前端构建完成${NC}"
}

# 本地启动
start_local() {
    echo -e "${BLUE}🚀 启动本地服务...${NC}"
    
    # 检查依赖
    if [ ! -d "$BACKEND_DIR/node_modules" ] || [ ! -d "$FRONTEND_DIR/node_modules" ]; then
        echo -e "${YELLOW}⚠️  依赖未安装，正在自动安装...${NC}"
        install_deps
    fi
    
    # 构建前端
    if [ ! -d "$FRONTEND_DIR/dist" ]; then
        build_frontend
    fi
    
    # 停止已有服务
    pkill -f "node server.js" 2>/dev/null || true
    
    # 启动后端
    echo -e "${GREEN}✅ 服务启动成功！${NC}"
    echo -e "${BLUE}📱 访问地址:${NC}"
    echo -e "   表单页面: ${YELLOW}http://localhost:3000${NC}"
    echo -e "   管理后台: ${YELLOW}http://localhost:3000/admin${NC}"
    echo ""
    echo -e "${BLUE}按 Ctrl+C 停止服务${NC}"
    echo ""
    
    cd "$BACKEND_DIR" && node server.js
}

# Docker部署
start_docker() {
    check_command docker
    check_command docker-compose
    
    echo -e "${BLUE}🐳 Docker部署模式${NC}"
    
    cd "$PROJECT_DIR"
    
    # 构建并启动
    docker-compose up --build -d
    
    echo -e "${GREEN}✅ Docker部署完成！${NC}"
    echo -e "${BLUE}📱 访问地址:${NC}"
    echo -e "   表单页面: ${YELLOW}http://localhost:3000${NC}"
    echo -e "   管理后台: ${YELLOW}http://localhost:3000/admin${NC}"
    echo ""
    echo -e "${BLUE}查看日志: docker-compose logs -f${NC}"
    echo -e "${BLUE}停止服务: docker-compose down${NC}"
}

# 停止服务
stop_services() {
    echo -e "${BLUE}🛑 正在停止服务...${NC}"
    
    # 停止Node服务
    pkill -f "node server.js" 2>/dev/null || true
    
    # 停止Docker
    if command -v docker-compose &> /dev/null; then
        cd "$PROJECT_DIR" && docker-compose down 2>/dev/null || true
    fi
    
    echo -e "${GREEN}✅ 服务已停止${NC}"
}

# 查看状态
show_status() {
    echo -e "${BLUE}📊 服务状态${NC}"
    echo ""
    
    # 检查Node进程
    if pgrep -f "node server.js" > /dev/null; then
        echo -e "${GREEN}✅ Node服务: 运行中${NC}"
        echo -e "   PID: $(pgrep -f "node server.js")"
    else
        echo -e "${RED}❌ Node服务: 未运行${NC}"
    fi
    
    # 检查Docker
    if command -v docker-compose &> /dev/null; then
        cd "$PROJECT_DIR"
        if docker-compose ps 2>/dev/null | grep -q "Up"; then
            echo -e "${GREEN}✅ Docker容器: 运行中${NC}"
            docker-compose ps
        else
            echo -e "${RED}❌ Docker容器: 未运行${NC}"
        fi
    fi
    
    echo ""
    echo -e "${BLUE}端口占用情况:${NC}"
    netstat -tlnp 2>/dev/null | grep ":3000" || ss -tlnp 2>/dev/null | grep ":3000" || echo "  3000端口: 未占用"
}

# 主逻辑
case "${1:-local}" in
    local)
        start_local
        ;;
    docker)
        start_docker
        ;;
    build)
        build_frontend
        ;;
    install)
        install_deps
        ;;
    stop)
        stop_services
        ;;
    status)
        show_status
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo -e "${RED}未知选项: $1${NC}"
        show_help
        exit 1
        ;;
esac
