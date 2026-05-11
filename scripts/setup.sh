#!/usr/bin/env bash
# =============================================================================
# Randev Smart Booking Platform - Setup Script (macOS/Linux/WSL)
# =============================================================================
# Usage:
#   ./scripts/setup.sh [command]
#
# Commands:
#   all       Run full setup (default)
#   deps      Check dependencies only
#   infra     Start local infrastructure (docker-compose)
#   build     Build all services
#   test      Run all tests
#   seed      Seed initial data
#   clean     Clean up containers and volumes
#
# Examples:
#   ./scripts/setup.sh
#   ./scripts/setup.sh deps
#   ./scripts/setup.sh infra
#   ./scripts/setup.sh clean
# =============================================================================

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MIN_JAVA_VERSION=21
MIN_NODE_VERSION=20
REQUIRED_COMMANDS=("docker" "docker-compose" "kubectl" "java" "curl")

# =============================================================================
# Utility Functions
# =============================================================================

print_header() {
    echo ""
    echo -e "${CYAN}${BOLD}============================================${NC}"
    echo -e "${CYAN}${BOLD}$1${NC}"
    echo -e "${CYAN}${BOLD}============================================${NC}"
    echo ""
}

print_step() {
    echo -e "${BLUE}==>${NC} ${BOLD}$1${NC}"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${CYAN}ℹ${NC} $1"
}

# =============================================================================
# Check Prerequisites
# =============================================================================

check_command() {
    if command -v "$1" &>/dev/null; then
        print_success "$1 is installed"
        return 0
    else
        print_error "$1 is NOT installed"
        return 1
    fi
}

check_docker() {
    print_step "Checking Docker..."
    if check_command "docker"; then
        local version
        version=$(docker --version | awk '{print $3}' | tr -d ',')
        print_info "Docker version: $version"

        if ! docker info &>/dev/null; then
            print_error "Docker daemon is not running"
            print_info "Start Docker: sudo systemctl start docker (Linux) or open Docker Desktop (macOS)"
            return 1
        fi
        print_success "Docker daemon is running"

        if check_command "docker-compose"; then
            local compose_version
            compose_version=$(docker-compose --version | awk '{print $3}' | tr -d ',')
            print_info "docker-compose version: $compose_version"
        else
            print_warning "docker-compose not found as standalone, checking plugin..."
            if docker compose version &>/dev/null; then
                print_success "Docker Compose plugin is available"
            else
                print_error "Docker Compose is not installed"
                return 1
            fi
        fi
    else
        return 1
    fi
}

check_kubectl() {
    print_step "Checking kubectl..."
    if check_command "kubectl"; then
        local version
        version=$(kubectl version --client --output=json 2>/dev/null | grep -o '"gitVersion": "[^"]*"' | head -1 | cut -d'"' -f4)
        print_info "kubectl version: $version"
    fi
}

check_java() {
    print_step "Checking Java..."
    if check_command "java"; then
        local version
        version=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}')
        print_info "Java version: $version"

        local major_version
        major_version=$(echo "$version" | sed -E 's/^1\.([0-9]+).*/\1/; s/^([0-9]+).*/\1/')
        if [ "$major_version" -lt "$MIN_JAVA_VERSION" ]; then
            print_error "Java $MIN_JAVA_VERSION+ required, found Java $major_version"
            print_info "Install via: sdk install java ${MIN_JAVA_VERSION}-tem (macOS/Linux)"
            return 1
        fi
        print_success "Java $major_version >= $MIN_JAVA_VERSION ✓"
    else
        return 1
    fi
}

check_flutter() {
    print_step "Checking Flutter..."
    if check_command "flutter"; then
        local version
        version=$(flutter --version | head -1)
        print_info "$version"
    else
        print_warning "Flutter not installed (optional for backend-only development)"
        print_info "Install via: https://docs.flutter.dev/get-started/install"
    fi
}

check_node() {
    print_step "Checking Node.js..."
    if check_command "node"; then
        local version
        version=$(node --version | tr -d 'v')
        print_info "Node.js version: $version"
    else
        print_warning "Node.js not installed (optional)"
    fi
}

