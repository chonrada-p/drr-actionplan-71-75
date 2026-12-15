import { createApp } from 'vue'
import './style.css'
import './theme.css'
import App from './App.vue'

// พิมพ์ /admin หรือ #admin -> ไปหน้าเพิ่มข่าว
if (import.meta.env.MODE === 'development' && (/\/admin\/?$/.test(location.pathname) || location.hash === '#admin')) {
  location.replace(location.pathname.replace(/\/admin\/?$/, '/') + 'admin.html')
} else {
  createApp(App).mount('#app')
}
