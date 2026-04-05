#!/bin/bash

# Quick Functional Test - Key Scenarios

EXCHANGE_URL="http://localhost:8090"

echo "========================================="
echo "QUICK FUNCTIONAL TEST"
echo "========================================="
echo ""

echo "1. Testing Order Submission..."
ORDER=$(curl -s -X POST "$EXCHANGE_URL/api/orders/submit" \
  -H "Content-Type: application/json" \
  -d '{
    "symbol": "AAPL",
    "side": "BUY",
    "quantity": 100,
    "price": 150.00,
    "clientId": "TEST_CLIENT"
  }')

ORDER_STATUS=$(echo "$ORDER" | jq '.status // "unknown"' 2>/dev/null)
ORDER_ID=$(echo "$ORDER" | jq '.clOrdId // .orderRefNumber' 2>/dev/null)
echo "  Status: $ORDER_STATUS"
echo "  Order ID: $ORDER_ID"
echo ""

echo "2. Testing Market Data Retrieval..."
MARKET=$(curl -s "$EXCHANGE_URL/api/marketdata/AAPL")
LAST_PRICE=$(echo "$MARKET" | jq '.lastPrice // "N/A"' 2>/dev/null)
echo "  AAPL Last Price: $LAST_PRICE"
echo ""

echo "3. Testing Orderbook..."
ORDERBOOK=$(curl -s "$EXCHANGE_URL/api/orderbook/AAPL")
BIDS=$(echo "$ORDERBOOK" | jq '.bids | length' 2>/dev/null)
ASKS=$(echo "$ORDERBOOK" | jq '.asks | length' 2>/dev/null)
echo "  Bids: $BIDS"
echo "  Asks: $ASKS"
echo ""

echo "4. Testing Options Pricing..."
OPTIONS=$(curl -s "$EXCHANGE_URL/api/options/price" \
  -H "Content-Type: application/json" \
  -d '{
    "symbol": "AAPL",
    "strikePrice": 150,
    "optionType": "CALL",
    "timeToExpiry": 30,
    "underlyingPrice": 155,
    "volatility": 0.25,
    "interestRate": 0.05
  }')
OPTION_PRICE=$(echo "$OPTIONS" | jq '.callPrice // .price // "N/A"' 2>/dev/null)
echo "  Option Price: $OPTION_PRICE"
echo ""

echo "5. Testing Order Retrieval..."
ORDERS=$(curl -s "$EXCHANGE_URL/api/orders")
ORDER_COUNT=$(echo "$ORDERS" | jq '. | length' 2>/dev/null)
echo "  Total Orders: $ORDER_COUNT"
echo ""

echo "6. Testing Session Status..."
SESSION=$(curl -s "$EXCHANGE_URL/api/session")
SESSION_STATE=$(echo "$SESSION" | jq '.lastSentSeqNum // .status // "N/A"' 2>/dev/null)
echo "  Session State: $SESSION_STATE"
echo ""

echo "========================================="
echo "✓ Quick functional test complete"
echo "========================================="
