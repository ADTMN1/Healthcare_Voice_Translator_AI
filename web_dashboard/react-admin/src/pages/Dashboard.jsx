import React, { useState, useEffect } from 'react';
import { 
  Users, 
  Languages, 
  Activity, 
  TrendingUp,
  Clock,
  CheckCircle,
  AlertCircle,
  BarChart3
} from 'lucide-react';
import { Line } from 'react-chartjs-2';
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  PointElement,
  LineElement,
  Title,
  Tooltip,
  Legend,
} from 'chart.js';

ChartJS.register(
  CategoryScale,
  LinearScale,
  PointElement,
  LineElement,
  Title,
  Tooltip,
  Legend
);

const Dashboard = () => {
  const [stats, setStats] = useState({
    totalUsers: 1247,
    totalTranslations: 8564,
    activeSessions: 23,
    successRate: 94.2
  });

  const statCards = [
    {
      title: 'Total Users',
      value: stats.totalUsers.toLocaleString(),
      change: '+12%',
      icon: Users,
      color: 'blue'
    },
    {
      title: 'Total Translations',
      value: stats.totalTranslations.toLocaleString(),
      change: '+8%',
      icon: Languages,
      color: 'green'
    },
    {
      title: 'Active Sessions',
      value: stats.activeSessions,
      change: 'Live',
      icon: Activity,
      color: 'purple'
    },
    {
      title: 'Success Rate',
      value: `${stats.successRate}%`,
      change: '+2%',
      icon: TrendingUp,
      color: 'yellow'
    }
  ];

  const chartData = {
    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    datasets: [
      {
        label: 'Translations',
        data: [120, 145, 130, 165, 142, 155, 170],
        borderColor: 'rgb(59, 130, 246)',
        backgroundColor: 'rgba(59, 130, 246, 0.1)',
        tension: 0.4,
      },
      {
        label: 'Active Users',
        data: [80, 95, 88, 110, 98, 105, 115],
        borderColor: 'rgb(16, 185, 129)',
        backgroundColor: 'rgba(16, 185, 129, 0.1)',
        tension: 0.4,
      }
    ]
  };

  const chartOptions = {
    responsive: true,
    maintainAspectRatio: false,
    plugins: {
      legend: {
        position: 'top',
      },
      title: {
        display: false
      }
    },
    scales: {
      y: {
        beginAtZero: true
      }
    }
  };

  const recentActivity = [
    {
      id: 1,
      user: 'Dr. Sarah Johnson',
      action: 'Completed Amharic to Somali translation',
      time: '2 minutes ago',
      status: 'success'
    },
    {
      id: 2,
      user: 'Nurse Michael Chen',
      action: 'Started new translation session',
      time: '5 minutes ago',
      status: 'info'
    },
    {
      id: 3,
      user: 'Dr. Ahmed Hassan',
      action: 'Translation failed - poor audio quality',
      time: '12 minutes ago',
      status: 'error'
    },
    {
      id: 4,
      user: 'Medical Staff',
      action: 'System health check',
      time: '15 minutes ago',
      status: 'info'
    }
  ];

  return (
    <div className="space-y-6">
      {/* Page Header */}
      <div>
        <h1 className="text-3xl font-bold text-gray-900 dark:text-slate-100">Dashboard</h1>
        <p className="text-gray-600 dark:text-slate-400 mt-2">Welcome to Healthcare AI Admin Dashboard</p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {statCards.map((card, index) => {
          const Icon = card.icon;
          return (
            <div key={index} className="bg-white dark:bg-slate-800 p-6 rounded-xl shadow-sm border border-gray-200 dark:border-slate-700 transition-colors duration-200">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-sm text-gray-600 dark:text-slate-400">{card.title}</p>
                  <p className="text-2xl font-bold text-gray-900 dark:text-slate-100">{card.value}</p>
                  <p className="text-sm text-green-600 dark:text-green-400 mt-1">{card.change} from last month</p>
                </div>
                <div className={`w-12 h-12 bg-${card.color}-100 dark:bg-${card.color}-900/30 rounded-lg flex items-center justify-center`}>
                  <Icon className={`w-6 h-6 text-${card.color}-600 dark:text-${card.color}-400`} />
                </div>
              </div>
            </div>
          );
        })}
      </div>

      {/* Charts and Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Chart */}
        <div className="lg:col-span-2 bg-white dark:bg-slate-800 p-6 rounded-xl shadow-sm border border-gray-200 dark:border-slate-700 transition-colors duration-200">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-semibold text-gray-900 dark:text-slate-100">Weekly Overview</h2>
            <BarChart3 className="w-5 h-5 text-gray-400 dark:text-slate-500" />
          </div>
          <div className="h-64">
            <Line data={chartData} options={chartOptions} />
          </div>
        </div>

        {/* Recent Activity */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-xl shadow-sm border border-gray-200 dark:border-slate-700 transition-colors duration-200">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-semibold text-gray-900 dark:text-slate-100">Recent Activity</h2>
            <Clock className="w-5 h-5 text-gray-400 dark:text-slate-500" />
          </div>
          <div className="space-y-4">
            {recentActivity.map((activity) => (
              <div key={activity.id} className="flex items-start space-x-3">
                <div className={`w-2 h-2 rounded-full mt-2 ${
                  activity.status === 'success' ? 'bg-green-500' :
                  activity.status === 'error' ? 'bg-red-500' : 'bg-blue-500'
                }`} />
                <div className="flex-1">
                  <p className="text-sm font-medium text-gray-900 dark:text-slate-100">{activity.user}</p>
                  <p className="text-sm text-gray-600 dark:text-slate-400">{activity.action}</p>
                  <p className="text-xs text-gray-500 dark:text-slate-400 mt-1">{activity.time}</p>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Quick Actions */}
      <div className="bg-white dark:bg-slate-800 p-6 rounded-xl shadow-sm border border-gray-200 dark:border-slate-700 transition-colors duration-200">
        <h2 className="text-xl font-semibold text-gray-900 dark:text-slate-100 mb-6">Quick Actions</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <button className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-3 rounded-lg font-medium transition-colors flex items-center justify-center space-x-2">
            <Languages className="w-4 h-4" />
            <span>Test Translation</span>
          </button>
          <button className="bg-gray-100 hover:bg-gray-200 dark:bg-slate-700 dark:hover:bg-slate-600 text-gray-700 dark:text-slate-300 px-4 py-3 rounded-lg font-medium transition-colors flex items-center justify-center space-x-2">
            <Users className="w-4 h-4" />
            <span>Manage Users</span>
          </button>
          <button className="bg-gray-100 hover:bg-gray-200 dark:bg-slate-700 dark:hover:bg-slate-600 text-gray-700 dark:text-slate-300 px-4 py-3 rounded-lg font-medium transition-colors flex items-center justify-center space-x-2">
            <Activity className="w-4 h-4" />
            <span>View System Logs</span>
          </button>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;
