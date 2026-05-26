# 免费云服务器部署指南

本指南帮助您将H5数据收集系统部署到免费云服务器。

## 推荐平台对比

| 平台 | 免费额度 | 优点 | 缺点 | 推荐指数 |
|------|----------|------|------|----------|
| **Render** | 750小时/月 | 一直开机、支持SQLite、简单 | 15分钟无流量休眠 | ⭐⭐⭐⭐⭐ |
| **Railway** | $5/月信用 | 内置数据库、界面友好 | 超出额度需付费 | ⭐⭐⭐⭐ |
| **Vercel** | 无限静态 | 全球CDN、自动部署 | 只支持Serverless | ⭐⭐⭐ |
| **Netlify** | 100GB/月 | 表单处理、插件多 | 函数有限制 | ⭐⭐⭐ |

---

## 方案一：Render（推荐 ⭐）

**特点**：750小时/月免费额度 = 一直开机不收费，支持SQLite数据库

### 部署步骤

1. **注册账号**
   - 访问 https://render.com
   - 使用GitHub账号登录

2. **推送代码到GitHub**
   ```bash
   # 创建GitHub仓库并推送
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/你的用户名/h5-data-collector.git
   git push -u origin main
   ```

3. **创建Web Service**
   - 点击 "New +" → "Web Service"
   - 选择您的GitHub仓库
   - 填写配置：
     - **Name**: `h5-data-collector`
     - **Runtime**: `Node`
     - **Build Command**: `npm install && cd frontend && npm install && npm run build`
     - **Start Command**: `node server.js`
   - 点击 "Create Web Service"

4. **添加磁盘（用于SQLite数据持久化）**
   - 进入服务 → "Disks" 标签
   - 点击 "Add Disk"
   - **Name**: `data`
   - **Mount Path**: `/app/data`
   - **Size**: 1 GB

5. **修改代码适配Render**
   - 打开 `backend/server.js`
   - 修改数据库路径：
   ```javascript
   const dbPath = process.env.RENDER_DISK_PATH 
     ? path.join(process.env.RENDER_DISK_PATH, 'data.db')
     : path.join(__dirname, 'data.db');
   const db = new Database(dbPath);
   ```

6. **完成部署**
   - Render会自动构建并部署
   - 获得免费域名：`https://h5-data-collector-xxx.onrender.com`

---

## 方案二：Railway

**特点**：$5/月免费信用，内置PostgreSQL数据库

### 部署步骤

1. **注册账号**
   - 访问 https://railway.app
   - 使用GitHub登录

2. **创建项目**
   - 点击 "New Project"
   - 选择 "Deploy from GitHub repo"
   - 选择您的仓库

3. **添加数据库（可选）**
   - 点击 "New" → "Database" → "Add PostgreSQL"
   - Railway会自动提供数据库连接信息

4. **配置环境变量**
   - 进入项目 → "Variables" 标签
   - 添加：
     - `NODE_ENV` = `production`
     - `PORT` = `3000`

5. **部署**
   - Railway自动检测并部署
   - 获得域名：`https://h5-data-collector-production-xxx.up.railway.app`

---

## 方案三：Vercel（仅前端）

**特点**：适合纯前端部署，Serverless函数限制较多

### 部署步骤

1. **安装Vercel CLI**
   ```bash
   npm i -g vercel
   ```

2. **登录并部署**
   ```bash
   vercel login
   vercel
   ```

3. **或使用GitHub集成**
   - 访问 https://vercel.com
   - Import GitHub仓库
   - 自动部署

---

## 方案四：Netlify

### 部署步骤

1. **访问** https://netlify.com
2. **拖拽部署**：将 `frontend/dist` 文件夹拖拽到Netlify页面
3. **或Git部署**：连接GitHub仓库自动部署

---

## 推荐部署流程（Render）

### 一键部署按钮

创建 `deploy-render.md`：

```markdown
[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/你的用户名/h5-data-collector)
```

### 完整部署清单

```bash
# 1. 准备代码
git clone <你的仓库>
cd h5-data-collector

# 2. 确保有以下文件
# - render.yaml (Render配置)
# - backend/server.js (后端代码)
# - frontend/ (前端代码)

# 3. 推送代码
git add .
git commit -m "Ready for deployment"
git push

# 4. 在Render网站创建Web Service
# 5. 等待自动部署完成
```

---

## 常见问题

### Q: 免费额度够用吗？
- **Render**: 750小时/月 = 31天，完全够用
- **Railway**: $5信用约等于500小时，小项目够用

### Q: 数据会丢失吗？
- **Render**: 配置Disk后数据持久化
- **Railway**: 使用PostgreSQL数据安全

### Q: 可以绑定自己的域名吗？
- 都可以，免费支持自定义域名

### Q: 国内访问速度如何？
- Render/Railway: 海外服务器，国内访问较慢
- 建议：国内项目考虑腾讯云/阿里云免费试用

---

## 国内替代方案

| 平台 | 免费额度 | 说明 |
|------|----------|------|
| 阿里云 | 3个月免费试用 | 需实名认证 |
| 腾讯云 | 1个月免费试用 | 轻量服务器 |
| 华为云 | 1个月免费试用 | 新用户专享 |

---

## 下一步

1. 选择平台（推荐Render）
2. 注册账号
3. 推送代码到GitHub
4. 连接部署
5. 配置自定义域名（可选）

需要我帮您配置特定平台的详细步骤吗？
