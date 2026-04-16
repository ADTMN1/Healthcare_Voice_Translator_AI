import React from 'react';
import { useSidebar } from '../contexts/SidebarContext';
import Sidebar from './Sidebar';
import Header from './Header';

const AppLayout = ({ children }) => {
  const { isSidebarOpen, toggleSidebar } = useSidebar();

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-slate-950 flex transition-colors duration-200">
      {/* Sidebar - Fixed position on desktop, overlay on mobile */}
      <div className={`
        ${isSidebarOpen ? 'block' : 'hidden'} lg:block lg:static lg:w-64
        fixed inset-y-0 left-0 z-50 w-64 bg-white dark:bg-slate-900 shadow-lg
      `}>
        <Sidebar />
      </div>

      {/* Mobile overlay */}
      {isSidebarOpen && (
        <div 
          className="fixed inset-0 bg-black bg-opacity-50 z-40 lg:hidden"
          onClick={toggleSidebar}
        />
      )}

      {/* Main content area */}
      <div className="flex-1 flex flex-col min-w-0">
        <Header />
        <main className="flex-1 overflow-auto">
          <div className="p-4 lg:p-6 xl:p-8">
            {children}
          </div>
        </main>
      </div>
    </div>
  );
};

export default AppLayout;
