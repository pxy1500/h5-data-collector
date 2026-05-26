import { createApp } from 'vue'
import { createRouter, createWebHistory } from 'vue-router'
import App from './App.vue'
import FormPage from './views/FormPage.vue'
import SuccessPage from './views/SuccessPage.vue'
import AdminPage from './views/AdminPage.vue'

const routes = [
  { path: '/', component: FormPage },
  { path: '/success', component: SuccessPage },
  { path: '/admin', component: AdminPage }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

const app = createApp(App)
app.use(router)
app.mount('#app')
