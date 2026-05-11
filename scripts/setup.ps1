# =============================================================================
# Randev Smart Booking Platform - Setup Script (Windows PowerShell)
# =============================================================================
# Usage:
#   .\scripts\setup.ps1 [command]
#
# Commands:
#   all       Run full setup (default)
#   deps      Check dependencies only
#   infra     Start local infrastructure (docker-compose)
#   build     Build all services
#   test      Run all tests
#   seed      Seed initial data
#   clean     Clean up containers and volumes
# =============================================================================

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("all", "deps", "infra", "build", "test", "seed", "stop", "clean", "info", "help")]
    [string]$Command = "all"
)

$ErrorActionPreference = "Stop"

# Script configuration
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Resolve-Path "$ScriptDir\.."
$MinJavaVersion = 21

# =============================================================================
# Utility Functions
# =============================================================================

function Write-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host $Title -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Step {
    param([string]$Message)
    Write-Host "==> " -ForegroundColor Blue -NoNewline
    Write-Host $Message -ForegroundColor White
}

function Write-Success {
    param([string]$Message)
    Write-Host "OK " -ForegroundColor Green -NoNewline
    Write-Host $Message
}

function Write-Warning {
    param([string]$Message)
    Write-Host "WARNING " -ForegroundColor Yellow -NoNewline
    Write-Host $Message
}

function Write-Error {
    param([string]$Message)
    Write-Host "ERROR " -ForegroundColor Red -NoNewline
    Write-Host $Message
}

function Write-Info {
    param([string]$Message)
    Write-Host "INFO " -ForegroundColor Cyan -NoNewline
    Write-Host $Message
}

# =============================================================================
# Check Prerequisites
# =============================================================================

function Test-Command {
    param([string]$Name)
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Success "$Name is installed"
        return $true
    } else {
        Write-Error "$Name is NOT installed"
        return $false
    }
}

function Test-Docker {
    Write-Step "Checking Docker..."
    if (Test-Command "docker") {
        $version = docker --version
        Write-Info "Docker version: $version"

        $info = docker info 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Docker daemon is not running"
            Write-Info "Start Docker Desktop or the Docker service"
            return $false
        }
        Write-Success "Docker daemon is running"

        # Check docker compose
        $composeCheck = docker compose version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Docker Compose plugin is available"
        } else {
            Write-Warning "Docker Compose plugin not available"
            return $false
        }
        return $true
    }
    return $false
}

function Test-Kubectl {
    Write-Step "Checking kubectl..."
    if (Test-Command "kubectl") {
        $version = kubectl version --client --output=json 2>$null | ConvertFrom-Json
        Write-Info "kubectl version: $($version.clientVersion.gitVersion)"
    }
}

function Test-Java {
    Write-Step "Checking Java..."
    if (Test-Command "java") {
        $versionStr = java -version 2>&1 | Select-String "version" | ForEach-Object { $_.ToString() }
        Write-Info "Java: $versionStr"

        # Extract major version
        $version = $versionStr -replace '.*version "([0-9]+).*', '$1'
        if ([int]$version -lt $MinJavaVersion) {
            Write-Error "Java $MinJavaVersion+ required, found Java $version"
            return $false
        }
        Write-Success "Java $version >= $MinJavaVersion"
        return $true
    }
    return $false
}

function Test-Flutter {
    Write-Step "Checking Flutter..."
    if (Test-Command "flutter") {
        $version = flutter --version | Select-Object -First 1
        Write-Info $version
    } else {
        Write-Warning "Flutter not installed (optional for backend-only development)"
    }
}

function Test-Node {
    Write-Step "Checking Node.js..."
    if (Test-Command "node") {
        $version = node --version
        Write-Info "Node.js version: $version"
    } else {
        Write-Warning "Node.js not installed (optional)"
    }
}

