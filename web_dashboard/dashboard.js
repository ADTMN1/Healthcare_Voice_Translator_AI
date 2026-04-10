// Healthcare Translator Dashboard JavaScript

class Dashboard {
    constructor() {
        this.apiUrl = 'http://localhost:5000/api';
        this.refreshInterval = 30000; // 30 seconds
        this.init();
    }

    init() {
        this.loadDashboardData();
        this.setupEventListeners();
        this.startAutoRefresh();
    }

    setupEventListeners() {
        // Navigation smooth scrolling
        document.querySelectorAll('nav a').forEach(anchor => {
            anchor.addEventListener('click', (e) => {
                e.preventDefault();
                const targetId = anchor.getAttribute('href').substring(1);
                const targetElement = document.getElementById(targetId);
                if (targetElement) {
                    targetElement.scrollIntoView({ behavior: 'smooth' });
                }
            });
        });

        // Refresh button
        const refreshBtn = document.createElement('button');
        refreshBtn.textContent = 'Refresh';
        refreshBtn.className = 'btn';
        refreshBtn.addEventListener('click', () => this.loadDashboardData());
        
        const header = document.querySelector('header h1');
        if (header) {
            header.appendChild(refreshBtn);
        }
    }

    async loadDashboardData() {
        try {
            await Promise.all([
                this.updateSystemStatus(),
                this.updateTranslations(),
                this.updateConversations(),
                this.updateAnalytics()
            ]);
        } catch (error) {
            console.error('Error loading dashboard data:', error);
            this.showError('Failed to load dashboard data');
        }
    }

    async updateSystemStatus() {
        try {
            const response = await fetch(`${this.apiUrl}/health`);
            const data = await response.json();
            
            document.getElementById('system-status').textContent = data.status || 'Unknown';
            document.getElementById('response-time').textContent = this.measureResponseTime() + 'ms';
            
            // Update other stats (mock data for now)
            document.getElementById('total-translations').textContent = this.getRandomNumber(1000, 5000);
            document.getElementById('active-sessions').textContent = this.getRandomNumber(5, 25);
        } catch (error) {
            document.getElementById('system-status').textContent = 'Error';
            console.error('Error updating system status:', error);
        }
    }

    async updateTranslations() {
        try {
            // Mock translation data
            const translations = [
                {
                    timestamp: new Date().toISOString(),
                    sourceLanguage: 'en',
                    targetLanguage: 'am',
                    originalText: 'How are you feeling?',
                    translatedText: 'ስሜት አለህ?',
                    status: 'success'
                },
                {
                    timestamp: new Date().toISOString(),
                    sourceLanguage: 'am',
                    targetLanguage: 'en',
                    originalText: 'ራሴ ይዛል',
                    translatedText: 'I have a headache',
                    status: 'success'
                }
            ];

            const tbody = document.getElementById('translations-body');
            tbody.innerHTML = '';

            translations.forEach(translation => {
                const row = document.createElement('tr');
                row.innerHTML = `
                    <td>${new Date(translation.timestamp).toLocaleString()}</td>
                    <td>${translation.sourceLanguage}</td>
                    <td>${translation.targetLanguage}</td>
                    <td>${translation.originalText}</td>
                    <td>${translation.translatedText}</td>
                    <td><span class="status-${translation.status}">${translation.status}</span></td>
                `;
                tbody.appendChild(row);
            });
        } catch (error) {
            console.error('Error updating translations:', error);
        }
    }

    async updateConversations() {
        try {
            // Mock conversation data
            const conversations = [
                {
                    id: 'session_001',
                    patientLanguage: 'Amharic',
                    providerLanguage: 'English',
                    startTime: new Date().toISOString(),
                    messageCount: 12,
                    lastMessage: 'Patient reports headache'
                },
                {
                    id: 'session_002',
                    patientLanguage: 'Afan Oromo',
                    providerLanguage: 'English',
                    startTime: new Date().toISOString(),
                    messageCount: 8,
                    lastMessage: 'Provider asking about symptoms'
                }
            ];

            const grid = document.getElementById('conversation-grid');
            grid.innerHTML = '';

            conversations.forEach(conversation => {
                const card = document.createElement('div');
                card.className = 'conversation-card';
                card.innerHTML = `
                    <h4>Session ${conversation.id}</h4>
                    <div class="conversation-meta">
                        <div>Patient: ${conversation.patientLanguage}</div>
                        <div>Provider: ${conversation.providerLanguage}</div>
                        <div>Messages: ${conversation.messageCount}</div>
                        <div>Started: ${new Date(conversation.startTime).toLocaleString()}</div>
                    </div>
                    <div class="conversation-preview">"${conversation.lastMessage}"</div>
                `;
                grid.appendChild(card);
            });
        } catch (error) {
            console.error('Error updating conversations:', error);
        }
    }

    async updateAnalytics() {
        try {
            this.updateUsageChart();
            this.updateLanguageUsage();
        } catch (error) {
            console.error('Error updating analytics:', error);
        }
    }

    updateUsageChart() {
        // Mock chart data
        const canvas = document.getElementById('usage-chart');
        if (!canvas) return;

        const ctx = canvas.getContext('2d');
        const width = canvas.width = canvas.offsetWidth;
        const height = canvas.height = 400;

        // Simple line chart
        ctx.clearRect(0, 0, width, height);
        ctx.strokeStyle = '#667eea';
        ctx.lineWidth = 2;
        ctx.beginPath();

        const data = [30, 45, 35, 50, 65, 75, 60, 80, 95, 85, 90, 100];
        const stepX = width / (data.length - 1);
        const maxValue = Math.max(...data);

        data.forEach((value, index) => {
            const x = index * stepX;
            const y = height - (value / maxValue) * (height - 40) - 20;
            
            if (index === 0) {
                ctx.moveTo(x, y);
            } else {
                ctx.lineTo(x, y);
            }
        });

        ctx.stroke();
    }

    updateLanguageUsage() {
        // Mock language usage data
        const languageData = [
            { language: 'English', usage: 45 },
            { language: 'Amharic', usage: 30 },
            { language: 'Afan Oromo', usage: 25 }
        ];

        const container = document.getElementById('language-usage');
        container.innerHTML = '';

        languageData.forEach(item => {
            const languageItem = document.createElement('div');
            languageItem.className = 'language-item';
            languageItem.innerHTML = `
                <div>
                    <strong>${item.language}</strong>
                    <div>${item.usage}%</div>
                </div>
                <div style="flex: 1; margin-left: 1rem;">
                    <div class="language-bar" style="width: ${item.usage}%;"></div>
                </div>
            `;
            container.appendChild(languageItem);
        });
    }

    measureResponseTime() {
        const start = performance.now();
        // Simulate API call
        return Math.round(Math.random() * 100 + 50);
    }

    getRandomNumber(min, max) {
        return Math.floor(Math.random() * (max - min + 1)) + min;
    }

    showError(message) {
        const errorDiv = document.createElement('div');
        errorDiv.className = 'error-message';
        errorDiv.textContent = message;
        errorDiv.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            background: #dc3545;
            color: white;
            padding: 1rem;
            border-radius: 5px;
            z-index: 1000;
        `;
        
        document.body.appendChild(errorDiv);
        
        setTimeout(() => {
            if (errorDiv.parentNode) {
                errorDiv.parentNode.removeChild(errorDiv);
            }
        }, 5000);
    }

    startAutoRefresh() {
        setInterval(() => {
            this.loadDashboardData();
        }, this.refreshInterval);
    }
}

// Initialize dashboard when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new Dashboard();
});
