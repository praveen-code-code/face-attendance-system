#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     Gmail Password Setup - Quick Configuration         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if .env file exists
if [ ! -f .env ]; then
    echo -e "${YELLOW}⚠ .env file not found, creating from .env.example${NC}"
    cp .env.example .env
fi

echo -e "${BLUE}Please follow these steps:${NC}"
echo ""
echo -e "${GREEN}Step 1:${NC} Get your Gmail App Password"
echo "  1. Go to: https://myaccount.google.com/"
echo "  2. Click: Security (left sidebar)"
echo "  3. Find: App passwords"
echo "  4. Select: Mail & Windows Computer"
echo "  5. Copy: 16-character password"
echo ""

read -p "Enter your Gmail app password: " gmail_password

if [ -z "$gmail_password" ]; then
    echo -e "${RED}✗ Password cannot be empty${NC}"
    exit 1
fi

# Update .env file
sed -i "s/GMAIL_PASSWORD=.*/GMAIL_PASSWORD=$gmail_password/" .env

echo -e "${GREEN}✓ Password saved to .env file${NC}"
echo ""

echo -e "${BLUE}Step 2:${NC} Restart Docker"
echo "  Running: docker-compose down && docker-compose up --build"
echo ""

read -p "Ready to restart Docker? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    docker-compose down
    docker-compose up --build
else
    echo -e "${YELLOW}Skipped. Run manually when ready:${NC}"
    echo "  docker-compose down"
    echo "  docker-compose up --build"
fi