function Test-Kustomize {
    Write-Step "Checking Kustomize..."
    if (Test-Command "kustomize") {
        $version = kustomize version
        Write-Info "Kustomize version: $version"
    } else {
        Write-Warning "Kustomize not installed. Install via:"
        Write-Info "  choco install kustomize  (with Chocolatey)"
        Write-Info "  winget install Kubernetes.kustomize  (with winget)"
    }
}

function Test-AllDeps {
    Write-Header "Checking Prerequisites"
    $hasErrors = $false

    if (-not (Test-Docker)) { $hasErrors = $true }
    Test-Kubectl
    if (-not (Test-Java)) { $hasErrors = $true }
    Test-Flutter
    Test-Node
    Test-Kustomize

    if ($hasErrors) {
        Write-Error "Some required prerequisites are missing!"
        exit 1
    }

    Write-Success "All critical prerequisites are satisfied!"
}

# =============================================================================
# Infrastructure
# =============================================================================

function Start-Infrastructure {
    Write-Header "Starting Local Infrastructure"
    Set-Location $ProjectRoot

    if (Test-Path ".env") {
        Write-Info "Loading environment from .env file"
        Get-Content .env | ForEach-Object {
            if ($_ -match '^([^#][^=]*)=(.*)$') {
                [Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
            }
        }
    }

    Write-Step "Starting services with docker compose..."
    $services = @(
        "postgres-gateway", "postgres-booking", "postgres-business",
        "postgres-user", "postgres-notification", "postgres-ai-bot",
        "postgres-chat-connector", "postgres-analytics",
        "redis", "zookeeper", "kafka", "keycloak"
    )
    docker compose -f docker-compose.yml up -d @services

    Write-Step "Waiting for infrastructure to be healthy..."
    Start-Sleep -Seconds 15

    Write-Step "Checking service health..."
    foreach ($svc in @("redis", "zookeeper", "kafka")) {
        $running = docker ps --format "{{.Names}}" | Select-String "randev-$svc"
        if ($running) {
            Write-Success "$svc is running"
        } else {
            Write-Warning "$svc may not be running yet"
        }
    }

    Write-Success "Infrastructure is starting up!"
}

function Stop-Infrastructure {
    Write-Header "Stopping Local Infrastructure"
    Set-Location $ProjectRoot
    Write-Step "Stopping all containers..."
    docker compose down
    Write-Success "Infrastructure stopped"
}

function Clean-Infrastructure {
    Write-Header "Cleaning Up Infrastructure"
    Set-Location $ProjectRoot
    Write-Warning "This will remove all containers, volumes, and data!"
    $response = Read-Host "Are you sure? [y/N]"
    if ($response -match '^[Yy]$') {
        Write-Step "Removing containers and volumes..."
        docker compose down -v --remove-orphans
        Write-Success "All containers and volumes removed"
    } else {
        Write-Info "Cleanup cancelled"
    }
}

# =============================================================================
# Build Services
# =============================================================================

function Build-JavaServices {
    Write-Header "Building Java Services"
    Set-Location $ProjectRoot

    Write-Step "Running Gradle build..."
    if (Test-Path ".\gradlew.bat") {
        .\gradlew.bat build -x test -x integrationTest --no-daemon
    } else {
        Write-Error "Gradle wrapper not found. Make sure you're in the project root."
        exit 1
    }

    Write-Success "All Java services built successfully!"
}

function Build-FlutterApps {
    Write-Header "Building Flutter Applications"
    Set-Location $ProjectRoot

    $apps = @("store_app", "marketplace_app", "admin_app")
    foreach ($app in $apps) {
        if (Test-Path $app) {
            Write-Step "Getting dependencies for $app..."
            Push-Location $app
            flutter pub get
            Pop-Location
        } else {
            Write-Warning "Directory $app not found, skipping"
        }
    }

    Write-Success "Flutter apps dependencies resolved!"
}

# =============================================================================
# Testing
# =============================================================================

function Run-Tests {
    Write-Header "Running Tests"
    Set-Location $ProjectRoot

    Write-Step "Running Java unit tests..."
    .\gradlew.bat test --no-daemon
    if ($LASTEXITCODE -ne 0) { Write-Warning "Some tests failed" }

    Write-Step "Running Java integration tests..."
    .\gradlew.bat integrationTest --no-daemon
    if ($LASTEXITCODE -ne 0) { Write-Warning "Some integration tests failed" }

    Write-Success "Test run completed!"
}

# =============================================================================
# Seed Data
# =============================================================================

function Seed-Data {
    Write-Header "Seeding Initial Data"
    Set-Location $ProjectRoot
    Write-Step "Running seed script..."
    & "$ScriptDir\seed-data.ps1"
    Write-Success "Data seeding completed!"
}

# =============================================================================
# Print Helpful Info
# =============================================================================

function Print-InfoBanner {
    Write-Header "Randev Platform - Local Development"
    Write-Host "Services:" -ForegroundColor White
    Write-Host "  API Gateway        http://localhost:8080" -ForegroundColor Cyan
    Write-Host "  Booking Service    http://localhost:8081" -ForegroundColor Cyan
    Write-Host "  Business Service   http://localhost:8082" -ForegroundColor Cyan
    Write-Host "  User Service       http://localhost:8083" -ForegroundColor Cyan
    Write-Host "  Notification       http://localhost:8084" -ForegroundColor Cyan
    Write-Host "  AI Bot Service     http://localhost:8085" -ForegroundColor Cyan
    Write-Host "  Chat Connector     http://localhost:8086" -ForegroundColor Cyan
    Write-Host "  Analytics Service  http://localhost:8087" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Infrastructure:" -ForegroundColor White
    Write-Host "  Keycloak           http://localhost:8089" -ForegroundColor Cyan
    Write-Host "  Prometheus         http://localhost:9090" -ForegroundColor Cyan
    Write-Host "  Grafana            http://localhost:3000" -ForegroundColor Cyan
    Write-Host "  Redis              redis://localhost:6379" -ForegroundColor Cyan
    Write-Host "  PostgreSQL         localhost:5432-5439" -ForegroundColor Cyan
    Write-Host "  Kafka              localhost:9092" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Useful Commands:" -ForegroundColor White
    Write-Host "  .\scripts\setup.ps1 infra     Start infrastructure" -ForegroundColor Green
    Write-Host "  .\scripts\setup.ps1 clean     Clean up everything" -ForegroundColor Green
    Write-Host "  .\scripts\deploy.ps1 local    Deploy to local K8s" -ForegroundColor Green
    Write-Host ""
    Write-Host "Happy coding!" -ForegroundColor Cyan
}

# =============================================================================
# Main
# =============================================================================

switch ($Command) {
    "all" {
        Test-AllDeps
        Start-Infrastructure
        Build-JavaServices
        Build-FlutterApps
        Print-InfoBanner
    }
    "deps" { Test-AllDeps }
    "infra" {
        Test-AllDeps
        Start-Infrastructure
    }
    "build" {
        Build-JavaServices
        Build-FlutterApps
    }
    "test" { Run-Tests }
    "seed" { Seed-Data }
    "stop" { Stop-Infrastructure }
    "clean" { Clean-Infrastructure }
    "info" { Print-InfoBanner }
    "help" {
        Write-Host "Usage: .\setup.ps1 [command]"
        Write-Host ""
        Write-Host "Commands:"
        Write-Host "  all     Run full setup (default)"
        Write-Host "  deps    Check dependencies only"
        Write-Host "  infra   Start local infrastructure"
        Write-Host "  build   Build all services"
        Write-Host "  test    Run all tests"
        Write-Host "  seed    Seed initial data"
        Write-Host "  stop    Stop infrastructure"
        Write-Host "  clean   Clean up containers and volumes"
        Write-Host "  info    Show helpful information"
    }
}
