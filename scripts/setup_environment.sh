#!/bin/bash

# Healthcare Translator Environment Setup Script
# This script sets up the development environment

set -e  # Exit on any error

echo "🏥 Setting up Healthcare Translator Environment..."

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

# Check if Python is installed
check_python() {
    print_status "Checking Python installation..."
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
        print_success "Python $PYTHON_VERSION found"
    else
        print_error "Python 3 is not installed. Please install Python 3.8 or higher."
        exit 1
    fi
}

# Check if pip is installed
check_pip() {
    print_status "Checking pip installation..."
    if command -v pip3 &> /dev/null; then
        print_success "pip3 found"
    else
        print_error "pip3 is not installed. Please install pip3."
        exit 1
    fi
}

# Create virtual environment
create_venv() {
    print_status "Creating virtual environment..."
    if [ ! -d "venv" ]; then
        python3 -m venv venv
        print_success "Virtual environment created"
    else
        print_warning "Virtual environment already exists"
    fi
}

# Activate virtual environment
activate_venv() {
    print_status "Activating virtual environment..."
    source venv/bin/activate
    print_success "Virtual environment activated"
}

# Upgrade pip
upgrade_pip() {
    print_status "Upgrading pip..."
    pip install --upgrade pip
    print_success "pip upgraded"
}

# Install Python dependencies
install_dependencies() {
    print_status "Installing Python dependencies..."
    if [ -f "requirements.txt" ]; then
        pip install -r requirements.txt
        print_success "Dependencies installed"
    else
        print_warning "requirements.txt not found, installing basic dependencies..."
        pip install flask pandas pyttsx3 speechrecognition requests
    fi
}

# Create necessary directories
create_directories() {
    print_status "Creating necessary directories..."
    mkdir -p data/raw data/processed models/translation_model models/speech_to_text_model models/text_to_speech_model
    mkdir -p temp/audio temp/uploads logs
    print_success "Directories created"
}

# Set up environment variables
setup_environment() {
    print_status "Setting up environment variables..."
    if [ ! -f ".env" ]; then
        cp configs/environment.env .env
        print_success "Environment file created"
    else
        print_warning ".env file already exists"
    fi
}

# Install Flutter (for mobile app)
install_flutter() {
    print_status "Checking Flutter installation..."
    if command -v flutter &> /dev/null; then
        FLUTTER_VERSION=$(flutter --version | head -n1)
        print_success "Flutter found: $FLUTTER_VERSION"
    else
        print_warning "Flutter not found. Mobile app development requires Flutter."
        print_status "To install Flutter, visit: https://flutter.dev/docs/get-started/install"
    fi
}

# Download language models (placeholder)
download_models() {
    print_status "Language models will be downloaded when needed..."
    print_status "Run ./scripts/download_models.sh to download models"
}

# Set up git repository
setup_git() {
    print_status "Setting up git repository..."
    if [ ! -d ".git" ]; then
        git init
        print_success "Git repository initialized"
        
        # Create .gitignore
        cat > .gitignore << EOF
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Virtual Environment
venv/
env/
ENV/

# Environment Variables
.env
.env.local
.env.production

# Logs
logs/
*.log

# Temporary files
temp/
tmp/
*.tmp

# Models (too large for git)
models/*.bin
models/*.pkl
models/*.h5

# OS
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
*.swp
*.swo

# Flutter
mobile_app/flutter_code/build/
mobile_app/flutter_code/.dart_tool/
mobile_app/flutter_code/.packages
mobile_app/flutter_code/pubspec.lock
EOF
        
        print_success ".gitignore created"
    else
        print_warning "Git repository already exists"
    fi
}

# Run tests
run_tests() {
    print_status "Running tests..."
    python -m pytest tests/ -v || {
        print_warning "Some tests failed. This is normal during initial setup."
    }
}

# Main setup function
main() {
    print_status "Starting environment setup..."
    
    check_python
    check_pip
    create_venv
    activate_venv
    upgrade_pip
    install_dependencies
    create_directories
    setup_environment
    install_flutter
    download_models
    setup_git
    run_tests
    
    print_success "🎉 Environment setup complete!"
    print_status "To activate the virtual environment, run: source venv/bin/activate"
    print_status "To start the application, run: python backend/app.py"
    print_status "To run tests, run: python -m pytest tests/"
}

# Run main function
main "$@"
