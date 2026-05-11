#!/usr/bin/env bash
# =============================================================================
# Randev Smart Booking Platform - Seed Data Script
# =============================================================================
# Seeds initial data for local development and testing:
#   - Admin user account
#   - Sample business with stores, staff, services
#   - Sample bookings and appointments
#   - Sample customers
#
# Usage:
#   ./scripts/seed-data.sh [options]
#
# Options:
#   -e, --env ENV       Environment: local|staging|production (default: local)
#   -u, --url URL       API Gateway base URL
#   -c, --count N       Number of records to create (default: 5)
#   --clean             Clean existing data before seeding
#   -h, --help          Show help
#
# Examples:
#   ./scripts/seed-data.sh
#   ./scripts/seed-data.sh --env staging --url https://api.staging.randev.io
#   ./scripts/seed-data.sh --count 10 --clean
# =============================================================================

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Defaults
ENVIRONMENT="local"
API_BASE_URL=""
COUNT=5
CLEAN=false
AUTH_TOKEN=""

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
    while [ $# -gt 0 ]; do
        case "$1" in
            -e|--env)
                ENVIRONMENT="$2"
                shift 2
                ;;
            -u|--url)
                API_BASE_URL="$2"
                shift 2
                ;;
            -c|--count)
                COUNT="$2"
                shift 2
                ;;
            --clean)
                CLEAN=true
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

    # Set default URL based on environment
    if [ -z "$API_BASE_URL" ]; then
        case "$ENVIRONMENT" in
            local) API_BASE_URL="http://localhost:8080" ;;
            staging) API_BASE_URL="https://api.staging.randev.io" ;;
            production) API_BASE_URL="https://api.randev.io" ;;
            *)
                print_error "Unknown environment: $ENVIRONMENT"
                exit 1
                ;;
        esac
    fi
}

show_help() {
    cat << 'EOF'
Usage: ./scripts/seed-data.sh [options]

Options:
  -e, --env ENV       Environment: local|staging|production (default: local)
  -u, --url URL       API Gateway base URL
  -c, --count N       Number of records to create (default: 5)
  --clean             Clean existing data before seeding
  -h, --help          Show help

Examples:
  ./scripts/seed-data.sh
  ./scripts/seed-data.sh --env staging --url https://api.staging.randev.io
  ./scripts/seed-data.sh --count 10 --clean
EOF
}

# =============================================================================
# API Client Functions
# =============================================================================

api_post() {
    local endpoint="$1"
    local payload="$2"
    local auth_header=""
    
    if [ -n "$AUTH_TOKEN" ]; then
        auth_header="Authorization: Bearer $AUTH_TOKEN"
    fi
    
    local response
    if [ -n "$auth_header" ]; then
        response=$(curl -s -w "\n%{http_code}" -X POST \
            -H "Content-Type: application/json" \
            -H "$auth_header" \
            -d "$payload" \
            "${API_BASE_URL}${endpoint}" 2>/dev/null || echo -e "\n000")
    else
        response=$(curl -s -w "\n%{http_code}" -X POST \
            -H "Content-Type: application/json" \
            -d "$payload" \
            "${API_BASE_URL}${endpoint}" 2>/dev/null || echo -e "\n000")
    fi
    
    echo "$response"
}

api_get() {
    local endpoint="$1"
    local auth_header=""
    
    if [ -n "$AUTH_TOKEN" ]; then
        auth_header="Authorization: Bearer $AUTH_TOKEN"
    fi
    
    if [ -n "$auth_header" ]; then
        curl -s -H "$auth_header" "${API_BASE_URL}${endpoint}" 2>/dev/null || echo "{}"
    else
        curl -s "${API_BASE_URL}${endpoint}" 2>/dev/null || echo "{}"
    fi
}

extract_http_code() {
    local response="$1"
    echo "$response" | tail -n 1
}

extract_body() {
    local response="$1"
    echo "$response" | sed '$d'
}

# =============================================================================
# Authentication
# =============================================================================

authenticate() {
    print_step "Authenticating as admin..."
    
    # Try to get token from Keycloak
    local token_response
    token_response=$(curl -s -w "\n%{http_code}" -X POST \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -d "grant_type=password" \
        -d "client_id=randev-backend" \
        -d "username=admin@randev.io" \
        -d "password=admin123" \
        "http://localhost:8089/realms/randev/protocol/openid-connect/token" 2>/dev/null || echo -e "\n000")
    
    local http_code
    http_code=$(extract_http_code "$token_response")
    
    if [ "$http_code" = "200" ]; then
        local body
        body=$(extract_body "$token_response")
        AUTH_TOKEN=$(echo "$body" | grep -o '"access_token":"[^"]*"' | cut -d'"' -f4)
        if [ -n "$AUTH_TOKEN" ]; then
            print_success "Authenticated successfully"
        else
            print_warning "Could not extract token, continuing without auth"
        fi
    else
        print_warning "Authentication failed (HTTP $http_code), continuing without auth"
    fi
}