check_kustomize() {
    print_step "Checking Kustomize..."
    if check_command "kustomize"; then
        local version
        version=$(kustomize version --short 2>/dev/null || kustomize version | head -1)
        print_info "Kustomize version: $version"
    else
        print_warning "Kustomize not installed. Install via:"
        print_info "  curl -s 'https://raw.githubusercontent.com/kubernetes-sigs/kustomize/master/hack/install_kustomize.sh' | bash"
    fi
}

check_all_deps() {
    print_header "Checking Prerequisites"
    local has_errors=0

    check_docker || has_errors=1
    check_kubectl || true
    check_java || has_errors=1
    check_flutter || true
    check_node || true
    check_kustomize || true

    if [ $has_errors -ne 0 ]; then
        print_error "Some required prerequisites are missing!"
        print_info "Install instructions: https://github.com/randev/randev-monorepo/blob/main/CONTRIBUTING.md"
        exit 1
    fi

    print_success "All critical prerequisites are satisfied!"
}

# =============================================================================
# Infrastructure
# =============================================================================

start_infrastructure() {
    print_header "Starting Local Infrastructure"
    cd "$PROJECT_ROOT"

    if [ -f ".env" ]; then
        print_info "Loading environment from .env file"
        export $(grep -v '^#' .env | xargs) 2>/dev/null || true
    fi

    print_step "Starting services with docker-compose..."
    if command -v docker-compose &>/dev/null; then
        docker-compose -f docker-compose.yml up -d postgres-gateway postgres-booking postgres-business \
            postgres-user postgres-notification postgres-ai-bot postgres-chat-connector \
            postgres-analytics redis zookeeper kafka keycloak
    else
        docker compose -f docker-compose.yml up -d postgres-gateway postgres-booking postgres-business \
            postgres-user postgres-notification postgres-ai-bot postgres-chat-connector \
            postgres-analytics redis zookeeper kafka keycloak
    fi

    print_step "Waiting for infrastructure to be healthy..."
    sleep 10

    print_step "Checking service health..."
    local services=("redis" "zookeeper" "kafka")
    for svc in "${services[@]}"; do
        if docker ps --format '{{.Names}}' | grep -q "randev-$svc"; then
            print_success "$svc is running"
        else
            print_warning "$svc may not be running yet"
        fi
    done

    print_success "Infrastructure is starting up!"
    print_info "PostgreSQL instances on ports 5432-5439"
    print_info "Redis on port 6379"
    print_info "Kafka on port 9092"
    print_info "Keycloak on port 8089"
    print_info "Zookeeper on port 2181"
}

stop_infrastructure() {
    print_header "Stopping Local Infrastructure"
    cd "$PROJECT_ROOT"
    print_step "Stopping all containers..."
    if command -v docker-compose &>/dev/null; then
        docker-compose down
    else
        docker compose down
    fi
    print_success "Infrastructure stopped"
}

clean_infrastructure() {
    print_header "Cleaning Up Infrastructure"
    cd "$PROJECT_ROOT"
    print_warning "This will remove all containers, volumes, and data!"
    read -p "Are you sure? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_step "Removing containers and volumes..."
        if command -v docker-compose &>/dev/null; then
            docker-compose down -v --remove-orphans
        else
            docker compose down -v --remove-orphans
        fi
        print_success "All containers and volumes removed"
    else
        print_info "Cleanup cancelled"
    fi
}

# =============================================================================
# Build Services
# =============================================================================

build_java_services() {
    print_header "Building Java Services"
    cd "$PROJECT_ROOT"

    print_step "Running Gradle build..."
    if [ -f "./gradlew" ]; then
        ./gradlew build -x test -x integrationTest --no-daemon
    else
        print_error "Gradle wrapper not found. Make sure you're in the project root."
        exit 1
    fi

    print_success "All Java services built successfully!"
}

build_flutter_apps() {
    print_header "Building Flutter Applications"
    cd "$PROJECT_ROOT"

    local apps=("store_app" "marketplace_app" "admin_app")
    for app in "${apps[@]}"; do
        if [ -d "$app" ]; then
            print_step "Getting dependencies for $app..."
            (cd "$app" && flutter pub get)
        else
            print_warning "Directory $app not found, skipping"
        fi
    done

    print_success "Flutter apps dependencies resolved!"
}

# =============================================================================
# Testing
# =============================================================================

