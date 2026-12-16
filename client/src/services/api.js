const API_BASE = import.meta.env.VITE_API_BASE_URL || (import.meta.env.PROD ? '/api' : 'http://localhost:5000/api');

// Helper to get stored auth token
const getAuthHeaders = () => {
  const token = localStorage.getItem('rakshika_token');
  return {
    'Content-Type': 'application/json',
    ...(token && { Authorization: `Bearer ${token}` })
  };
};

// Storage keys
const STORAGE_KEYS = {
  REPORTS: 'rakshika_local_reports',
  CONTACTS: 'rakshika_local_contacts',
  NOTIFICATIONS: 'rakshika_local_notifications',
  USER: 'rakshika_user',
  TOKEN: 'rakshika_token',
  GUEST: 'rakshika_guest'
};

export const apiService = {
  // --- AUTH ---
  async login(email, password) {
    const res = await fetch(`${API_BASE}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify({ email, password })
    });

    const data = await res.json();
    if (!res.ok || !data.success) {
      throw new Error(data.message || 'Login failed. Please verify your credentials.');
    }

    if (data.token) {
      localStorage.setItem(STORAGE_KEYS.TOKEN, data.token);
    }
    if (data.user) {
      localStorage.setItem(STORAGE_KEYS.USER, JSON.stringify(data.user));
    }
    localStorage.removeItem(STORAGE_KEYS.GUEST);
    return data;
  },

  async register(name, email, phone, password) {
    const res = await fetch(`${API_BASE}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify({ name, email, phone, password })
    });

    const data = await res.json();
    if (!res.ok || !data.success) {
      throw new Error(data.message || 'Registration failed. Please try again.');
    }

    if (data.token) {
      localStorage.setItem(STORAGE_KEYS.TOKEN, data.token);
    }
    if (data.user) {
      localStorage.setItem(STORAGE_KEYS.USER, JSON.stringify(data.user));
    }
    localStorage.removeItem(STORAGE_KEYS.GUEST);
    return data;
  },

  async getMe() {
    try {
      const res = await fetch(`${API_BASE}/auth/me`, {
        headers: getAuthHeaders(),
        credentials: 'include'
      });
      if (res.ok) {
        const data = await res.json();
        if (data.success && data.user) {
          localStorage.setItem(STORAGE_KEYS.USER, JSON.stringify(data.user));
          return data.user;
        }
      }
    } catch (err) {
      console.warn('Could not fetch current session user:', err.message);
    }
    return null;
  },

  getCurrentUser() {
    try {
      const raw = localStorage.getItem(STORAGE_KEYS.USER);
      return raw ? JSON.parse(raw) : null;
    } catch {
      return null;
    }
  },

  async logout() {
    try {
      await fetch(`${API_BASE}/auth/logout`, {
        method: 'POST',
        headers: getAuthHeaders(),
        credentials: 'include'
      });
    } catch (e) {
      console.warn('Logout request note:', e.message);
    }
    localStorage.removeItem(STORAGE_KEYS.TOKEN);
    localStorage.removeItem(STORAGE_KEYS.USER);
    localStorage.removeItem(STORAGE_KEYS.GUEST);
  },

  async updateProfile(profileData) {
    const res = await fetch(`${API_BASE}/auth/profile`, {
      method: 'PUT',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify(profileData)
    });
    const data = await res.json();
    if (!res.ok || !data.success) {
      throw new Error(data.message || 'Failed to update profile.');
    }
    if (data.user) {
      localStorage.setItem(STORAGE_KEYS.USER, JSON.stringify(data.user));
    }
    return data.user;
  },

  // --- REPORTS / INCIDENTS ---
  async getReports(filters = {}) {
    const params = new URLSearchParams(filters).toString();
    const res = await fetch(`${API_BASE}/reports${params ? `?${params}` : ''}`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const json = await res.json();
    if (res.ok && json.success) {
      return json.data || [];
    }
    throw new Error(json.message || 'Failed to fetch community reports from backend server.');
  },

  async getIncidents(filters = {}) {
    const params = new URLSearchParams(filters).toString();
    const res = await fetch(`${API_BASE}/incidents${params ? `?${params}` : ''}`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const json = await res.json();
    if (res.ok && json.success) {
      return json.data || [];
    }
    throw new Error(json.message || 'Failed to fetch community incidents from backend server.');
  },

  async createReport(reportData) {
    const res = await fetch(`${API_BASE}/reports`, {
      method: 'POST',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify(reportData)
    });
    const data = await res.json();
    if (res.ok && data.success) {
      return data.data;
    }
    throw new Error(data.message || 'Failed to submit report to backend database.');
  },

  async createIncident(incidentData) {
    return this.createReport(incidentData);
  },

  async updateReportStatus(reportId, status, verification_status, notes = '') {
    const res = await fetch(`${API_BASE}/admin/reports/${reportId}/status`, {
      method: 'PUT',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify({ status, verification_status, notes })
    });
    const data = await res.json();
    if (!res.ok || !data.success) {
      throw new Error(data.message || 'Failed to update report status.');
    }
    return data;
  },

  // --- EMERGENCY CONTACTS ---
  async getContacts() {
    try {
      const res = await fetch(`${API_BASE}/emergency-contacts`, {
        headers: getAuthHeaders(),
        credentials: 'include'
      });
      if (res.ok) {
        const data = await res.json();
        return data.data || [];
      }
    } catch (e) {
      console.warn('Contacts API unavailable:', e.message);
    }
    return [];
  },

  async addContact(contact) {
    const res = await fetch(`${API_BASE}/emergency-contacts`, {
      method: 'POST',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify(contact)
    });
    const data = await res.json();
    if (!res.ok || !data.success) {
      throw new Error(data.message || 'Failed to add emergency contact.');
    }
    return data.data;
  },

  async deleteContact(id) {
    const res = await fetch(`${API_BASE}/emergency-contacts/${id}`, {
      method: 'DELETE',
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const data = await res.json();
    if (!res.ok || !data.success) {
      throw new Error(data.message || 'Failed to delete contact.');
    }
    return true;
  },

  // --- AI ASSISTANT ---
  async askAI(message, history = []) {
    try {
      const res = await fetch(`${API_BASE}/ai/chat`, {
        method: 'POST',
        headers: getAuthHeaders(),
        credentials: 'include',
        body: JSON.stringify({ message, conversationHistory: history })
      });
      if (res.ok) {
        const data = await res.json();
        return data.reply;
      }
    } catch (e) {
      console.warn('AI API note:', e.message);
    }

    const lower = message.toLowerCase();
    if (lower.includes('followed') || lower.includes('following') || lower.includes('behind')) {
      return `### Steps If You Feel Followed:
1. **Move toward lights and active stores:** Enter an open supermarket, cafe, or metro station immediately.
2. **Change direction / Cross street:** Check if they mirror your movement without looking back in panic.
3. **Trigger SOS Panic Preview:** Keep WeSafe open in your hand ready to trigger 3s hold.
4. **Dial 112 / 1091:** For immediate danger, alert the emergency police helpline immediately.`;
    }
    return `I'm **WeSafe AI**, your 24/7 safety assistant. I can help assess neighborhood reports, prepare late-night trip safety checklists, and give actionable guidance if you feel unsafe.

*(Note: For immediate physical threats, please trigger SOS Panic or dial 112 directly.)*`;
  },

  async classifyIncident(text, category) {
    try {
      const res = await fetch(`${API_BASE}/ai/classify`, {
        method: 'POST',
        headers: getAuthHeaders(),
        credentials: 'include',
        body: JSON.stringify({ text, category })
      });
      if (res.ok) {
        const data = await res.json();
        return data.data;
      }
    } catch (e) {
      console.warn('AI Classify API note:', e.message);
    }

    return {
      category: category || 'Unsafe Area',
      severity: 'Medium',
      summary: 'Reported community safety concern requiring awareness.',
      confidence: 0.91
    };
  },

  // --- NOTIFICATIONS (MySQL) ---
  async getNotifications() {
    try {
      const res = await fetch(`${API_BASE}/notifications`, {
        headers: getAuthHeaders(),
        credentials: 'include'
      });
      if (res.ok) {
        const data = await res.json();
        return data.data || [];
      }
    } catch (e) {
      console.warn('Notifications API unavailable:', e.message);
    }
    return [];
  },

  async markNotificationRead(id) {
    try {
      await fetch(`${API_BASE}/notifications/${id}/read`, {
        method: 'PUT',
        headers: getAuthHeaders(),
        credentials: 'include'
      });
    } catch (e) {
      console.warn('Mark notification read note:', e.message);
    }
    return this.getNotifications();
  },

  // --- SOS ALERTS (MySQL Transactional) ---
  async triggerSOS(payload) {
    const res = await fetch(`${API_BASE}/sos`, {
      method: 'POST',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify(payload)
    });
    const data = await res.json();
    if (!res.ok || !data.success) {
      throw new Error(data.message || 'Failed to record SOS alert.');
    }
    return data.data;
  },

  async getMySosAlerts() {
    const res = await fetch(`${API_BASE}/sos`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const data = await res.json();
    return res.ok && data.success ? data.data || [] : [];
  },

  async updateSosStatus(alertId, alert_status) {
    const res = await fetch(`${API_BASE}/sos/${alertId}/status`, {
      method: 'PUT',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify({ alert_status })
    });
    return res.json();
  },

  // --- SAFETY LOCATIONS, ROUTES, TIPS & RATINGS (MySQL) ---
  async getSafetyLocations(filters = {}) {
    const params = new URLSearchParams(filters).toString();
    const res = await fetch(`${API_BASE}/safety/locations${params ? `?${params}` : ''}`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const data = await res.json();
    return res.ok && data.success ? data.data || [] : [];
  },

  async submitSafetyRating(ratingPayload) {
    const res = await fetch(`${API_BASE}/safety/ratings`, {
      method: 'POST',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify(ratingPayload)
    });
    const data = await res.json();
    if (!res.ok || !data.success) throw new Error(data.message || 'Failed to submit rating.');
    return data;
  },

  async getSafetyRoutes(city) {
    const params = city ? `?city=${encodeURIComponent(city)}` : '';
    const res = await fetch(`${API_BASE}/safety/routes${params}`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const data = await res.json();
    return res.ok && data.success ? data.data || [] : [];
  },

  async getSafetyTips() {
    const res = await fetch(`${API_BASE}/safety/tips`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const data = await res.json();
    return res.ok && data.success ? data.data || [] : [];
  },

  // --- COMMUNITY POSTS & COMMENTS (MySQL) ---
  async getCommunityPosts(city) {
    const params = city ? `?city=${encodeURIComponent(city)}` : '';
    const res = await fetch(`${API_BASE}/community/posts${params}`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const data = await res.json();
    return res.ok && data.success ? data.data || [] : [];
  },

  async createCommunityPost(postData) {
    const res = await fetch(`${API_BASE}/community/posts`, {
      method: 'POST',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify(postData)
    });
    const data = await res.json();
    if (!res.ok || !data.success) throw new Error(data.message || 'Failed to publish post.');
    return data.data;
  },

  async addPostComment(postId, comment_text) {
    const res = await fetch(`${API_BASE}/community/posts/${postId}/comments`, {
      method: 'POST',
      headers: getAuthHeaders(),
      credentials: 'include',
      body: JSON.stringify({ comment_text })
    });
    const data = await res.json();
    if (!res.ok || !data.success) throw new Error(data.message || 'Failed to add comment.');
    return data.data;
  },

  // --- ADMIN ANALYTICS (MySQL) ---
  async getAdminStats() {
    const res = await fetch(`${API_BASE}/admin/stats`, {
      headers: getAuthHeaders(),
      credentials: 'include'
    });
    const data = await res.json();
    if (!res.ok || !data.success) throw new Error(data.message || 'Failed to fetch admin stats.');
    return data;
  }
};

