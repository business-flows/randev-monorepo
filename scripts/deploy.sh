#!/usr/bin/env bash
# =============================================================================
# Randev Smart Booking Platform - Deployment Script
# =============================================================================
# Usage:
#   ./scripts/deploy.sh <environment> [options]
#
# Environments:
#   local       Deploy to local Kubernetes (kind/minikube/k3d)
#   staging     Deploy to staging environment
#   production  Deploy to production environment (manual approval)
#
# Options:
#   -t, --tag TAG         Docker image tag (default: latest)
#   -s, --services LIST   Comma-separated service list (default: all)
#   -w, --wait SECONDS    Rollout timeout in seconds (default: 300)
#   -n, --dry-run         Show what would be applied without applying
#   --no-health-check     Skip health check after deployment
#   --no-rollback         Disable automatic rollback on failure
#   -h, --help            Show help
#
# Examples:
#   ./scripts/deploy.sh local
#   ./scripts/deploy.sh local --tag v1.2.3
#   ./scripts/deploy.sh staging --services gateway-service,booking-service
#   ./scripts/deploy.sh staging --dry-run
#   ./scripts/deploy.sh production --tag v1.0.0
# =============================================================================

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INFRA_DIR="${PROJECT_ROOT}/.infrastructure"
ALL_SERVICES=("gateway-service" "booking-service" "business-service" "user-service" \
              "notification-service" "ai-bot-service" "chat-connector-service" "analytics-service")

# Default values
ENVIRONMENT=""
IMAGE_TAG="latest"
SERVICES=""
WAIT_TIMEOUT=300
DRY_RUN=false
HEALTH_CHECK=true
ROLLBACK=true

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
# Argument Parsing
# =============================================================================

parse_args() {
    if [ $# -eq 0 ]; then
        show_help
        exit 1
    fi

    ENVIRONMENT="$1"
    shift

    while [ $# -gt 0 ]; do
        case "$1" in
            -t|--tag)
                IMAGE_TAG="$2"
                shift 2
                ;;
            -s|--services)
                SERVICES="$2"
                shift 2
                ;;
            -w|--wait)
                WAIT_TIMEOUT="$2"
                shift 2
                ;;
            -n|--dry-run)
                DRY_RUN=true
                shift
                ;;
            --no-health-check)
                HEALTH_CHECK=false
                shift
                ;;
            --no-rollback)
                ROLLBACK=false
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done

    # Parse services
    if [ -n "$SERVICES" ]; then
        IFS=',' read -ra DEPLOY_SERVICES <<< "$SERVICES"
    else
        DEPLOY_SERVICES=("${ALL_SERVICES[@]}")
    fi
}

show_help() {
    cat << 'EOF'
Usage: ./scripts/deploy.sh <environment> [options]

Environments:
  local       Deploy to local Kubernetes (kind/minikube/k3d)
  staging     Deploy to staging environment
  production  Deploy to production environment

Options:
  -t, --tag TAG         Docker image tag (default: latest)
  -s, --services LIST   Comma-separated service list (default: all)
  -w, --wait SECONDS    Rollout timeout in seconds (default: 300)
  -n, --dry-run         Show what would be applied without applying
  --no-health-check     Skip health check after deployment
  --no-rollback         Disable automatic rollback on failure
  -h, --help            Show help

Examples:
  ./scripts/deploy.sh local
  ./scripts/deploy.sh local --tag v1.2.3
  ./scripts/deploy.sh staging --services gateway-service,booking-service
  ./scripts/deploy.sh staging --dry-run
  ./scripts/deploy.sh production --tag v1.0.0
EOF
}

# =============================================================================
# Validation
# =============================================================================

validate_environment() {
    case "$ENVIRONMENT" in
        local|staging|production)
            print_success "Environment: $ENVIRONMENT"
            ;;
        *)
            print_error "Invalid environment: $ENVIRONMENT"
            print_info "Valid environments: local, staging, production"
            exit 1
            ;;
    esac
}

