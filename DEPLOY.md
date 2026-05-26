# H5数据收集系统 - 部署指南

## 快速开始（一键部署）

### 方式1：本地启动（推荐开发测试）

```bash
# 进入项目目录
cd h5-data-collector

# 添加执行权限
chmod +x start.sh

# 一键启动
./start.sh

# 或指定模式
./start.sh local    # 本地启动
./start.sh install  # 仅安装依赖
./start.sh build    # 仅构建前端
```

访问地址：
- 表单页面：http://localhost:3000
- 管理后台：http://localhost:3000/admin

### 方式2：Docker部署（推荐生产环境）

```bash
# Docker一键部署
./start.sh docker

# 或直接使用 docker-compose
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down
```

### 方式3：Docker + Nginx（生产环境完整部署）

```bash
# 启动包含Nginx的完整环境
docker-compose --profile production up -d

# 访问 http://服务器IP (80端口)
```

---

## 脚本命令说明

| 命令 | 说明 |
|------|------|
| `./start.sh` | 本地启动（默认） |
| `./start.sh local` | 本地开发模式 |
| `./start.sh docker` | Docker容器化部署 |
| `./start.sh install` | 安装依赖 |
| `./start.sh build` | 构建前端生产包 |
| `./start.sh stop` | 停止所有服务 |
| `./start.sh status` | 查看服务状态 |
| `./start.sh help` | 显示帮助 |

---

## 生产环境部署

### 1. 云服务器部署（阿里云/腾讯云/AWS等）

```bash
# 1. 克隆项目到服务器
git clone <项目地址> /opt/h5-data-collector
cd /opt/h5-data-collector

# 2. 使用Docker部署
./start.sh docker

# 3. 配置安全组/防火墙，开放3000端口
# 阿里云：安全组规则 → 入方向 → 添加3000端口
# 腾讯云：防火墙 → 添加规则 → 3000端口
```

### 2. 配置域名和HTTPS

```bash
# 1. 准备SSL证书
mkdir -p ssl
cp your-cert.pem ssl/cert.pem
cp your-key.pem ssl/key.pem

# 2. 修改 nginx.conf 中的域名
# 将 server_name _; 改为 server_name your-domain.com;

# 3. 取消HTTPS配置的注释
# 编辑 nginx.conf，启用443端口配置

# 4. 启动生产环境
docker-compose --profile production up -d
```

### 3. 使用PM2进程管理（非Docker方式）

```bash
# 安装PM2
npm install -g pm2

# 创建PM2配置文件
cat > ecosystem.config.js << 'EOF'
module.exports = {
  apps: [{
    name: 'h5-data-collector',
    script: './backend/server.js',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '500M',
    env: {
      NODE_ENV: 'production',
      PORT: 3000
    },
    log_date_format: 'YYYY-MM-DD HH:mm:ss',
    error_file: './logs/err.log',
    out_file: './logs/out.log'
  }]
};
EOF

# 启动
pm2 start ecosystem.config.js

# 查看状态
pm2 status

# 重启
pm2 restart h5-data-collector

# 开机自启
pm2 startup
pm2 save
```

---

## 数据备份

```bash
# 备份SQLite数据库
cp backend/data.db backup/data-$(date +%Y%m%d).db

# 自动备份脚本（添加到crontab）
# 每天凌晨3点备份
0 3 * * * cp /opt/h5-data-collector/backend/data.db /opt/backup/data-$(date +\%Y\%m\%d).db
```

---

## 常见问题

### 1. 端口被占用

```bash
# 查看占用3000端口的进程
lsof -i :3000

# 或
netstat -tlnp | grep 3000

# 杀死进程
kill -9 <PID>
```

### 2. 权限问题

```bash
# 添加执行权限
chmod +x start.sh

# 数据目录权限
chmod 755 backend/
```

### 3. Docker权限问题

```bash
# 将用户添加到docker组
sudo usermod -aG docker $USER

# 重新登录生效
```

---

## 系统要求

- **Node.js**: >= 16.x
- **NPM**: >= 8.x
- **Docker**: >= 20.x (可选)
- **Docker Compose**: >= 1.29 (可选)
- **内存**: >= 512MB
- **磁盘**: >= 1GB
