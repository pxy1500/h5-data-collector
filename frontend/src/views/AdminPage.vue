<template>
  <div class="container">
    <div class="header">
      <h1>📊 数据管理后台</h1>
      <div class="actions">
        <button @click="fetchData" class="refresh-btn">🔄 刷新</button>
        <button @click="exportData" class="export-btn">📥 导出CSV</button>
        <a href="/" class="home-link">📝 填写表单</a>
      </div>
    </div>
    
    <div class="stats">
      <div class="stat-card">
        <div class="stat-num">{{ submissions.length }}</div>
        <div class="stat-label">总提交数</div>
      </div>
    </div>
    
    <div v-if="loading" class="loading">加载中...</div>
    
    <div v-else-if="submissions.length === 0" class="empty">
      暂无数据
    </div>
    
    <div v-else class="table-wrapper">
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>姓名</th>
            <th>手机号</th>
            <th>邮箱</th>
            <th>公司</th>
            <th>渠道</th>
            <th>意向</th>
            <th>预算</th>
            <th>提交时间</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in submissions" :key="item.id">
            <td>{{ item.id }}</td>
            <td>{{ item.name }}</td>
            <td>{{ item.phone }}</td>
            <td>{{ item.email || '-' }}</td>
            <td>{{ item.company || '-' }}</td>
            <td>{{ item.survey_q1 || '-' }}</td>
            <td>{{ item.survey_q2 || '-' }}</td>
            <td>{{ item.survey_q3 || '-' }}</td>
            <td>{{ formatDate(item.created_at) }}</td>
            <td>
              <button @click="viewDetail(item)" class="view-btn">查看</button>
              <button @click="deleteItem(item.id)" class="delete-btn">删除</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    
    <!-- 详情弹窗 -->
    <div v-if="showDetail" class="modal" @click.self="showDetail = false">
      <div class="modal-content">
        <h2>详细信息</h2>
        <div class="detail-item" v-for="(value, key) in detailData" :key="key">
          <span class="label">{{ key }}:</span>
          <span class="value">{{ value || '-' }}</span>
        </div>
        <button @click="showDetail = false" class="close-btn">关闭</button>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'

export default {
  setup() {
    const submissions = ref([])
    const loading = ref(true)
    const showDetail = ref(false)
    const detailData = ref({})
    
    const fetchData = async () => {
      loading.value = true
      try {
        const res = await fetch('/api/submissions')
        const data = await res.json()
        if (data.success) {
          submissions.value = data.data
        }
      } catch (e) {
        alert('获取数据失败')
      } finally {
        loading.value = false
      }
    }
    
    const deleteItem = async (id) => {
      if (!confirm('确定要删除这条记录吗？')) return
      
      try {
        const res = await fetch(`/api/submissions/${id}`, { method: 'DELETE' })
        const data = await res.json()
        if (data.success) {
          submissions.value = submissions.value.filter(s => s.id !== id)
        }
      } catch (e) {
        alert('删除失败')
      }
    }
    
    const exportData = () => {
      window.location.href = '/api/export'
    }
    
    const formatDate = (date) => {
      if (!date) return '-'
      return new Date(date).toLocaleString('zh-CN')
    }
    
    const viewDetail = (item) => {
      detailData.value = {
        'ID': item.id,
        '姓名': item.name,
        '手机号': item.phone,
        '邮箱': item.email,
        '公司': item.company,
        '地址': item.address,
        '了解渠道': item.survey_q1,
        '感兴趣服务': item.survey_q2,
        '预算范围': item.survey_q3,
        '备注': item.remarks,
        '提交时间': formatDate(item.created_at)
      }
      showDetail.value = true
    }
    
    onMounted(fetchData)
    
    return { submissions, loading, showDetail, detailData, fetchData, deleteItem, exportData, formatDate, viewDetail }
  }
}
</script>

<style scoped>
.container {
  padding: 20px;
  background: #f5f7fa;
  min-height: 100vh;
}

.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 15px;
  margin-bottom: 20px;
}

.header h1 {
  font-size: 24px;
  color: #333;
}

.actions {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.refresh-btn, .export-btn {
  padding: 8px 16px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 14px;
}

.refresh-btn { background: #3498db; color: white; }
.export-btn { background: #27ae60; color: white; }
.home-link {
  padding: 8px 16px;
  background: #667eea;
  color: white;
  border-radius: 6px;
  text-decoration: none;
  font-size: 14px;
}

.stats {
  margin-bottom: 20px;
}

.stat-card {
  background: white;
  padding: 20px;
  border-radius: 8px;
  text-align: center;
  box-shadow: 0 2px 8px rgba(0,0,0,0.05);
}

.stat-num {
  font-size: 36px;
  font-weight: bold;
  color: #667eea;
}

.stat-label {
  color: #666;
  margin-top: 5px;
}

.loading, .empty {
  text-align: center;
  padding: 40px;
  color: #666;
}

.table-wrapper {
  background: white;
  border-radius: 8px;
  overflow-x: auto;
  box-shadow: 0 2px 8px rgba(0,0,0,0.05);
}

table {
  width: 100%;
  border-collapse: collapse;
  min-width: 800px;
}

th, td {
  padding: 12px;
  text-align: left;
  border-bottom: 1px solid #eee;
  font-size: 14px;
}

th {
  background: #f8f9fa;
  font-weight: 600;
  color: #333;
}

.view-btn, .delete-btn {
  padding: 4px 10px;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  font-size: 12px;
  margin-right: 5px;
}

.view-btn { background: #3498db; color: white; }
.delete-btn { background: #e74c3c; color: white; }

.modal {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0,0,0,0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
}

.modal-content {
  background: white;
  padding: 30px;
  border-radius: 12px;
  max-width: 500px;
  width: 90%;
  max-height: 80vh;
  overflow-y: auto;
}

.modal-content h2 {
  margin-bottom: 20px;
  color: #333;
}

.detail-item {
  display: flex;
  padding: 10px 0;
  border-bottom: 1px solid #eee;
}

.detail-item .label {
  width: 100px;
  color: #666;
  flex-shrink: 0;
}

.detail-item .value {
  color: #333;
}

.close-btn {
  width: 100%;
  padding: 12px;
  background: #667eea;
  color: white;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  margin-top: 20px;
}
</style>
