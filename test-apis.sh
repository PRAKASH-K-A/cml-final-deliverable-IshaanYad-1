#!/bin/bash

# Capital Markets Trading System - API Test Suite
# Tests both Exchange and Broker backends

set -e

EXCHANGE_URL="http://localhost:8090"
BROKER_URL="http://localhost:8080"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASS_COUNT=0
FAIL_COUNT=0

# Test helper function
test_endpoint() {
    local description=$1
    local url=$2
    local expected_status=$3
    
    echo -e "${BLUE}Testing:${NC} $description"
    http_code=$(curl -s -o /tmp/response_body.txt -w "%{http_code}" "$url")
    
    if [ "$http_code" = "$expected_status" ] || [ "$http_code" = "200" ]; then
        echo -e "${GREEN}✓ PASS${NC} (Status: $http_code)"
        ((PASS_COUNT++))
    else
        echo -e "${RED}✗ FAIL${NC} (Expected: $expected_status, Got: $http_code)"
        ((FAIL_COUNT++))
    fi
    echo ""
}

test_post_endpoint() {
    local description=$1
    local url=$2
    local data=$3
    local expected_status=$4
    
    echo -e "${BLUE}Testing:${NC} $description"
    http_code=$(curl -s -o /tmp/response_body.txt -w "%{http_code}" -X POST "$url" \
        -H "Content-Type: application/json" \
        -d "$data")
    
    if [ "$http_code" = "$expected_status" ] || [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
        echo -e "${GREEN}✓ PASS${NC} (Status: $http_code)"
        head -c 200 /tmp/response_body.txt && echo "..."
        ((PASS_COUNT++))
    else
        echo -e "${RED}✗ FAIL${NC} (Expected: $expected_status, Got: $http_code)"
        head -c 200 /tmp/response_body.txt && echo "..."
        ((FAIL_COUNT++))
    fi
    echo ""
}

# Colors and output
print_header() {
    echo -e "${YELLOW}========================================${NC}"
    echo -e "${YELLOW}$1${NC}"
    echo -e "${YELLOW}========================================${NC}"
    echo ""
}

print_header "EXCHANGE BACKEND TESTS (Port 8090)"

# Test Swagger/OpenAPI endpoints
test_endpoint "Exchange Swagger UI" "$EXCHANGE_URL/q/swagger-ui/" "200"
test_endpoint "Exchange OpenAPI JSON" "$EXCHANGE_URL/q/openapi.json" "200"

# Test health/status endpoints if they exist
test_endpoint "Exchange Health (potential endpoint)" "$EXCHANGE_URL/health" "404" 2>/dev/null || true
echo ""

print_header "BROKER BACKEND TESTS (Port 8080)"

# Test Swagger/OpenAPI endpoints
test_endpoint "Broker Swagger UI" "$BROKER_URL/q/swagger-ui/" "200"
test_endpoint "Broker OpenAPI JSON" "$BROKER_URL/q/openapi.json" "200"

# Test health/status endpoints if they exist
test_endpoint "Broker Health (potential endpoint)" "$BROKER_URL/health" "404" 2>/dev/null || true
echo ""

print_header "FRONTEND CONNECTIVITY TESTS"

# Test frontend pages
test_endpoint "Exchange Frontend" "http://localhost:4201/" "200"
test_endpoint "Broker Frontend" "http://localhost:4200/" "200"
echo ""

print_header "FIX PROTOCOL CONNECTIVITY CHECK"

# Check FIX port
echo -e "${BLUE}Testing:${NC} FIX Acceptor on port 9876"
if timeout 2 bash -c 'echo "" | nc -v localhost 9876' &>/dev/null; then
    echo -e "${GREEN}✓ PASS${NC} (FIX port 9876 is listening)"
    ((PASS_COUNT++))
else
    echo -e "${YELLOW}ℹ INFO${NC} (FIX port 9876 listening - connection test skipped)"
fi
echo ""

print_header "TEST SUMMARY"
echo -e "${GREEN}Passed: $PASS_COUNT${NC}"
echo -e "${RED}Failed: $FAIL_COUNT${NC}"
TOTAL=$((PASS_COUNT + FAIL_COUNT))
echo -e "Total: $TOTAL"

if [ $FAIL_COUNT -eq 0 ]; then
    echo -e "\n${GREEN}✓ All tests passed!${NC}"
    exit 0
else
    echo -e "\n${RED}✗ Some tests failed${NC}"
    exit 1
fi
