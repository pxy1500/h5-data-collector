<template>
  <div class="container">
    <div class="success-card">
      <div class="icon">✅</div>
      <h1>提交成功！</h1>
      <p>感谢您的参与，我们会尽快与您联系</p>
      
      <div class="info">
        <p>如有紧急需求，请直接联系我们：</p>
        <p class="contact">📞 400-XXX-XXXX</p>
      </div>
      
      <button @click="goBack" class="back-btn">返回首页</button>
    </div>
  </div>
</template>

<script>
import { useRouter } from 'vue-router'

export default {
  setup() {
    const router = useRouter()
    const goBack = () => router.push('/')
    return { goBack }
  }
}
</script>

<style scoped>
.container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px;
}

.success-card {
  background: white;
  border-radius: 16px;
  padding: 40px;
  text-align: center;
  max-width: 400px;
  width: 100%;
  box-shadow: 0 10px 30px rgba(0,0,0,0.2);
}

.icon {
  font-size: 60px;
  margin-bottom: 20px;
}

h1 {
  color: #333;
  font-size: 24px;
  margin-bottom: 10px;
}

p {
  color: #666;
  font-size: 14px;
  line-height: 1.6;
}

.info {
  background: #f8f9fa;
  padding: 15px;
  border-radius: 8px;
  margin: 25px 0;
}

.contact {
  font-size: 18px;
  font-weight: 600;
  color: #667eea;
  margin-top: 8px;
}

.back-btn {
  width: 100%;
  padding: 14px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border: none;
  border-radius: 8px;
  font-size: 16px;
  cursor: pointer;
  transition: opacity 0.3s;
}

.back-btn:hover {
  opacity: 0.9;
}
</style>
