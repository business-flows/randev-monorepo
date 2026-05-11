/* =============================================
   Randev Booking Widget JavaScript
   Alpine.js multi-step booking flow
   ============================================= */

document.addEventListener('alpine:init', () => {

  Alpine.data('bookingWidget', () => ({
    /* ---- Config (from parent via postMessage or URL params) ---- */
    config: {
      businessId: '{{BUSINESS_ID|123}}',
      businessName: '{{BUSINESS_NAME|Glamour Salon}}',
      businessInitials: '{{BUSINESS_INITIALS|GS}}',
      storeName: '{{STORE_NAME|Downtown Location}}',
      storeId: '{{STORE_ID|1}}',
      showClose: false,
      closeUrl: '#'
    },

    /* ---- Steps ---- */
    steps: [
      { id: 1, label: 'Service' },
      { id: 2, label: 'Staff' },
      { id: 3, label: 'Date' },
      { id: 4, label: 'Time' },
      { id: 5, label: 'Details' }
    ],
    currentStep: 1,

    /* ---- Selection State ---- */
    selectedService: null,
    selectedStaff: null,
    selectedDate: null,
    selectedTime: null,
    clientInfo: { name: '', phone: '', email: '', notes: '' },

    /* ---- UI State ---- */
    activeCategory: 'All',
    calendarMonth: new Date().getMonth(),
    calendarYear: new Date().getFullYear(),
    loading: false,
    errors: {},
    bookingId: '',

    /* ---- Data ---- */
    categories: ['All', 'Hair', 'Nails', 'Spa', 'Facial', 'Other'],

    services: [
      { id: 1, name: 'Haircut & Styling', category: 'Hair', description: 'Professional haircut with wash and style', price: 55, duration: '60 min', image: 'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=200&h=200&fit=crop' },
      { id: 2, name: 'Hair Coloring', category: 'Hair', description: 'Full color with premium products', price: 85, duration: '90 min', image: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=200&h=200&fit=crop' },
      { id: 3, name: 'Blowout', category: 'Hair', description: 'Wash, blow dry, and style', price: 40, duration: '45 min', image: 'https://images.unsplash.com/photo-1527799820374-dcf8d9d4a388?w=200&h=200&fit=crop' },
      { id: 4, name: 'Manicure', category: 'Nails', description: 'Classic manicure with polish', price: 25, duration: '30 min', image: 'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=200&h=200&fit=crop' },
      { id: 5, name: 'Pedicure', category: 'Nails', description: 'Relaxing foot spa and polish', price: 35, duration: '45 min', image: 'https://images.unsplash.com/photo-1519014816548-bf5fe059798b?w=200&h=200&fit=crop' },
      { id: 6, name: 'Gel Nails', category: 'Nails', description: 'Long-lasting gel manicure', price: 45, duration: '50 min', image: 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?w=200&h=200&fit=crop' },
      { id: 7, name: 'Swedish Massage', category: 'Spa', description: 'Full body relaxation massage', price: 90, duration: '60 min', image: 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=200&h=200&fit=crop' },
      { id: 8, name: 'Deep Tissue', category: 'Spa', description: 'Intense muscle therapy', price: 110, duration: '60 min', image: 'https://images.unsplash.com/photo-1600334129128-685c5582fd35?w=200&h=200&fit=crop' },
      { id: 9, name: 'Facial Treatment', category: 'Facial', description: 'Deep cleansing and moisturizing', price: 75, duration: '60 min', image: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=200&h=200&fit=crop' },
      { id: 10, name: 'Anti-Aging Facial', category: 'Facial', description: 'Advanced anti-aging treatment', price: 120, duration: '75 min', image: 'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=200&h=200&fit=crop' }
    ],

    staff: [
      { id: 1, name: 'Sarah Johnson', role: 'Senior Stylist', photo: 'https://images.unsplash.com/photo-1580618672591-eb180b1a973f?w=200&h=200&fit=crop' },
      { id: 2, name: 'Michael Chen', role: 'Barber', photo: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop' },
      { id: 3, name: 'Emily Davis', role: 'Nail Artist', photo: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200&h=200&fit=crop' },
      { id: 4, name: 'Lisa Wong', role: 'Massage Therapist', photo: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&h=200&fit=crop' },
      { id: 5, name: 'Any Available', role: 'First Available', photo: '' }
    ],

    /* ---- Computed ---- */
    get filteredServices() {
      if (this.activeCategory === 'All') return this.services;
      return this.services.filter(s => s.category === this.activeCategory);
    },

    get calendarMonthYear() {
      return new Date(this.calendarYear, this.calendarMonth).toLocaleDateString('en-US', { month: 'long', year: 'numeric' });
    },

    get calendarDays() {
      const days = [];
      const firstDay = new Date(this.calendarYear, this.calendarMonth, 1);
      const lastDay = new Date(this.calendarYear, this.calendarMonth + 1, 0);
      const startPadding = firstDay.getDay();
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      // Padding days
      for (let i = 0; i < startPadding; i++) days.push({ date: null, dayNum: '', available: false });

      // Actual days
      for (let d = 1; d <= lastDay.getDate(); d++) {
        const date = new Date(this.calendarYear, this.calendarMonth, d);
        const isPast = date < today;
        const isSunday = date.getDay() === 0;
        days.push({
          date: date.toISOString().split('T')[0],
          dayNum: d,
          available: !isPast && !isSunday
        });
      }

      return days;
    },

    get timeSlots() {
      const date = this.selectedDate;
      if (!date) return {};

      const dayOfWeek = new Date(date).getDay();
      const isSaturday = dayOfWeek === 6;

      // Generate time slots based on day
      const morning = [];
      const afternoon = [];
      const evening = [];

      const startHour = isSaturday ? 10 : 9;
      const endHour = isSaturday ? 16 : 18;

      for (let h = startHour; h < endHour; h++) {
        const slots = [
          { time: `${h}:00`, available: Math.random() > 0.3 },
          { time: `${h}:30`, available: Math.random() > 0.4 }
        ];
        if (h < 12) morning.push(...slots);
        else if (h < 16) afternoon.push(...slots);
        else evening.push(...slots);
      }

      const result = {};
      if (morning.length) result['Morning'] = morning;
      if (afternoon.length) result['Afternoon'] = afternoon;
      if (evening.length) result['Evening'] = evening;
      return result;
    },

    /* ---- Methods ---- */
    init() {
      // Parse URL params for config
      const params = new URLSearchParams(window.location.search);
      if (params.get('businessId')) this.config.businessId = params.get('businessId');
      if (params.get('storeId')) this.config.storeId = params.get('storeId');
      if (params.get('name')) this.config.businessName = params.get('name');

      // Listen for postMessage from parent (for iframe embedding)
      window.addEventListener('message', (e) => {
        if (e.data?.type === 'randev:config') {
          Object.assign(this.config, e.data.config);
        }
      });

      // Notify parent we're ready
      if (window.parent !== window) {
        window.parent.postMessage({ type: 'randev:ready' }, '*');
      }
    },

    selectService(service) {
      this.selectedService = service;
      this.errors.service = '';
    },

    selectStaff(member) {
      this.selectedStaff = member;
      this.errors.staff = '';
    },

    selectDate(date) {
      this.selectedDate = date;
      this.selectedTime = null;
      this.errors.date = '';
    },

    selectTime(time) {
      this.selectedTime = time;
      this.errors.time = '';
    },

    isSelectedDate(date) {
      return this.selectedDate === date;
    },

    goToStep(step) {
      this.errors = {};

      // Validation
      if (step === 2 && !this.selectedService) { this.errors.service = 'Please select a service'; return; }
      if (step === 3) { /* staff is optional */ }
      if (step === 4 && !this.selectedDate) { this.errors.date = 'Please select a date'; return; }
      if (step === 5 && !this.selectedTime) { this.errors.time = 'Please select a time'; return; }

      if (step === 6) {
        if (!this.clientInfo.name || !this.clientInfo.phone || !this.clientInfo.email) return;
        this.submitBooking();
        return;
      }

      this.currentStep = step;

      // Notify parent of step change
      if (window.parent !== window) {
        window.parent.postMessage({ type: 'randev:stepChange', step }, '*');
      }
    },

    async submitBooking() {
      this.loading = true;

      try {
        // Simulate API call
        await new Promise(resolve => setTimeout(resolve, 1500));

        this.bookingId = 'RDV-' + Date.now().toString(36).toUpperCase();
        this.currentStep = 6;

        // Notify parent of successful booking
        if (window.parent !== window) {
          window.parent.postMessage({
            type: 'randev:bookingConfirmed',
            booking: {
              id: this.bookingId,
              service: this.selectedService?.name,
              date: this.selectedDate,
              time: this.selectedTime,
              client: this.clientInfo.name,
              email: this.clientInfo.email
            }
          }, '*');
        }
      } catch (err) {
        console.error('Booking failed:', err);
        this.errors.submit = 'Booking failed. Please try again.';
      } finally {
        this.loading = false;
      }
    },

    reset() {
      this.currentStep = 1;
      this.selectedService = null;
      this.selectedStaff = null;
      this.selectedDate = null;
      this.selectedTime = null;
      this.clientInfo = { name: '', phone: '', email: '', notes: '' };
      this.errors = {};
      this.bookingId = '';
      this.activeCategory = 'All';
    },

    prevMonth() {
      this.calendarMonth--;
      if (this.calendarMonth < 0) { this.calendarMonth = 11; this.calendarYear--; }
    },

    nextMonth() {
      this.calendarMonth++;
      if (this.calendarMonth > 11) { this.calendarMonth = 0; this.calendarYear++; }
    },

    formatDateLong(dateStr) {
      return new Date(dateStr + 'T00:00:00').toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric', year: 'numeric' });
    },

    formatDateShort(dateStr) {
      return new Date(dateStr + 'T00:00:00').toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
    },

    calendarLink() {
      const start = new Date(this.selectedDate + 'T' + (this.selectedTime || '09:00'));
      const end = new Date(start.getTime() + (this.selectedService?.duration ? parseInt(this.selectedService.duration) * 60000 : 3600000));
      const fmt = (d) => d.toISOString().replace(/[-:]/g, '').split('.')[0] + 'Z';
      return `https://calendar.google.com/calendar/render?action=TEMPLATE&text=Appointment+at+${encodeURIComponent(this.config.businessName)}&dates=${fmt(start)}/${fmt(end)}&details=${encodeURIComponent(this.selectedService?.name || '')}`;
    }
  }));

});