check_prerequisites() {
    print_step "Checking prerequisites..."

    if ! command -v kubectl &>/dev/null; then
        print_error "kubectl is required"
        exit 1
    fi

    if ! command -v kustomize &>/dev/null; then
        print_error "kustomize is required"
        print_info "Install: curl -s 'https://raw.githubusercontent.com/kubernetes-sigs/kustomize/master/hack/install_kustomize.sh' | bash"
        exit 1
    fi

    if [ "$ENVIRONMENT" = "local" ]; then
        # Check if we have a local cluster
        if ! kubectl cluster-info &>/dev/null; then
            print_error "No Kubernetes cluster found"
            print_info "Start a local cluster:"
            print_info "  kind create cluster --name randev"
            print_info "  minikube start"
            print_info "  k3d cluster create randev"
            exit 1
        fi
        print_success "Local Kubernetes cluster is accessible"
    else
        # Check if we have the right context
        local current_context
        current_context=$(kubectl config current-context)
        print_info "Current context: $current_context"
        print_info "Ensure you're using the correct context for $ENVIRONMENT"
    fi

    # Validate kustomization builds
    print_step "Validating Kustomize configuration..."
    if ! kustomize build "${INFRA_DIR}/overlays/${ENVIRONMENT}" &>/dev/null; then
        print_error "Kustomize build failed for $ENVIRONMENT overlay"
        print_info "Check: ${INFRA_DIR}/overlays/${ENVIRONMENT}/kustomization.yaml"
        exit 1
    fi
    print_success "Kustomize configuration is valid"
}

# =============================================================================
# Build and Update Images
# =============================================================================

update_image_tags() {
    print_step "Updating image tags to: $IMAGE_TAG"
    local overlay_path="${INFRA_DIR}/overlays/${ENVIRONMENT}"
    cd "$overlay_path"

    # Check if we need to use local images for local deployment
    if [ "$ENVIRONMENT" = "local" ]; then
        print_info "Using local images for local deployment"
        # For local, build images if they don't exist
        for service in "${DEPLOY_SERVICES[@]}"; do
            if ! docker image inspect "${service}:${IMAGE_TAG}" &>/dev/null 2>&1; then
                if [ "$IMAGE_TAG" = "latest" ]; then
                    print_info "Building image for ${service}..."
                    docker build \
                        --build-arg "SERVICE_NAME=${service}" \
                        --build-arg "VERSION=${IMAGE_TAG}" \
                        -t "${service}:${IMAGE_TAG}" \
                        "$PROJECT_ROOT"
                fi
            fi
        done
    fi

    # Update image tags in kustomization
    for service in "${DEPLOY_SERVICES[@]}"; do
        local image_ref="${service}"
        if [ "$ENVIRONMENT" != "local" ]; then
            image_ref="ghcr.io/randev/${service}"
        fi
        kustomize edit set image "${service}=${image_ref}:${IMAGE_TAG}"
    done

    print_success "Image tags updated"
}

# =============================================================================
# Deployment
# =============================================================================

