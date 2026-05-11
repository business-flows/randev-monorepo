/* =============================================
   Randev Business Website Template JavaScript
   ============================================= */

document.addEventListener('alpine:init', () => {

  Alpine.data('businessWebsite', () => ({
    /* ---- State ---- */
    scrolled: false,
    mobileMenuOpen: false,
    activeCategory: 'All',
    lightboxOpen: false,
    lightboxIndex: 0,
    activeSection: '',

    /* ---- Business Config (template placeholders) ---- */
    business: {
      name: '{{BUSINESS_NAME|Glamour Salon}}',
      initials: '{{BUSINESS_INITIALS|GS}}',
      tagline: '{{BUSINESS_TAGLINE|Look Your Best, Feel Your Best}}',
      description: '{{BUSINESS_DESCRIPTION|Premium salon services for the whole family. Hair, nails, spa treatments and more.}}',
      about: '{{ABOUT_TEXT|We have been serving our community with excellence for over a decade. Our team of certified professionals is dedicated to providing you with the best experience possible. From hair styling to spa treatments, we offer a wide range of services tailored to your needs.}}',
      phone: '{{PHONE|+1 (555) 123-4567}}',
      email: '{{EMAIL|hello@glamoursalon.com}}',
      stats: {
        years: '{{YEARS|12}}',
        clients: '{{CLIENTS_COUNT|5000}}+',
        services: '{{SERVICES_COUNT|25}}+',
        rating: '{{RATING|4.9}}'
      }
    },

    hours: {
      weekday: '{{WEEKDAY_HOURS|9:00 AM - 6:00 PM}}',
      saturday: '{{SATURDAY_HOURS|10:00 AM - 4:00 PM}}',
      sunday: '{{SUNDAY_HOURS|Closed}}'
    },

    deepLink: '{{APP_DEEP_LINK|https://randev.app/book?business=123}}',

    appStoreLinks: {
      ios: '{{IOS_APP_URL|https://apps.apple.com/app/randev}}',
      android: '{{ANDROID_APP_URL|https://play.google.com/store/apps/details?id=app.randev}}'
    },

    whatsappLink: 'https://wa.me/{{WHATSAPP_NUMBER|15551234567}}',

    /* ---- Images ---- */
    heroImage: '{{HERO_IMAGE|https://images.unsplash.com/photo-1560066984-138dadb4c035?w=1400&h=800&fit=crop}}',
    aboutImage: '{{ABOUT_IMAGE|https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&h=600&fit=crop}}',

    /* ---- Services ---- */
    serviceCategories: ['All', 'Hair', 'Nails', 'Spa', 'Facial', 'Other'],

    services: [
      { id: 1, name: 'Haircut & Styling', category: 'Hair', description: 'Professional haircut with wash, blow dry, and styling.', price: 55, duration: '60 min', image: 'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=600&h=400&fit=crop' },
      { id: 2, name: 'Hair Coloring', category: 'Hair', description: 'Full color treatment with premium ammonia-free products.', price: 85, duration: '90 min', image: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=600&h=400&fit=crop' },
      { id: 3, name: 'Blowout', category: 'Hair', description: 'Wash, blow dry, and style for a polished look.', price: 40, duration: '45 min', image: 'https://images.unsplash.com/photo-1527799820374-dcf8d9d4a388?w=600&h=400&fit=crop' },
      { id: 4, name: 'Manicure', category: 'Nails', description: 'Classic manicure with cuticle care and polish.', price: 25, duration: '30 min', image: 'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=600&h=400&fit=crop' },
      { id: 5, name: 'Pedicure', category: 'Nails', description: 'Relaxing foot soak, exfoliation, and polish.', price: 35, duration: '45 min', image: 'https://images.unsplash.com/photo-1519014816548-bf5fe059798b?w=600&h=400&fit=crop' },
      { id: 6, name: 'Gel Nails', category: 'Nails', description: 'Long-lasting gel manicure with chip-free finish.', price: 45, duration: '50 min', image: 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?w=600&h=400&fit=crop' },
      { id: 7, name: 'Full Body Massage', category: 'Spa', description: 'Relaxing Swedish massage for full body rejuvenation.', price: 90, duration: '60 min', image: 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=600&h=400&fit=crop' },
      { id: 8, name: 'Deep Tissue Massage', category: 'Spa', description: 'Targeted pressure for muscle tension relief.', price: 110, duration: '60 min', image: 'https://images.unsplash.com/photo-1600334129128-685c5582fd35?w=600&h=400&fit=crop' },
      { id: 9, name: 'Facial Treatment', category: 'Facial', description: 'Deep cleansing facial with moisturizing treatment.', price: 75, duration: '60 min', image: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=600&h=400&fit=crop' },
      { id: 10, name: 'Anti-Aging Facial', category: 'Facial', description: 'Advanced treatment to reduce fine lines and wrinkles.', price: 120, duration: '75 min', image: 'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=600&h=400&fit=crop' },
      { id: 11, name: 'Waxing', category: 'Other', description: 'Professional waxing for smooth, hair-free skin.', price: 30, duration: '30 min', image: 'https://images.unsplash.com/photo-1616394584738-fc6e612e71b9?w=600&h=400&fit=crop' },
      { id: 12, name: 'Eyebrow Shaping', category: 'Other', description: 'Precision shaping for perfectly defined brows.', price: 20, duration: '20 min', image: 'https://images.unsplash.com/photo-1583001936395-6b795ca8db10?w=600&h=400&fit=crop' }
    ],

    /* ---- Staff ---- */
    staff: [
      { id: 1, name: '{{STAFF_1_NAME|Sarah Johnson}}', role: '{{STAFF_1_ROLE|Senior Stylist}}', specialty: '{{STAFF_1_SPECIALTY|Hair Color & Balayage}}', photo: '{{STAFF_1_PHOTO|https://images.unsplash.com/photo-1580618672591-eb180b1a973f?w=400&h=400&fit=crop}}' },
      { id: 2, name: '{{STAFF_2_NAME|Michael Chen}}', role: '{{STAFF_2_ROLE|Barber}}', specialty: '{{STAFF_2_SPECIALTY|Men\'s Cuts & Beard}}', photo: '{{STAFF_2_PHOTO|https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop}}' },
      { id: 3, name: '{{STAFF_3_NAME|Emily Davis}}', role: '{{STAFF_3_ROLE|Nail Artist}}', specialty: '{{STAFF_3_SPECIALTY|Gel Art & Design}}', photo: '{{STAFF_3_PHOTO|https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400&h=400&fit=crop}}' },
      { id: 4, name: '{{STAFF_4_NAME|Lisa Wong}}', role: '{{STAFF_4_ROLE|Massage Therapist}}', specialty: '{{STAFF_4_SPECIALTY|Deep Tissue & Swedish}}', photo: '{{STAFF_4_PHOTO|https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400&h=400&fit=crop}}' }
    ],

    /* ---- Gallery ---- */
    gallery: [
      '{{GALLERY_1|https://images.unsplash.com/photo-1560066984-138dadb4c035?w=600&h=600&fit=crop}}',
      '{{GALLERY_2|https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=600&h=600&fit=crop}}',
      '{{GALLERY_3|https://images.unsplash.com/photo-1527799820374-dcf8d9d4a388?w=600&h=600&fit=crop}}',
      '{{GALLERY_4|https://images.unsplash.com/photo-1604654894610-df63bc536371?w=600&h=600&fit=crop}}',
      '{{GALLERY_5|https://images.unsplash.com/photo-1519014816548-bf5fe059798b?w=600&h=600&fit=crop}}',
      '{{GALLERY_6|https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=600&h=600&fit=crop}}',
      '{{GALLERY_7|https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=600&h=600&fit=crop}}',
      '{{GALLERY_8|https://images.unsplash.com/photo-1600334129128-685c5582fd35?w=600&h=600&fit=crop}}'
    ],

    /* ---- Reviews ---- */
    reviews: [
      { name: '{{REVIEW_1_NAME|Jessica Miller}}', rating: 5, text: '{{REVIEW_1_TEXT|Absolutely love this place! Sarah did an amazing job with my hair. The staff is so friendly and the salon is beautiful. Will definitely be coming back!}}', date: '{{REVIEW_1_DATE|Feb 2024}}' },
      { name: '{{REVIEW_2_NAME|David Thompson}}', rating: 5, text: '{{REVIEW_2_TEXT|Best barber experience I\'ve had. Michael really knows his craft. Clean shop, great atmosphere, fair prices. Highly recommend!}}', date: '{{REVIEW_2_DATE|Jan 2024}}' },
      { name: '{{REVIEW_3_NAME|Amanda Lee}}', rating: 5, text: '{{REVIEW_3_TEXT|I got a facial and manicure here and both were fantastic. The spa area is so relaxing. Emily is a true artist with nails!}}', date: '{{REVIEW_3_DATE|Jan 2024}}' },
      { name: '{{REVIEW_4_NAME|Robert Garcia}}', rating: 4, text: '{{REVIEW_4_TEXT|Great service overall. Easy booking through the app, friendly staff, and quality work. My wife and I both come here regularly.}}', date: '{{REVIEW_4_DATE|Dec 2023}}' },
      { name: '{{REVIEW_5_NAME|Karen Smith}}', rating: 5, text: '{{REVIEW_5_TEXT|The deep tissue massage was exactly what I needed. Lisa was incredibly skilled and professional. Five stars all around!}}', date: '{{REVIEW_5_DATE|Dec 2023}}' }
    ],

    /* ---- Locations ---- */
    locations: [
      {
        id: 1,
        name: '{{LOC_1_NAME|Downtown Location}}',
        address: '{{LOC_1_ADDRESS|123 Main Street, Downtown, NY 10001}}',
        phone: '{{LOC_1_PHONE|+1 (555) 123-4567}}',
        hours: '{{LOC_1_HOURS|Mon-Fri: 9AM-6PM, Sat: 10AM-4PM}}',
        lat: '{{LOC_1_LAT|40.7128}}',
        lng: '{{LOC_1_LNG|-74.0060}}',
        directions: '{{LOC_1_DIRECTIONS|https://maps.google.com/?q=40.7128,-74.0060}}'
      },
      {
        id: 2,
        name: '{{LOC_2_NAME|Uptown Location}}',
        address: '{{LOC_2_ADDRESS|456 Park Ave, Uptown, NY 10022}}',
        phone: '{{LOC_2_PHONE|+1 (555) 987-6543}}',
        hours: '{{LOC_2_HOURS|Mon-Fri: 10AM-7PM, Sat: 9AM-5PM}}',
        lat: '{{LOC_2_LAT|40.7589}}',
        lng: '{{LOC_2_LNG|-73.9851}}',
        directions: '{{LOC_2_DIRECTIONS|https://maps.google.com/?q=40.7589,-73.9851}}'
      }
    ],

    /* ---- Social Links ---- */
    socialLinks: [
      {
        platform: 'Instagram',
        url: '{{INSTAGRAM_URL|https://instagram.com/glamoursalon}}',
        icon: '<path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z"/>'
      },
      {
        platform: 'Facebook',
        url: '{{FACEBOOK_URL|https://facebook.com/glamoursalon}}',
        icon: '<path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z"/>'
      },
      {
        platform: 'TikTok',
        url: '{{TIKTOK_URL|https://tiktok.com/@glamoursalon}}',
        icon: '<path d="M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z"/>'
      },
      {
        platform: 'YouTube',
        url: '{{YOUTUBE_URL|https://youtube.com/glamoursalon}}',
        icon: '<path d="M23.498 6.186a3.016 3.016 0 0 0-2.122-2.136C19.505 3.545 12 3.545 12 3.545s-7.505 0-9.377.505A3.017 3.017 0 0 0 .502 6.186C0 8.07 0 12 0 12s0 3.93.502 5.814a3.016 3.016 0 0 0 2.122 2.136c1.871.505 9.376.505 9.376.505s7.505 0 9.377-.505a3.015 3.015 0 0 0 2.122-2.136C24 15.93 24 12 24 12s0-3.93-.502-5.814zM9.545 15.568V8.432L15.818 12l-6.273 3.568z"/>'
      },
      {
        platform: 'Twitter',
        url: '{{TWITTER_URL|https://twitter.com/glamoursalon}}',
        icon: '<path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z"/>'
      }
    ],

    /* ---- Computed ---- */
    get filteredServices() {
      if (this.activeCategory === 'All') return this.services;
      return this.services.filter(s => s.category === this.activeCategory);
    },

    /* ---- Methods ---- */
    init() {
      // Scroll handler
      const onScroll = () => {
        this.scrolled = window.scrollY > 50;

        // Active section tracking
        const sections = ['hero', 'about', 'services', 'gallery', 'reviews', 'locations', 'contact'];
        for (const id of sections) {
          const el = document.getElementById(id);
          if (el) {
            const rect = el.getBoundingClientRect();
            if (rect.top <= 150 && rect.bottom >= 150) {
              this.activeSection = id;
              break;
            }
          }
        }
      };
      window.addEventListener('scroll', onScroll, { passive: true });
      onScroll();

      // Intersection Observer for scroll reveal
      this.$nextTick(() => {
        const observer = new IntersectionObserver((entries) => {
          entries.forEach(entry => {
            if (entry.isIntersecting) {
              entry.target.classList.add('revealed');
              observer.unobserve(entry.target);
            }
          });
        }, { threshold: 0.1, rootMargin: '0px 0px -50px 0px' });

        document.querySelectorAll('.scroll-reveal').forEach(el => observer.observe(el));
      });
    },

    openLightbox(idx) {
      this.lightboxIndex = idx;
      this.lightboxOpen = true;
    }
  }));

});
