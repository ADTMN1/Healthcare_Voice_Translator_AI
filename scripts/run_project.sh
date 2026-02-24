#!/bin/bash

# Healthcare Translator Project Runner
# This script starts the entire Healthcare Translator system

set -e  # Exit on any error

echo "🏥 Starting Healthcare Translator..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if virtual environment is activated
check_venv() {
    if [[ "$VIRTUAL_ENV" == "" ]]; then
        print_error "Virtual environment is not activated. Please run: source venv/bin/activate"
        exit 1
    fi
    print_success "Virtual environment is activated"
}

# Check if dependencies are installed
check_dependencies() {
    print_status "Checking dependencies..."
    
    python -c "
import sys
required_packages = ['flask', 'pandas', 'pyttsx3', 'speechrecognition', 'requests']
missing_packages = []

for package in required_packages:
    try:
        __import__(package)
    except ImportError:
        missing_packages.append(package)

if missing_packages:
    print(f'Missing packages: {missing_packages}')
    print('Installing missing packages...')
    import subprocess
    subprocess.check_call([sys.executable, '-m', 'pip', 'install'] + missing_packages)
    print('Dependencies installed successfully')
else:
    print('All dependencies are installed')
"
    
    print_success "Dependency check complete"
}

# Check if models are available
check_models() {
    print_status "Checking model availability..."
    
    if [ ! -d "models/translation_model" ]; then
        print_warning "Translation models not found. Downloading..."
        ./scripts/download_models.sh
    else
        print_success "Models are available"
    fi
}

# Create necessary directories
create_runtime_dirs() {
    print_status "Creating runtime directories..."
    mkdir -p temp/audio temp/uploads logs
    print_success "Runtime directories created"
}

# Start backend API server
start_backend() {
    print_status "Starting backend API server..."
    
    # Set environment variables
    export FLASK_APP=backend/app.py
    export FLASK_ENV=development
    export FLASK_DEBUG=1
    
    # Start Flask server in background
    python backend/app.py &
    BACKEND_PID=$!
    
    # Wait a moment for server to start
    sleep 3
    
    # Check if server is running
    if curl -s http://localhost:5000/api/health > /dev/null; then
        print_success "Backend server started successfully (PID: $BACKEND_PID)"
        echo $BACKEND_PID > .backend_pid
    else
        print_error "Backend server failed to start"
        exit 1
    fi
}

# Start web dashboard
start_web_dashboard() {
    print_status "Starting web dashboard..."
    
    # Check if port 8080 is available
    if lsof -Pi :8080 -sTCP:LISTEN -t >/dev/null ; then
        print_warning "Port 8080 is already in use"
    else
        # Start a simple HTTP server for the dashboard
        cd web_dashboard
        python -m http.server 8080 &
        DASHBOARD_PID=$!
        cd ..
        
        print_success "Web dashboard started on http://localhost:8080 (PID: $DASHBOARD_PID)"
        echo $DASHBOARD_PID > .dashboard_pid
    fi
}

# Start Flutter mobile app (if Flutter is available)
start_mobile_app() {
    print_status "Checking Flutter mobile app..."
    
    if command -v flutter &> /dev/null; then
        if [ -d "mobile_app/flutter_code" ]; then
            print_status "Flutter is available. You can start the mobile app with:"
            print_status "  cd mobile_app/flutter_code && flutter run"
        else
            print_warning "Flutter code directory not found"
        fi
    else
        print_warning "Flutter not installed. Mobile app cannot be started."
        print_status "To install Flutter, visit: https://flutter.dev/docs/get-started/install"
    fi
}

# Run tests
run_tests() {
    print_status "Running tests..."
    
    if [ "$1" = "--skip-tests" ]; then
        print_warning "Skipping tests as requested"
        return
    fi
    
    python -m pytest tests/ -v --tb=short || {
        print_warning "Some tests failed. Check the output above for details."
    }
}

# Show system status
show_status() {
    print_status "System Status:"
    echo "  Backend API: http://localhost:5000"
    echo "  Web Dashboard: http://localhost:8080"
    echo "  Health Check: http://localhost:5000/api/health"
    echo ""
    echo "Available endpoints:"
    echo "  POST /api/translate - Translate text"
    echo "  POST /api/speech-to-text - Convert speech to text"
    echo "  POST /api/text-to-speech - Convert text to speech"
    echo "  POST /api/conversation/start - Start conversation"
    echo "  GET /api/medical-glossary - Get medical glossary"
    echo ""
    echo "To stop the system, run: ./scripts/stop_project.sh"
}

# Setup signal handlers for cleanup
cleanup() {
    print_status "Shutting down..."
    
    # Stop backend server
    if [ -f ".backend_pid" ]; then
        BACKEND_PID=$(cat .backend_pid)
        kill $BACKEND_PID 2>/dev/null || true
        rm .backend_pid
        print_success "Backend server stopped"
    fi
    
    # Stop dashboard server
    if [ -f ".dashboard_pid" ]; then
        DASHBOARD_PID=$(cat .dashboard_pid)
        kill $DASHBOARD_PID 2>/dev/null || true
        rm .dashboard_pid
        print_success "Web dashboard stopped"
    fi
    
    print_success "Shutdown complete"
    exit 0
}

# Register cleanup function for SIGINT and SIGTERM
trap cleanup SIGINT SIGTERM

# Main function
main() {
    print_status "Starting Healthcare Translator system..."
    
    check_venv
    check_dependencies
    check_models
    create_runtime_dirs
    run_tests "$@"
    start_backend
    start_web_dashboard
    start_mobile_app
    show_status
    
    print_success "🎉 Healthcare Translator is running!"
    print_status "Press Ctrl+C to stop the system"
    
    # Keep script running
    while true; do
        sleep 1
    done
}

# Display help
show_help() {
    echo "Healthcare Translator Runner"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --skip-tests    Skip running tests"
    echo "  --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                # Start with tests"
    echo "  $0 --skip-tests  # Start without tests"
}

# Parse command line arguments
case "$1" in
    --help|-h)
        show_help
        exit 0
        ;;
    *)
        main "$@"
        ;;
esac
