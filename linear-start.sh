#!/usr/bin/env bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
WORKTREES_PATH="../.worktrees"

# Show usage information
show_usage() {
    cat << EOF
${BLUE}Usage:${NC} ./linear-launcher.sh <ticket-id>

Creates a git worktree for a Linear ticket and launches Claude Code.

${YELLOW}Arguments:${NC}
  ticket-id    Ticket ID (e.g., LIN-123, EXT-9, or just 123 for lin-123)

${YELLOW}Examples:${NC}
  ./linear-launcher.sh LIN-123
  ./linear-launcher.sh EXT-9
  ./linear-launcher.sh 123         # Defaults to lin-123

${YELLOW}This will:${NC}
  1. Fetch from origin and determine the default branch
  2. Create a worktree at ../.worktrees/worktree-<ticket-id>/
  3. Launch Claude Code with the linear-implement skill

${YELLOW}Cleaning up after PR merge:${NC}
  git worktree remove ../.worktrees/worktree-<ticket-id>
  git branch -d feature/<ticket-id>-description

${YELLOW}View active worktrees:${NC}
  git worktree list
EOF
}

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
check_prerequisites() {
    echo -e "${YELLOW}Checking prerequisites...${NC}\n"

    local all_ok=true

    if command_exists "git"; then
        local version=$(git --version 2>&1)
        echo -e "${GREEN}✓${NC} $version"
    else
        echo -e "${RED}✗${NC} git: not found"
        all_ok=false
    fi

    if command_exists "claude"; then
        local version=$(claude --version 2>&1 | head -n 1)
        echo -e "${GREEN}✓${NC} Claude CLI: $version"
    else
        echo -e "${RED}✗${NC} Claude CLI: not found"
        echo -e "${YELLOW}→${NC} Install from: https://github.com/anthropics/claude-code"
        all_ok=false
    fi

    echo ""

    if [ "$all_ok" = false ]; then
        echo -e "${RED}Missing required dependencies. Please install them first.${NC}"
        exit 1
    fi
}

# Parse and normalize ticket ID
normalize_ticket_id() {
    local input=$1

    # Convert to lowercase
    local normalized=$(echo "$input" | tr '[:upper:]' '[:lower:]')

    # If input is just a number, prepend "lin-"
    if [[ "$normalized" =~ ^[0-9]+$ ]]; then
        normalized="lin-${normalized}"
    fi

    # Validate format: <prefix>-<number> (e.g., lin-123, ext-9)
    if [[ ! "$normalized" =~ ^[a-z]+-[0-9]+$ ]]; then
        echo -e "${RED}Error: Invalid ticket ID format: $input${NC}"
        echo -e "Expected format: PREFIX-123 (e.g., LIN-123, EXT-9) or just a number (defaults to lin-)"
        exit 1
    fi

    echo "$normalized"
}

# Fetch and determine default branch
fetch_and_get_default_branch() {
    echo -e "${YELLOW}Fetching from remote...${NC}\n" >&2

    # Check for uncommitted changes
    if [ -n "$(git status --porcelain)" ]; then
        echo -e "${RED}Error: You have uncommitted changes in the current directory${NC}" >&2
        echo -e "Please commit or stash your changes first:" >&2
        echo "" >&2
        git status --short >&2
        exit 1
    fi

    # Fetch latest from remote
    echo -e "${YELLOW}→${NC} Fetching latest changes from origin..." >&2
    if ! git fetch origin 2>&1; then
        echo -e "${RED}Error: Failed to fetch from origin${NC}" >&2
        exit 1
    fi

    # Determine the default branch
    echo -e "${YELLOW}→${NC} Determining default branch..." >&2
    local default_branch=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')

    # If symbolic ref doesn't exist, query the remote
    if [ -z "$default_branch" ]; then
        echo -e "${YELLOW}→${NC} Setting up remote HEAD tracking..." >&2
        git remote set-head origin --auto >/dev/null 2>&1
        default_branch=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')
    fi

    # Final fallback to master if still empty
    if [ -z "$default_branch" ]; then
        default_branch="master"
        echo -e "${YELLOW}⚠${NC} Could not determine default branch, using: $default_branch" >&2
    else
        echo -e "${GREEN}✓${NC} Default branch: $default_branch" >&2
    fi

    echo -e "${GREEN}✓${NC} Fetch complete\n" >&2
    echo "$default_branch"
}