# =============================================================================
# Seed Functions
# =============================================================================

seed_admin_user() {
    print_header "Creating Admin User"
    
    local payload='{
        "email": "admin@randev.io",
        "password": "Admin123!",
        "firstName": "System",
        "lastName": "Administrator",
        "role": "ADMIN",
        "phone": "+1-555-0100"
    }'
    
    local response
    response=$(api_post "/api/v1/auth/register" "$payload")
    local http_code
    http_code=$(extract_http_code "$response")
    
    if [ "$http_code" = "200" ] || [ "$http_code" = "201" ] || [ "$http_code" = "409" ]; then
        print_success "Admin user created (or already exists)"
    else
        print_warning "Admin user creation returned HTTP $http_code"
    fi
}

seed_business() {
    print_header "Creating Sample Businesses"
    
    local business_names=(
        "Elite Hair Studio"
        "Glow Beauty Salon"
        "FitPro Gym"
        "Zen Massage Therapy"
        "Nail Art Boutique"
        "Dental Care Center"
        "PhysioWell Clinic"
        "Pet Grooming Studio"
    )
    
    local business_types=(
        "HAIR_SALON"
        "BEAUTY_SALON"
        "GYM"
        "WELLNESS"
        "NAIL_SALON"
        "DENTAL"
        "PHYSIOTHERAPY"
        "PET_SERVICES"
    )
    
    local descriptions=(
        "Premium hair styling and coloring services"
        "Full-service beauty salon for all your needs"
        "Modern fitness center with personal training"
        "Relaxing massage and spa treatments"
        "Creative nail art and manicure services"
        "Family dental care with the latest technology"
        "Professional physiotherapy and rehabilitation"
        "Professional pet grooming and care services"
    )
    
    for i in $(seq 0 $((COUNT - 1))); do
        local idx=$((i % ${#business_names[@]}))
        local name="${business_names[$idx]}"
        local type="${business_types[$idx]}"
        local desc="${descriptions[$idx]}"
        
        local payload="{
            \\"name\\": \\"$name\\",
            \\"type\\": \\"$type\\",
            \\"description\\": \\"$desc\\",
            \\"email\\": \\"contact@$(echo "$name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-').com\\",
            \\"phone\\": \\"+1-555-$(printf '%04d' $((1000 + i)))\\",
            \\"website\\": \\"https://$(echo "$name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-').com\\",
            \\"currency\\": \\"USD\\",
            \\"timezone\\": \\"America/New_York\\",
            \\"status\\": \\"ACTIVE\\"
        }"
        
        local response
        response=$(api_post "/api/v1/businesses" "$payload")
        local http_code
        http_code=$(extract_http_code "$response")
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            local body
            body=$(extract_body "$response")
            local business_id
            business_id=$(echo "$body" | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)
            print_success "Business created: $name ${business_id:+($business_id)}"
            
            # Seed stores, staff, and services for this business
            seed_stores "$business_id" "$name"
            seed_staff "$business_id" "$name"
            seed_services "$business_id" "$name"
        else
            print_warning "Business '$name' creation returned HTTP $http_code"
        fi
    done
}

seed_stores() {
    local business_id="$1"
    local business_name="$2"
    
    local store_names=("Main Branch" "Downtown" "Westside" "Uptown" "Central")
    local cities=("New York" "Los Angeles" "Chicago" "Houston" "Phoenix")
    local states=("NY" "CA" "IL" "TX" "AZ")
    local zips=("10001" "90001" "60601" "77001" "85001")
    
    local num_stores=$((RANDOM % 3 + 1))
    
    for i in $(seq 0 $((num_stores - 1))); do
        local payload="{
            \\"businessId\\": \\"$business_id\\",
            \\"name\\": \\"${store_names[$i]}\\",
            \\"address\\": {
                \\"street\\": \\"$(printf '%d' $((100 + i * 100))) Main St\\",
                \\"city\\": \\"${cities[$i]}\\",
                \\"state\\": \\"${states[$i]}\\",
                \\"zipCode\\": \\"${zips[$i]}\\",
                \\"country\\": \\"US\\"
            },
            \\"phone\\": \\"+1-555-$(printf '%04d' $((2000 + i)))\\",
            \\"email\\": \\"${store_names[$i],,}@$(echo "$business_name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-').com\\",
            \\"timezone\\": \\"America/New_York\\",
            \\"status\\": \\"ACTIVE\\"
        }"
        
        local response
        response=$(api_post "/api/v1/businesses/$business_id/stores" "$payload")
        local http_code
        http_code=$(extract_http_code "$response")
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            print_success "  Store created: ${store_names[$i]}"
        fi
    done
}

seed_staff() {
    local business_id="$1"
    local business_name="$2"
    
    local first_names=("Emma" "Liam" "Olivia" "Noah" "Ava" "Ethan" "Sophia" "Mason")
    local last_names=("Johnson" "Williams" "Brown" "Jones" "Garcia" "Miller" "Davis" "Rodriguez")
    local roles=("STYLIST" "THERAPIST" "TRAINER" "NAIL_TECH" "DENTIST" "RECEPTIONIST" "MANAGER")
    
    local num_staff=$((RANDOM % 4 + 2))
    
    for i in $(seq 0 $((num_staff - 1))); do
        local first="${first_names[$((RANDOM % ${#first_names[@]}))]}"
        local last="${last_names[$((RANDOM % ${#last_names[@]}))]}"
        local role="${roles[$((RANDOM % ${#roles[@]}))]}"
        
        local payload="{
            \\"businessId\\": \\"$business_id\\",
            \\"firstName\\": \\"$first\\",
            \\"lastName\\": \\"$last\\",
            \\"email\\": \\"$(echo "$first.$last" | tr '[:upper:]' '[:lower:]')@$(echo "$business_name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-').com\\",
            \\"phone\\": \\"+1-555-$(printf '%04d' $((3000 + i)))\\",
            \\"role\\": \\"$role\\",
            \\"bio\\": \\"Professional $role with $(printf '%d' $((2 + RANDOM % 15))) years of experience\\",
            \\"status\\": \\"ACTIVE\\"
        }"
        
        local response
        response=$(api_post "/api/v1/businesses/$business_id/staff" "$payload")
        local http_code
        http_code=$(extract_http_code "$response")
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            print_success "  Staff created: $first $last ($role)"
        fi
    done
}

