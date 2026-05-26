<template>
  <div class="container">
    <div class="header">
      <h1>📋 客户信息收集</h1>
      <p>请填写以下信息，我们将为您提供更好的服务</p>
    </div>
    
    <form @submit.prevent="handleSubmit" class="form">
      <!-- 基本信息 -->
      <div class="section">
        <div class="section-title">基本信息</div>
        
        <div class="form-group">
          <label>姓名 <span class="required">*</span></label>
          <input v-model="form.name" type="text" placeholder="请输入您的姓名" required />
        </div>
        
        <div class="form-group">
          <label>手机号 <span class="required">*</span></label>
          <input v-model="form.phone" type="tel" placeholder="请输入11位手机号" required maxlength="11" />
        </div>
        
        <div class="form-group">
          <label>邮箱</label>
          <input v-model="form.email" type="email" placeholder="请输入您的邮箱" />
        </div>
        
        <div class="form-group">
          <label>公司名称</label>
          <input v-model="form.company" type="text" placeholder="请输入公司名称" />
        </div>
        
        <div class="form-group">
          <label>联系地址</label>
          <input v-model="form.address" type="text" placeholder="请输入您的地址" />
        </div>
      </div>
      
      <!-- 问卷调查 -->
      <div class="section">
        <div class="section-title">问卷调查</div>
        
        <div class="form-group">
          <label>1. 您是如何了解到我们的？</label>
          <div class="radio-group">
            <label class="radio-item" v-for="opt in q1Options" :key="opt">
              <input type="radio" v-model="form.survey_q1" :value="opt" />
              <span>{{ opt }}</span>
            </label>
          </div>
        </div>
        
        <div class="form-group">
          <label>2. 您最感兴趣的服务是？</label>
          <div class="radio-group">
            <label class="radio-item" v-for="opt in q2Options" :key="opt">
              <input type="radio" v-model="form.survey_q2" :value="opt" />
              <span>{{ opt }}</span>
            </label>
          </div>
        </div>
        
        <div class="form-group">
          <label>3. 您的预算范围是？</label>
          <div class="radio-group">
            <label class="radio-item" v-for="opt in q3Options" :key="opt">
              <input type="radio" v-model="form.survey_q3" :value="opt" />
              <span>{{ opt }}</span>
            </label>
          </div>
        </div>
        
        <div class="form-group">
          <label>备注说明</label>
          <textarea v-model="form.remarks" placeholder="请输入其他需要说明的内容" rows="3"></textarea>
        </div>
      </div>
      
      <button type="submit" class="submit-btn" :disabled="loading">
        {{ loading ? '提交中...' : '提交信息' }}
      </button>
    </form>
    
    <div v-if="errorMsg" class="error-msg">{{ errorMsg }}</div>
  </div>
</template>

<script>
import { ref } from 'vue'
import { useRouter } from 'vue-router'

export default {
  setup() {
    const router = useRouter()
    const loading = ref(false)
    const errorMsg = ref('')
    
    const form = ref({
      name: '',
      phone: '',
      email: '',
      company: '',
      address: '',
      survey_q1: '',
      survey_q2: '',
      survey_q3: '',
      remarks: ''
    })
    
    const q1Options = ['朋友推荐', '网络搜索', '社交媒体', '线下活动', '其他']
    const q2Options = ['产品咨询', '技术支持', '商务合作', '售后服务', '其他']
    const q3Options = ['1万以下', '1-5万', '5-10万', '10万以上', '暂未确定']
    
    const handleSubmit = async () => {
      loading.value = true
      errorMsg.value = ''
      
      try {
        const res = await fetch('/api/submit', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(form.value)
        })
        
        const data = await res.json()
        
        if (data.success) {
          router.push('/success')
        } else {
          errorMsg.value = data.message
        }
      } catch (e) {
        errorMsg.value = '网络错误，请检查网络后重试'
      } finally {
        loading.value = false
      }
    }
    
    return { form, loading, errorMsg, q1Options, q2Options, q3Options, handleSubmit }
  }
}
</script>

<style scoped>
.container {
  max-width: 500px;
  margin: 0 auto;
  padding: 20px;
  background: #f5f7fa;
  min-height: 100vh;
}

.header {
  text-align: center;
  padding: 30px 0;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  margin: -20px -20px 20px -20px;
  color: white;
}

.header h1 {
  font-size: 24px;
  margin-bottom: 10px;
}

.header p {
  font-size: 14px;
  opacity: 0.9;
}

.section {
  background: white;
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 15px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.05);
}

.section-title {
  font-size: 16px;
  font-weight: 600;
  color: #333;
  margin-bottom: 15px;
  padding-bottom: 10px;
  border-bottom: 1px solid #eee;
}

.form-group {
  margin-bottom: 15px;
}

.form-group label {
  display: block;
  font-size: 14px;
  color: #666;
  margin-bottom: 8px;
}

.required {
  color: #e74c3c;
}

input[type="text"],
input[type="tel"],
input[type="email"],
textarea {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  font-size: 14px;
  transition: border-color 0.3s;
}

input:focus,
textarea:focus {
  outline: none;
  border-color: #667eea;
}

.radio-group {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.radio-item {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  font-size: 14px;
  color: #333;
}

.radio-item input {
  width: 18px;
  height: 18px;
}

.submit-btn {
  width: 100%;
  padding: 14px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border: none;
  border-radius: 8px;
  font-size: 16px;
  font-weight: 500;
  cursor: pointer;
  transition: opacity 0.3s;
}

.submit-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.error-msg {
  background: #fee;
  color: #c00;
  padding: 12px;
  border-radius: 8px;
  margin-top: 15px;
  text-align: center;
  font-size: 14px;
}
</style>