# Create worktree
create_worktree() {
    local ticket_id=$1
    local default_branch=$2
    local worktree_path="${WORKTREES_PATH}/worktree-${ticket_id}"

    echo -e "${YELLOW}Creating worktree for ${ticket_id} from origin/${default_branch}...${NC}\n"

    # Create worktrees parent directory if needed
    if [ ! -d "$WORKTREES_PATH" ]; then
        echo -e "${YELLOW}→${NC} Creating worktrees directory: $WORKTREES_PATH"
        mkdir -p "$WORKTREES_PATH"
    fi

    # Check if worktree already exists
    if [ -d "$worktree_path" ]; then
        echo -e "${YELLOW}⚠${NC} Worktree directory already exists: $worktree_path\n"

        # Check if it's actually a worktree
        if git worktree list | grep -q "$worktree_path"; then
            echo -e "${BLUE}This is an existing worktree. Options:${NC}"
            echo "  1. Remove it and create a fresh one: git worktree remove $worktree_path"
            echo "  2. Navigate to it manually: cd $worktree_path"
            echo ""

            if [ -t 0 ]; then
                read -p "Remove and recreate? (y/n) " -n 1 -r
                echo
                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    echo -e "${YELLOW}→${NC} Removing existing worktree..."
                    git worktree remove "$worktree_path" --force
                else
                    echo -e "${BLUE}ℹ${NC} Keeping existing worktree. Exiting."
                    exit 0
                fi
            else
                echo -e "${RED}Error: Worktree exists and script is running non-interactively${NC}"
                exit 1
            fi
        else
            echo -e "${RED}Error: Directory exists but is not a git worktree${NC}"
            echo -e "Please remove it manually: rm -rf $worktree_path"
            exit 1
        fi
    fi

    # Create worktree from remote default branch
    echo -e "${YELLOW}→${NC} Creating worktree at $worktree_path from origin/${default_branch}..."
    if ! git worktree add "$worktree_path" "origin/${default_branch}"; then
        echo -e "${RED}Error: Failed to create worktree${NC}"
        exit 1
    fi

    echo -e "${GREEN}✓${NC} Worktree created at $worktree_path\n"

    # Copy Claude settings if they exist
    local settings_file=".claude/settings.local.json"
    if [ -f "$settings_file" ]; then
        echo -e "${YELLOW}→${NC} Copying Claude settings to worktree..."
        mkdir -p "$worktree_path/.claude"
        cp "$settings_file" "$worktree_path/$settings_file"
        echo -e "${GREEN}✓${NC} Claude settings copied\n"
    fi
}

# Launch Claude in the worktree
launch_claude() {
    local ticket_id=$1
    local worktree_path="${WORKTREES_PATH}/worktree-${ticket_id}"

    echo -e "${YELLOW}Launching Claude Code...${NC}\n"

    # Navigate to worktree
    cd "$worktree_path"

    # Verify we're in a valid git repository (worktrees have .git as a file, not directory)
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
        echo -e "${RED}Error: Worktree directory is not a git repository${NC}"
        exit 1
    fi

    echo -e "${BLUE}Working directory: $(pwd)${NC}"
    echo -e "${BLUE}Git branch: $(git branch --show-current)${NC}"
    echo -e "${BLUE}Linear ticket: ${ticket_id}${NC}\n"

    echo -e "${GREEN}=== Launching Claude Code ===${NC}\n"

    # Launch Claude with the skill
    exec claude --permission-mode plan "/linear-implement $ticket_id"
}

# Cleanup on error
cleanup_on_error() {
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        echo -e "\n${RED}Error occurred during setup (exit code: $exit_code)${NC}"
        echo -e "You may need to clean up manually:"
        echo "  - Check active worktrees: git worktree list"
        echo "  - Remove failed worktree: git worktree remove <path>"
    fi
}

# Main function
main() {
    # Set up error trap
    trap cleanup_on_error ERR

    echo -e "${BLUE}=== Linear Ticket Worktree Launcher ===${NC}\n"

    # Check arguments
    if [ $# -eq 0 ]; then
        show_usage
        exit 1
    fi

    if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        show_usage
        exit 0
    fi

    # Parse ticket ID
    local ticket_id=$(normalize_ticket_id "$1")
    echo -e "${GREEN}✓${NC} Ticket ID: $ticket_id\n"

    # Execute workflow
    check_prerequisites
    local default_branch=$(fetch_and_get_default_branch)
    create_worktree "$ticket_id" "$default_branch"
    launch_claude "$ticket_id"
}

# Run main function
main "$@"
