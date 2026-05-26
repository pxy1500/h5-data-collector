const express = require('express');
const cors = require('cors');
const Database = require('better-sqlite3');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 3000;

// 中间件
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, '../frontend/dist')));

// 初始化数据库 - 适配Render磁盘挂载
const dbDir = process.env.RENDER_DISK_PATH || __dirname;
const dbPath = path.join(dbDir, 'data.db');

// 确保目录存在
if (!fs.existsSync(dbDir)) {
  fs.mkdirSync(dbDir, { recursive: true });
}

const db = new Database(dbPath);

// 创建表
db.exec(`
  CREATE TABLE IF NOT EXISTS submissions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    address TEXT,
    company TEXT,
    survey_q1 TEXT,
    survey_q2 TEXT,
    survey_q3 TEXT,
    remarks TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  )
`);

// API: 提交数据
app.post('/api/submit', (req, res) => {
  try {
    const { name, phone, email, address, company, survey_q1, survey_q2, survey_q3, remarks } = req.body;
    
    // 验证必填字段
    if (!name || !phone) {
      return res.status(400).json({ success: false, message: '姓名和手机号为必填项' });
    }
    
    // 手机号格式验证
    const phoneRegex = /^1[3-9]\d{9}$/;
    if (!phoneRegex.test(phone)) {
      return res.status(400).json({ success: false, message: '请输入正确的手机号' });
    }
    
    const stmt = db.prepare(`
      INSERT INTO submissions (name, phone, email, address, company, survey_q1, survey_q2, survey_q3, remarks)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);
    
    stmt.run(name, phone, email || '', address || '', company || '', survey_q1 || '', survey_q2 || '', survey_q3 || '', remarks || '');
    
    res.json({ success: true, message: '提交成功！感谢您的参与' });
  } catch (error) {
    console.error('提交错误:', error);
    res.status(500).json({ success: false, message: '服务器错误，请稍后重试' });
  }
});

// API: 获取所有数据
app.get('/api/submissions', (req, res) => {
  try {
    const stmt = db.prepare('SELECT * FROM submissions ORDER BY created_at DESC');
    const rows = stmt.all();
    res.json({ success: true, data: rows });
  } catch (error) {
    console.error('查询错误:', error);
    res.status(500).json({ success: false, message: '查询失败' });
  }
});

// API: 删除数据
app.delete('/api/submissions/:id', (req, res) => {
  try {
    const { id } = req.params;
    const stmt = db.prepare('DELETE FROM submissions WHERE id = ?');
    stmt.run(id);
    res.json({ success: true, message: '删除成功' });
  } catch (error) {
    console.error('删除错误:', error);
    res.status(500).json({ success: false, message: '删除失败' });
  }
});

// API: 导出数据
app.get('/api/export', (req, res) => {
  try {
    const stmt = db.prepare('SELECT * FROM submissions ORDER BY created_at DESC');
    const rows = stmt.all();
    
    // 生成CSV
    const headers = ['ID', '姓名', '手机号', '邮箱', '地址', '公司', '问题1', '问题2', '问题3', '备注', '提交时间'];
    const csv = [headers.join(',')];
    
    rows.forEach(row => {
      csv.push([
        row.id,
        row.name,
        row.phone,
        row.email,
        row.address,
        row.company,
        row.survey_q1,
        row.survey_q2,
        row.survey_q3,
        row.remarks,
        row.created_at
      ].map(v => `"${(v || '').toString().replace(/"/g, '""')}"`).join(','));
    });
    
    res.setHeader('Content-Type', 'text/csv; charset=utf-8');
    res.setHeader('Content-Disposition', 'attachment; filename=submissions.csv');
    res.send('\uFEFF' + csv.join('\n'));
  } catch (error) {
    console.error('导出错误:', error);
    res.status(500).json({ success: false, message: '导出失败' });
  }
});

// 前端路由回退
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, '../frontend/dist/index.html'));
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 服务器运行在 http://0.0.0.0:${PORT}`);
  console.log(`📝 数据提交页面: http://服务器IP:${PORT}`);
  console.log(`📊 管理后台: http://服务器IP:${PORT}/admin`);
});
