/* =============================================
   Randev Admin Dashboard JavaScript
   Alpine.js stores + HTMX config + helpers
   ============================================= */

// ===== Alpine.js Init =====
document.addEventListener('alpine:init', () => {

  // ===== Auth Store =====
  Alpine.store('auth', {
    user: null,
    token: null,
    isLoggedIn: false,

    init() {
      const raw = localStorage.getItem('admin_auth');
      if (raw) {
        try { const d = JSON.parse(raw); this.user = d; this.token = d.token; this.isLoggedIn = true; }
        catch (e) { this.logout(); }
      }
    },

    logout() {
      this.user = null; this.token = null; this.isLoggedIn = false;
      localStorage.removeItem('admin_auth');
      window.location.href = 'index.html';
    }
  });

  // ===== Navigation Store =====
  Alpine.store('nav', {
    sidebarOpen: false,
    sidebarCollapsed: localStorage.getItem('sidebar_collapsed') === 'true',
    currentPage: 'dashboard',
    mobileMenuOpen: false,

    init() {
      this.currentPage = window.location.pathname.split('/').pop().replace('.html', '') || 'dashboard';
    },

    toggleSidebar() {
      if (window.innerWidth < 1024) {
        this.sidebarOpen = !this.sidebarOpen;
      } else {
        this.sidebarCollapsed = !this.sidebarCollapsed;
        localStorage.setItem('sidebar_collapsed', this.sidebarCollapsed);
      }
    },

    closeSidebar() {
      this.sidebarOpen = false;
    }
  });

  // ===== Notifications Store =====
  Alpine.store('notifications', {
    items: [],
    unread: 0,

    add(message, type = 'info', duration = 4000) {
      const id = Date.now() + Math.random();
      this.items.push({ id, message, type, duration });
      if (type !== 'info') this.unread++;
      if (duration > 0) setTimeout(() => this.remove(id), duration);
      return id;
    },

    remove(id) {
      const idx = this.items.findIndex(i => i.id === id);
      if (idx > -1) { if (this.items[idx].type !== 'info') this.unread = Math.max(0, this.unread - 1); this.items.splice(idx, 1); }
    },

    clearAll() { this.items = []; this.unread = 0; }
  });

  // ===== Theme Store =====
  Alpine.store('theme', {
    dark: false,

    init() {
      const saved = localStorage.getItem('admin_theme');
      const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
      this.dark = saved === null ? prefersDark : saved === 'dark';
      this.apply();
      window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', e => {
        if (localStorage.getItem('admin_theme') === null) { this.dark = e.matches; this.apply(); }
      });
    },

    toggle() { this.dark = !this.dark; localStorage.setItem('admin_theme', this.dark ? 'dark' : 'light'); this.apply(); },

    apply() {
      if (this.dark) document.documentElement.classList.add('dark');
      else document.documentElement.classList.remove('dark');
    }
  });

  // ===== Toast Component =====
  Alpine.data('toastContainer', () => ({
    toasts: [],
    add(message, type = 'info', duration = 4000) {
      const id = Date.now() + Math.random();
      this.toasts.push({ id, message, type, leaving: false });
      if (duration > 0) setTimeout(() => this.dismiss(id), duration);
    },
    dismiss(id) {
      const t = this.toasts.find(x => x.id === id);
      if (t) { t.leaving = true; setTimeout(() => { this.toasts = this.toasts.filter(x => x.id !== id); }, 300); }
    }
  }));

  // ===== Modal Component =====
  Alpine.data('modal', (initialOpen = false) => ({
    open: initialOpen,
    init() {
      this.$watch('open', v => {
        if (v) { document.body.style.overflow = 'hidden'; this.$nextTick(() => { const el = this.$refs.modalPanel; if (el) el.focus(); }); }
        else document.body.style.overflow = '';
      });
    },
    close() { this.open = false; },
    closeOnEscape(e) { if (e.key === 'Escape') this.close(); },
    closeOnBackdrop(e) { if (e.target === e.currentTarget) this.close(); }
  }));

  // ===== Dropdown Component =====
  Alpine.data('dropdown', () => ({
    open: false,
    toggle() { this.open = !this.open; },
    close() { this.open = false; },
    closeOnEscape(e) { if (e.key === 'Escape') this.close(); }
  }));

  // ===== Data Table Component =====
  Alpine.data('dataTable', (data = []) => ({
    items: data,
    search: '',
    sortKey: '',
    sortDir: 'asc',
    currentPage: 1,
    perPage: 10,
    selected: [],

    get filtered() {
      let r = this.items;
      if (this.search) {
        const q = this.search.toLowerCase();
        r = r.filter(row => Object.values(row).some(v => String(v).toLowerCase().includes(q)));
      }
      if (this.sortKey) {
        r = [...r].sort((a, b) => {
          const av = a[this.sortKey], bv = b[this.sortKey];
          if (av == null) return 1; if (bv == null) return -1;
          const c = typeof av === 'string' ? av.localeCompare(bv) : av > bv ? 1 : av < bv ? -1 : 0;
          return this.sortDir === 'asc' ? c : -c;
        });
      }
      return r;
    },

    get paginated() {
      const start = (this.currentPage - 1) * this.perPage;
      return this.filtered.slice(start, start + this.perPage);
    },

    get totalPages() { return Math.max(1, Math.ceil(this.filtered.length / this.perPage)); },

    sort(key) {
      if (this.sortKey === key) this.sortDir = this.sortDir === 'asc' ? 'desc' : 'asc';
      else { this.sortKey = key; this.sortDir = 'asc'; }
      this.currentPage = 1;
    },

    toggleSelect(id) {
      const idx = this.selected.indexOf(id);
      if (idx > -1) this.selected.splice(idx, 1);
      else this.selected.push(id);
    },

    selectAll() {
      const ids = this.paginated.map(r => r.id);
      const all = ids.every(id => this.selected.includes(id));
      if (all) this.selected = this.selected.filter(id => !ids.includes(id));
      else ids.forEach(id => { if (!this.selected.includes(id)) this.selected.push(id); });
    }
  }));

  // ===== KPI Cards Data =====
  Alpine.data('kpiCards', () => ({
    cards: [
      { label: 'Total Businesses', value: 0, change: 0, icon: 'building', color: 'blue', format: 'number' },
      { label: 'Active Stores', value: 0, change: 0, icon: 'store', color: 'green', format: 'number' },
      { label: "Today's Bookings", value: 0, change: 0, icon: 'calendar', color: 'purple', format: 'number' },
      { label: 'Registered Users', value: 0, change: 0, icon: 'users', color: 'orange', format: 'number' },
      { label: 'Revenue (Month)', value: 0, change: 0, icon: 'dollar', color: 'emerald', format: 'currency' }
    ],
    init() { this.loadData(); },
    async loadData() {
      // Demo data - replace with API call
      this.cards = [
        { label: 'Total Businesses', value: 1428, change: 12.5, icon: 'building', color: 'blue', format: 'number' },
        { label: 'Active Stores', value: 3892, change: 8.2, icon: 'store', color: 'green', format: 'number' },
        { label: "Today's Bookings", value: 1847, change: -3.1, icon: 'calendar', color: 'purple', format: 'number' },
        { label: 'Registered Users', value: 56234, change: 23.8, icon: 'users', color: 'orange', format: 'number' },
        { label: 'Revenue (Month)', value: 84750, change: 15.3, icon: 'dollar', color: 'emerald', format: 'currency' }
      ];
    },
    formatValue(card) {
      if (card.format === 'currency') return '$' + card.value.toLocaleString();
      return card.value.toLocaleString();
    }
  }));

  // ===== Chart Helpers =====
  Alpine.data('bookingChart', () => ({
    chart: null,
    init() { this.$nextTick(() => this.render()); },
    render() {
      const ctx = document.getElementById('bookingChart');
      if (!ctx || typeof Chart === 'undefined') return;
      this.chart = new Chart(ctx, {
        type: 'line',
        data: {
          labels: this.last30Days(),
          datasets: [{
            label: 'Bookings',
            data: this.randomData(30, 40, 180),
            borderColor: '#3b82f6',
            backgroundColor: 'rgba(59, 130, 246, 0.1)',
            borderWidth: 2,
            fill: true,
            tension: 0.4,
            pointRadius: 2,
            pointHoverRadius: 5
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          plugins: { legend: { display: false }, tooltip: { mode: 'index', intersect: false } },
          scales: {
            x: { grid: { display: false }, ticks: { maxTicksLimit: 8, color: '#9ca3af' } },
            y: { grid: { color: 'rgba(156, 163, 175, 0.15)' }, ticks: { color: '#9ca3af' } }
          }
        }
      });
    },
    last30Days() {
      const d = [];
      for (let i = 29; i >= 0; i--) { const n = new Date(); n.setDate(n.getDate() - i); d.push(n.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })); }
      return d;
    },
    randomData(n, min, max) { return Array.from({ length: n }, () => Math.floor(Math.random() * (max - min) + min)); }
  }));

  Alpine.data('categoryChart', () => ({
    chart: null,
    init() { this.$nextTick(() => this.render()); },
    render() {
      const ctx = document.getElementById('categoryChart');
      if (!ctx || typeof Chart === 'undefined') return;
      this.chart = new Chart(ctx, {
        type: 'doughnut',
        data: {
          labels: ['Beauty', 'Health', 'Fitness', 'Automotive', 'Home Services', 'Food', 'Other'],
          datasets: [{
            data: [28, 22, 18, 12, 10, 7, 3],
            backgroundColor: ['#3b82f6', '#10b981', '#8b5cf6', '#f59e0b', '#ef4444', '#06b6d4', '#9ca3af'],
            borderWidth: 0
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          plugins: { legend: { position: 'right', labels: { color: '#9ca3af', padding: 16, usePointStyle: true, pointStyleWidth: 10 } } }
        }
      });
    }
  }));
});