seed_services() {
    local business_id="$1"
    local business_name="$2"
    
    local service_names=(
        "Basic Consultation"
        "Premium Service"
        "Quick Session"
        "Full Package"
        "Express Treatment"
        "Deluxe Experience"
    )
    local durations=(15 30 45 60 30 90)
    local prices=("29.99" "59.99" "19.99" "99.99" "34.99" "149.99")
    
    local num_services=$((RANDOM % 4 + 2))
    
    for i in $(seq 0 $((num_services - 1))); do
        local payload="{
            \\"businessId\\": \\"$business_id\\",
            \\"name\\": \\"${service_names[$i]}\\",
            \\"description\\": \\"Professional ${service_names[$i],,} service\\",
            \\"durationMinutes\\": ${durations[$i]},
            \\"price\\": ${prices[$i]},
            \\"currency\\": \\"USD\\",
            \\"bufferMinutesBefore\\": 5,
            \\"bufferMinutesAfter\\": 5,
            \\"color\\": \\"#$(printf '%02x%02x%02x' $((RANDOM % 256)) $((RANDOM % 256)) $((RANDOM % 256)))\\",
            \\"status\\": \\"ACTIVE\\"
        }"
        
        local response
        response=$(api_post "/api/v1/businesses/$business_id/services" "$payload")
        local http_code
        http_code=$(extract_http_code "$response")
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            print_success "  Service created: ${service_names[$i]} (${durations[$i]}min, \$${prices[$i]})"
        fi
    done
}

seed_customers() {
    print_header "Creating Sample Customers"
    
    local first_names=("James" "Mary" "Robert" "Patricia" "John" "Jennifer" "Michael" "Linda" "David" "Elizabeth")
    local last_names=("Smith" "Johnson" "Williams" "Jones" "Brown" "Davis" "Miller" "Wilson" "Moore" "Taylor")
    
    for i in $(seq 0 $((COUNT - 1))); do
        local first="${first_names[$((RANDOM % ${#first_names[@]}))]}"
        local last="${last_names[$((RANDOM % ${#last_names[@]}))]}"
        local payload="{
            \\"email\\": \\"$(echo "$first.$last" | tr '[:upper:]' '[:lower:]')_$i@example.com\\",
            \\"password\\": \\"Customer123!\\",
            \\"firstName\\": \\"$first\\",
            \\"lastName\\": \\"$last\\",
            \\"phone\\": \\"+1-555-$(printf '%04d' $((5000 + i)))\\"
        }"
        
        local response
        response=$(api_post "/api/v1/auth/register" "$payload")
        local http_code
        http_code=$(extract_http_code "$response")
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            print_success "Customer created: $first $last"
        else
            print_warning "Customer '$first $last' returned HTTP $http_code"
        fi
    done
}