run_tests() {
    print_header "Running Tests"
    cd "$PROJECT_ROOT"

    print_step "Running Java unit tests..."
    ./gradlew test --no-daemon || print_warning "Some tests failed"

    print_step "Running Java integration tests..."
    ./gradlew integrationTest --no-daemon || print_warning "Some integration tests failed"

    print_success "Test run completed!"
}

# =============================================================================
# Seed Data
# =============================================================================

seed_data() {
    print_header "Seeding Initial Data"
    cd "$PROJECT_ROOT"

    print_step "Running seed script..."
    bash "${SCRIPT_DIR}/seed-data.sh"

    print_success "Data seeding completed!"
}

# =============================================================================
# Print Helpful Info
# =============================================================================

print_info_banner() {
    print_header "Randev Platform - Local Development"
    echo ""
    echo -e "${BOLD}Services:${NC}"
    echo -e "  ${CYAN}API Gateway${NC}        http://localhost:8080"
    echo -e "  ${CYAN}Booking Service${NC}    http://localhost:8081"
    echo -e "  ${CYAN}Business Service${NC}   http://localhost:8082"
    echo -e "  ${CYAN}User Service${NC}       http://localhost:8083"
    echo -e "  ${CYAN}Notification${NC}       http://localhost:8084"
    echo -e "  ${CYAN}AI Bot Service${NC}     http://localhost:8085"
    echo -e "  ${CYAN}Chat Connector${NC}     http://localhost:8086"
    echo -e "  ${CYAN}Analytics Service${NC}  http://localhost:8087"
    echo ""
    echo -e "${BOLD}Infrastructure:${NC}"
    echo -e "  ${CYAN}Keycloak${NC}           http://localhost:8089"
    echo -e "  ${CYAN}Prometheus${NC}         http://localhost:9090"
    echo -e "  ${CYAN}Grafana${NC}            http://localhost:3000"
    echo -e "  ${CYAN}Redis${NC}              redis://localhost:6379"
    echo -e "  ${CYAN}PostgreSQL${NC}         localhost:5432-5439"
    echo -e "  ${CYAN}Kafka${NC}              localhost:9092"
    echo ""
    echo -e "${BOLD}Useful Commands:${NC}"
    echo -e "  ${GREEN}./scripts/setup.sh infra${NC}     Start infrastructure"
    echo -e "  ${GREEN}./scripts/setup.sh clean${NC}     Clean up everything"
    echo -e "  ${GREEN}./scripts/deploy.sh local${NC}    Deploy to local K8s"
    echo -e "  ${GREEN}./scripts/seed-data.sh${NC}       Seed sample data"
    echo ""
    echo -e "${BOLD}Logs:${NC}"
    echo -e "  ${GREEN}docker logs -f randev-gateway${NC}        Follow gateway logs"
    echo -e "  ${GREEN}docker logs -f randev-booking${NC}        Follow booking logs"
    echo -e "  ${GREEN}docker compose logs -f <service>${NC}   Follow any service"
    echo ""
    echo -e "${CYAN}Happy coding! 🚀${NC}"
    echo ""
}

# =============================================================================
# Main
# =============================================================================

main() {
    local command="${1:-all}"

    case "$command" in
        all)
            check_all_deps
            start_infrastructure
            build_java_services
            build_flutter_apps
            print_info_banner
            ;;
        deps|dependencies)
            check_all_deps
            ;;
        infra|infrastructure)
            check_all_deps
            start_infrastructure
            ;;
        build)
            build_java_services
            build_flutter_apps
            ;;
        test)
            run_tests
            ;;
        seed)
            seed_data
            ;;
        stop)
            stop_infrastructure
            ;;
        clean)
            clean_infrastructure
            ;;
        info)
            print_info_banner
            ;;
        help|--help|-h)
            echo "Usage: $0 [command]"
            echo ""
            echo "Commands:"
            echo "  all           Run full setup (default)"
            echo "  deps          Check dependencies only"
            echo "  infra         Start local infrastructure"
            echo "  build         Build all services"
            echo "  test          Run all tests"
            echo "  seed          Seed initial data"
            echo "  stop          Stop infrastructure"
            echo "  clean         Clean up containers and volumes"
            echo "  info          Show helpful information"
            echo "  help          Show this help message"
            ;;
        *)
            print_error "Unknown command: $command"
            echo "Run '$0 help' for usage information"
            exit 1
            ;;
    esac
}

main "$@"