// ===== HTMX Config =====
document.addEventListener('htmx:configRequest', (e) => {
  const auth = Alpine && Alpine.store('auth');
  if (auth && auth.token) {
    e.detail.headers['Authorization'] = 'Bearer ' + auth.token;
  }
  e.detail.headers['X-Requested-With'] = 'XMLHttpRequest';
});

document.addEventListener('htmx:responseError', (e) => {
  const notif = Alpine && Alpine.store('notifications');
  if (notif) notif.add('Request failed. Please try again.', 'error');
});

// ===== API Helpers =====
const api = {
  baseUrl: '/api/v1',

  async request(endpoint, options = {}) {
    const auth = JSON.parse(localStorage.getItem('admin_auth') || '{}');
    const url = this.baseUrl + endpoint;
    const opts = {
      headers: {
        'Content-Type': 'application/json',
        'Authorization': auth.token ? `Bearer ${auth.token}` : '',
        ...options.headers
      },
      ...options
    };
    if (opts.body && typeof opts.body === 'object') opts.body = JSON.stringify(opts.body);

    try {
      const res = await fetch(url, opts);
      if (res.status === 401) { localStorage.removeItem('admin_auth'); window.location.href = 'index.html'; return; }
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      return await res.json();
    } catch (err) {
      const notif = Alpine && Alpine.store('notifications');
      if (notif) notif.add(err.message, 'error');
      throw err;
    }
  },

  get(endpoint)   { return this.request(endpoint, { method: 'GET' }); },
  post(endpoint, body)   { return this.request(endpoint, { method: 'POST', body }); },
  put(endpoint, body)    { return this.request(endpoint, { method: 'PUT', body }); },
  patch(endpoint, body)  { return this.request(endpoint, { method: 'PATCH', body }); },
  delete(endpoint)       { return this.request(endpoint, { method: 'DELETE' }); }
};

// ===== Auth Guard =====
function requireAuth() {
  const auth = localStorage.getItem('admin_auth');
  if (!auth && !window.location.pathname.includes('index.html')) {
    window.location.href = 'index.html';
  }
}

// ===== Utility Functions =====
function formatDate(date, opts = {}) {
  return new Date(date).toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric', ...opts });
}

function formatTime(date) {
  return new Date(date).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });
}

function formatCurrency(amount, currency = 'USD') {
  return new Intl.NumberFormat('en-US', { style: 'currency', currency }).format(amount);
}

function debounce(fn, ms) {
  let t;
  return (...args) => { clearTimeout(t); t = setTimeout(() => fn(...args), ms); };
}

function escapeHtml(str) {
  const d = document.createElement('div');
  d.textContent = str;
  return d.innerHTML;
}

// Run auth guard on page load
document.addEventListener('DOMContentLoaded', requireAuth);