seed_bookings() {
    print_header "Creating Sample Bookings"
    
    # Get services and staff first
    local services_response
    services_response=$(api_get "/api/v1/businesses")
    
    local statuses=("PENDING" "CONFIRMED" "COMPLETED" "CANCELLED")
    local notes=(
        "First time customer"
        "Regular appointment"
        "Referred by friend"
        "Please prepare room in advance"
        "Customer has allergies - check notes"
    )
    
    # Create bookings with varied dates (next 7 days)
    for i in $(seq 0 $((COUNT - 1))); do
        local offset_days=$((RANDOM % 7))
        local offset_hours=$((9 + RANDOM % 8))
        local offset_minutes=$((RANDOM % 4 * 15))
        
        local payload="{
            \\"customerEmail\\": \\"$(echo "customer${i}" )@example.com\\",
            \\"customerName\\": \\"Sample Customer ${i}\\",
            \\"customerPhone\\": \\"+1-555-$(printf '%04d' $((6000 + i)))\\",
            \\"businessId\\": \\"business-${i}\\",
            \\"serviceId\\": \\"service-${i}\\",
            \\"staffId\\": \\"staff-${i}\\",
            \\"storeId\\": \\"store-${i}\\",
            \\"startTime\\": \\"2024-12-$(printf '%02d' $((1 + offset_days)))T$(printf '%02d' $offset_hours):$(printf '%02d' $offset_minutes):00\\",
            \\"durationMinutes\\": $((15 + RANDOM % 90)),
            \\"notes\\": \\"${notes[$((RANDOM % ${#notes[@]}))]}\\",
            \\"status\\": \\"${statuses[$((RANDOM % ${#statuses[@]}))]}\\"
        }"
        
        local response
        response=$(api_post "/api/v1/bookings" "$payload")
        local http_code
        http_code=$(extract_http_code "$response")
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            print_success "Booking created: Customer ${i} on 2024-12-$(printf '%02d' $((1 + offset_days))) at $(printf '%02d' $offset_hours):$(printf '%02d' $offset_minutes)"
        else
            print_warning "Booking $i returned HTTP $http_code (service may not be fully up yet)"
        fi
    done
}

# =============================================================================
# Verify Connectivity
# =============================================================================

check_connectivity() {
    print_step "Checking API connectivity..."
    
    local max_retries=30
    local retry_count=0
    
    while [ $retry_count -lt $max_retries ]; do
        local http_code
        http_code=$(curl -s -o /dev/null -w "%{http_code}" "${API_BASE_URL}/actuator/health" 2>/dev/null || echo "000")
        
        if [ "$http_code" = "200" ]; then
            print_success "API Gateway is reachable at ${API_BASE_URL}"
            return 0
        fi
        
        retry_count=$((retry_count + 1))
        print_info "Waiting for API... (attempt $retry_count/$max_retries)"
        sleep 2
    done
    
    print_warning "API Gateway not responding at ${API_BASE_URL}"
    print_info "You may need to start the services first:"
    print_info "  ./scripts/setup.sh infra"
    print_info "Continuing anyway - data seeding will be attempted..."
    return 1
}

# =============================================================================
# Summary
# =============================================================================

print_summary() {
    print_header "Seed Data Summary"
    echo -e "${BOLD}Environment:${NC}     ${CYAN}${ENVIRONMENT}${NC}"
    echo -e "${BOLD}API Base URL:${NC}    ${CYAN}${API_BASE_URL}${NC}"
    echo -e "${BOLD}Records created:${NC}  ${CYAN}${COUNT}${NC} per entity type"
    echo ""
    echo -e "${BOLD}Seeded data:${NC}"
    echo -e "  ${GREEN}✓${NC} Admin user (admin@randev.io)"
    echo -e "  ${GREEN}✓${NC} ${COUNT} sample businesses with stores, staff, and services"
    echo -e "  ${GREEN}✓${NC} ${COUNT} sample customers"
    echo -e "  ${GREEN}✓${NC} ${COUNT} sample bookings"
    echo ""
    echo -e "${BOLD}Next steps:${NC}"
    echo -e "  ${CYAN}•${NC} Access API Gateway at: ${CYAN}${API_BASE_URL}${NC}"
    echo -e "  ${CYAN}•${NC} Admin login: ${CYAN}admin@randev.io / Admin123!${NC}"
    echo -e "  ${CYAN}•${NC} Keycloak admin: ${CYAN}http://localhost:8089${NC} (admin/admin)"
    echo ""
}

# =============================================================================
# Main
# =============================================================================

main() {
    print_header "Randev Platform - Data Seeding"
    parse_args "$@"
    
    print_info "Environment: $ENVIRONMENT"
    print_info "API URL: $API_BASE_URL"
    print_info "Records per type: $COUNT"
    
    # Check connectivity
    check_connectivity
    
    # Authenticate
    authenticate
    
    # Seed data in order
    seed_admin_user
    seed_customers
    seed_business
    seed_bookings
    
    # Summary
    print_summary
}

main "$@"
