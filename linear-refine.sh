#!/usr/bin/env bash

set -euo pipefail

# linear-refine.sh
# Launcher script for the linear-refine Claude skill
# This script fetches a Linear issue and generates a detailed implementation plan

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="linear-refine"

#######################################
# Display usage information
#######################################
show_usage() {
    cat << EOF
${BLUE}linear-refine${NC} - Generate implementation plan for Linear issue

${YELLOW}Usage:${NC}
    ./linear-refine.sh <ticket-id>

${YELLOW}Arguments:${NC}
    ticket-id       Linear ticket ID (e.g., EXT-123 or just 123)
                    Number-only IDs are auto-prefixed with 'lin-'

${YELLOW}Examples:${NC}
    ./linear-refine.sh EXT-123    # Analyze ticket EXT-123
    ./linear-refine.sh 456        # Analyze ticket lin-456

${YELLOW}Description:${NC}
    This is a ${GREEN}planning-only${NC} workflow that:
    1. Fetches ticket details from Linear
    2. Enters plan mode to explore codebase
    3. Generates comprehensive implementation plan
    4. Posts plan as comment on Linear ticket

    ${YELLOW}Note:${NC} No code changes, branches, or PRs are created.
    Use '/linear-implement' for full implementation workflow.

${YELLOW}Prerequisites:${NC}
    - Claude CLI installed (npm install -g @anthropic-ai/claude)
    - Linear plugin configured in Claude Code
    - Access to Linear workspace

${YELLOW}Options:${NC}
    -h, --help      Show this help message

EOF
}

#######################################
# Check if a command exists
# Arguments:
#   $1 - Command name to check
# Returns:
#   0 if command exists, 1 otherwise
#######################################
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

#######################################
# Check prerequisites
# Exits with error if prerequisites not met
#######################################
check_prerequisites() {
    if ! command_exists claude; then
        echo -e "${RED}Error: Claude CLI is not installed${NC}" >&2
        echo -e "${YELLOW}Install with: npm install -g @anthropic-ai/claude${NC}" >&2
        exit 1
    fi
}

#######################################
# Normalize ticket ID format
# Converts number-only IDs to lin-<number>
# Arguments:
#   $1 - Raw ticket ID from user input
# Outputs:
#   Normalized ticket ID
#######################################
normalize_ticket_id() {
    local ticket_id="$1"

    # If ticket_id is just a number, prefix with 'lin-'
    if [[ "$ticket_id" =~ ^[0-9]+$ ]]; then
        echo "lin-$ticket_id"
    else
        echo "$ticket_id"
    fi
}

#######################################
# Verify we're in repository root
# Exits with error if not in correct directory
#######################################
check_repo_root() {
    if [[ ! -d ".claude/skills/$SKILL_NAME" ]]; then
        echo -e "${RED}Error: Must run from repository root${NC}" >&2
        echo -e "${YELLOW}Expected to find .claude/skills/$SKILL_NAME directory${NC}" >&2
        exit 1
    fi
}

#######################################
# Launch Claude with the skill
# Arguments:
#   $1 - Normalized ticket ID
#######################################
launch_claude() {
    local ticket_id="$1"

    echo -e "${BLUE}🎯 $SKILL_NAME: Generate implementation plan for Linear issue${NC}"
    echo ""

    # Execute Claude with the skill
    claude --permission-mode acceptEdits --agent product-manager "/$SKILL_NAME $ticket_id"
}

#######################################
# Main function
#######################################
main() {
    # Parse arguments
    if [[ $# -eq 0 ]] || [[ "$1" == "-h" ]] || [[ "$1" == "--help" ]]; then
        show_usage
        exit 0
    fi

    local raw_ticket_id="$1"

    # Validate ticket ID is not empty
    if [[ -z "$raw_ticket_id" ]]; then
        echo -e "${RED}Error: Ticket ID cannot be empty${NC}" >&2
        echo ""
        show_usage
        exit 1
    fi

    # Check prerequisites
    check_prerequisites

    # Check we're in repository root
    check_repo_root

    # Normalize ticket ID
    local ticket_id
    ticket_id=$(normalize_ticket_id "$raw_ticket_id")

    # Launch Claude with the skill
    launch_claude "$ticket_id"
}

# Run main function
main "$@"
