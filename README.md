# H5 数据收集系统

一个完整的移动端H5数据收集应用，支持客户信息填报和后台管理。

## 功能特性

- 📱 **H5移动端表单** - 响应式设计，适配各种移动设备
- 📝 **客户基本信息收集** - 姓名、手机、邮箱、公司、地址
- 📊 **问卷调查功能** - 多选问卷收集客户意向
- ✅ **表单验证** - 手机号格式验证、必填项检查
- 🎉 **成功提示页面** - 提交成功后的友好反馈
- 📋 **数据管理后台** - 查看、删除、导出数据
- 📥 **CSV导出** - 一键导出所有数据

## 技术栈

- **前端**: Vue 3 + Vue Router + Vite
- **后端**: Node.js + Express
- **数据库**: SQLite (better-sqlite3)

## 项目结构

```
h5-data-collector/
├── backend/              # 后端服务
│   ├── server.js         # Express服务器
│   ├── package.json      # 后端依赖
│   └── data.db           # SQLite数据库(运行时生成)
├── frontend/             # 前端项目
│   ├── src/
│   │   ├── views/
│   │   │   ├── FormPage.vue      # 表单页面
│   │   │   ├── SuccessPage.vue   # 成功页面
│   │   │   └── AdminPage.vue     # 管理后台
│   │   ├── App.vue
│   │   └── main.js
│   └── dist/             # 构建输出
└── README.md
```

## 快速开始

### 1. 安装依赖

```bash
# 后端
cd backend
npm install

# 前端
cd ../frontend
npm install
```

### 2. 构建前端

```bash
cd frontend
npm run build
```

### 3. 启动服务

```bash
cd ../backend
npm start
```

### 4. 访问应用

- 📝 数据提交页面: http://localhost:3000
- 📊 管理后台: http://localhost:3000/admin

## API 接口

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/submit | 提交客户数据 |
| GET | /api/submissions | 获取所有数据 |
| DELETE | /api/submissions/:id | 删除指定数据 |
| GET | /api/export | 导出CSV文件 |

## 数据字段

| 字段 | 说明 | 必填 |
|------|------|------|
| name | 姓名 | ✓ |
| phone | 手机号 | ✓ |
| email | 邮箱 | |
| company | 公司名称 | |
| address | 联系地址 | |
| survey_q1 | 了解渠道 | |
| survey_q2 | 感兴趣服务 | |
| survey_q3 | 预算范围 | |
| remarks | 备注说明 | |

## 开发模式

前端开发服务器（热更新）：

```bash
cd frontend
npm run dev
```

然后访问 http://localhost:5173

## 自定义配置

- 修改端口：编辑 `backend/server.js` 中的 `PORT` 常量
- 修改问卷选项：编辑 `frontend/src/views/FormPage.vue` 中的选项数组