deploy() {
    print_header "Deploying to ${ENVIRONMENT}"
    print_info "Services: ${DEPLOY_SERVICES[*]}"
    print_info "Image tag: $IMAGE_TAG"
    print_info "Dry run: $DRY_RUN"

    local overlay_path="${INFRA_DIR}/overlays/${ENVIRONMENT}"

    # Build kustomized manifests
    print_step "Building manifests with Kustomize..."
    local manifest_file
    manifest_file="/tmp/randev-${ENVIRONMENT}-manifest.yaml"
    kustomize build "$overlay_path" > "$manifest_file"
    print_success "Manifests built: $manifest_file"

    if [ "$DRY_RUN" = true ]; then
        print_info "=== DRY RUN - Manifest preview ==="
        cat "$manifest_file"
        print_info "=== END DRY RUN ==="
        print_info "To apply: Remove --dry-run flag"
        return 0
    fi

    # Confirm for production
    if [ "$ENVIRONMENT" = "production" ]; then
        print_warning "You are about to deploy to PRODUCTION!"
        echo -n "Services: "
        echo "${DEPLOY_SERVICES[*]}"
        echo -n "Image tag: $IMAGE_TAG"
        echo ""
        read -p "Are you sure? Type 'yes' to continue: " -r
        if [[ ! $REPLY =~ ^yes$ ]]; then
            print_info "Deployment cancelled"
            exit 0
        fi
    fi

    # Save pre-deployment state for rollback
    if [ "$ROLLBACK" = true ]; then
        save_pre_deployment_state
    fi

    # Apply manifests
    print_step "Applying manifests..."
    kubectl apply -f "$manifest_file"
    print_success "Manifests applied"

    # Wait for rollouts
    print_step "Waiting for rollouts..."
    local prefix=""
    case "$ENVIRONMENT" in
        local) prefix="local-" ;;
        staging) prefix="staging-" ;;
        production) prefix="prod-" ;;
    esac

    local namespace="randev-${ENVIRONMENT}"
    local failed_services=()

    for service in "${DEPLOY_SERVICES[@]}"; do
        print_step "Waiting for ${prefix}${service}..."
        if kubectl rollout status "deployment/${prefix}${service}" -n "$namespace" --timeout="${WAIT_TIMEOUT}s"; then
            print_success "${prefix}${service} is ready"
        else
            print_error "${prefix}${service} rollout failed or timed out"
            failed_services+=("$service")
        fi
    done

    # Health check
    if [ "$HEALTH_CHECK" = true ] && [ ${#failed_services[@]} -eq 0 ]; then
        run_health_checks
    fi

    # Summary
    print_header "Deployment Summary"
    print_info "Environment: $ENVIRONMENT"
    print_info "Namespace: $namespace"
    print_info "Services deployed: ${DEPLOY_SERVICES[*]}"

    if [ ${#failed_services[@]} -gt 0 ]; then
        print_error "Failed services: ${failed_services[*]}"

        if [ "$ROLLBACK" = true ] && [ "$DRY_RUN" = false ]; then
            print_warning "Initiating automatic rollback..."
            rollback
        fi
        exit 1
    else
        print_success "All services deployed successfully!"
    fi

    # Show deployment info
    print_info ""
    kubectl get pods -n "$namespace" -l "environment=${ENVIRONMENT}" || true
    kubectl get svc -n "$namespace" || true
    if [ "$ENVIRONMENT" != "local" ]; then
        kubectl get ingress -n "$namespace" || true
    fi
}

# =============================================================================
# Health Check
# =============================================================================

run_health_checks() {
    print_header "Health Checks"
    local namespace="randev-${ENVIRONMENT}"
    local prefix=""
    case "$ENVIRONMENT" in
        local) prefix="local-" ;;
        staging) prefix="staging-" ;;
        production) prefix="prod-" ;;
    esac

    # Check gateway health endpoint
    print_step "Checking gateway health..."
    local gateway_pod
    gateway_pod=$(kubectl get pod -n "$namespace" -l "app.kubernetes.io/name=gateway-service" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || true)

    if [ -n "$gateway_pod" ]; then
        local health_output
        if kubectl exec -n "$namespace" "$gateway_pod" -- wget -qO- http://localhost:8080/actuator/health 2>/dev/null; then
            print_success "Gateway health check passed"
        else
            print_warning "Gateway health check could not be executed"
        fi
    else
        print_warning "Gateway pod not found for health check"
    fi

    # Check all pods are running
    print_step "Checking pod status..."
    local not_running
    not_running=$(kubectl get pods -n "$namespace" --field-selector=status.phase!=Running --no-headers 2>/dev/null || true)
    if [ -z "$not_running" ]; then
        print_success "All pods are running"
    else
        print_warning "Some pods are not running:"
        echo "$not_running"
    fi

    print_success "Health checks completed"
}

# =============================================================================
# Rollback
# =============================================================================

save_pre_deployment_state() {
    print_step "Saving pre-deployment state..."
    local namespace="randev-${ENVIRONMENT}"
    local state_file="/tmp/randev-${ENVIRONMENT}-pre-deployment.json"

    kubectl get deployments -n "$namespace" -o json > "$state_file" 2>/dev/null || echo "[]" > "$state_file"
    print_info "Pre-deployment state saved to $state_file"
}

rollback() {
    print_header "Rolling Back Deployment"
    local namespace="randev-${ENVIRONMENT}"

    local prefix=""
    case "$ENVIRONMENT" in
        local) prefix="local-" ;;
        staging) prefix="staging-" ;;
        production) prefix="prod-" ;;
    esac

    for service in "${DEPLOY_SERVICES[@]}"; do
        print_step "Rolling back ${prefix}${service}..."
        kubectl rollout undo "deployment/${prefix}${service}" -n "$namespace" || true
    done

    print_step "Waiting for rollback to complete..."
    for service in "${DEPLOY_SERVICES[@]}"; do
        if kubectl rollout status "deployment/${prefix}${service}" -n "$namespace" --timeout="${WAIT_TIMEOUT}s" 2>/dev/null; then
            print_success "${prefix}${service} rolled back"
        else
            print_error "${prefix}${service} rollback may have issues"
        fi
    done

    print_success "Rollback completed"
}

# =============================================================================
# Main
# =============================================================================

main() {
    parse_args "$@"
    validate_environment
    check_prerequisites
    update_image_tags
    deploy
}

main "$@"
