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
${BLUE}Usage:${NC} ./linear-cleanup.sh <ticket-id> [--delete-remote]

Cleans up worktree and branches after a PR is merged.

${YELLOW}Arguments:${NC}
  ticket-id         Ticket ID (e.g., LIN-123, EXT-9, or just 123 for lin-123)
  --delete-remote   Also delete the remote branch (optional)

${YELLOW}Examples:${NC}
  ./linear-cleanup.sh EXT-9
  ./linear-cleanup.sh LIN-123 --delete-remote

${YELLOW}This will:${NC}
  1. Remove the worktree at ../.worktrees/worktree-<ticket-id>/
  2. Delete the local feature branch
  3. Optionally delete the remote branch (if --delete-remote flag is used)
  4. Optionally mark the Linear issue as Done (you'll be asked)

${YELLOW}View active worktrees before cleanup:${NC}
  git worktree list
EOF
}

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Parse and normalize ticket ID
normalize_ticket_id() {
    local input=$1
    local normalized=$(echo "$input" | tr '[:upper:]' '[:lower:]')
    if [[ "$normalized" =~ ^[0-9]+$ ]]; then
        normalized="lin-${normalized}"
    fi
    if [[ ! "$normalized" =~ ^[a-z]+-[0-9]+$ ]]; then
        echo -e "${RED}Error: Invalid ticket ID format: $input${NC}" >&2
        echo -e "Expected format: PREFIX-123 (e.g., LIN-123, EXT-9) or just a number (defaults to lin-)" >&2
        exit 1
    fi
    echo "$normalized"
}

# Find branch name for the ticket
find_branch_name() {
    local ticket_id=$1

    # Look for branches matching the ticket ID pattern
    # Could be feature/<ticket-id>-* or fix/<ticket-id>-*
    local branches=$(git branch --list "feature/${ticket_id}-*" "fix/${ticket_id}-*" 2>/dev/null)

    if [ -z "$branches" ]; then
        echo ""
        return 1
    fi

    # If multiple branches found, return the first one
    echo "$branches" | head -n 1 | sed 's/^[* ]*//'
}

# Remove worktree
remove_worktree() {
    local ticket_id=$1
    local worktree_path="${WORKTREES_PATH}/worktree-${ticket_id}"

    echo -e "${YELLOW}Removing worktree...${NC}\n"

    # Check if worktree exists
    if [ ! -d "$worktree_path" ]; then
        echo -e "${YELLOW}⚠${NC} Worktree directory not found: $worktree_path"
        echo -e "   Skipping worktree removal\n"
        return 0
    fi

    # Check if it's actually a worktree
    if ! git worktree list | grep -q "$worktree_path"; then
        echo -e "${YELLOW}⚠${NC} Directory exists but is not a git worktree: $worktree_path"
        echo -e "   You may need to remove it manually: rm -rf $worktree_path\n"
        return 1
    fi

    # Remove the worktree
    echo -e "${YELLOW}→${NC} Removing worktree at $worktree_path..."
    if git worktree remove "$worktree_path" --force; then
        echo -e "${GREEN}✓${NC} Worktree removed\n"
    else
        echo -e "${RED}Error: Failed to remove worktree${NC}"
        echo -e "Try manually: git worktree remove --force $worktree_path"
        exit 1
    fi
}

# Delete local branch
delete_local_branch() {
    local ticket_id=$1

    echo -e "${YELLOW}Deleting local branch...${NC}\n"

    # Find the branch name
    local branch_name=$(find_branch_name "$ticket_id")

    if [ -z "$branch_name" ]; then
        echo -e "${YELLOW}⚠${NC} No local branch found matching ticket $ticket_id"
        echo -e "   Checked patterns: feature/${ticket_id}-*, fix/${ticket_id}-*"
        echo -e "   Skipping local branch deletion\n"
        return 0
    fi

    echo -e "${YELLOW}→${NC} Found branch: $branch_name"

    # Check if we're currently on this branch
    local current_branch=$(git branch --show-current)
    if [ "$current_branch" = "$branch_name" ]; then
        echo -e "${YELLOW}→${NC} Currently on branch $branch_name, switching to default branch first..."

        # Get default branch
        local default_branch=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')
        if [ -z "$default_branch" ]; then
            default_branch="master"
        fi

        git checkout "$default_branch"
    fi

    # Delete the branch
    echo -e "${YELLOW}→${NC} Deleting local branch: $branch_name..."
    if git branch -D "$branch_name"; then
        echo -e "${GREEN}✓${NC} Local branch deleted\n"
    else
        echo -e "${RED}Error: Failed to delete local branch${NC}"
        exit 1
    fi
}

# Delete remote branch
delete_remote_branch() {
    local ticket_id=$1

    echo -e "${YELLOW}Deleting remote branch...${NC}\n"

    # Find the branch name (should match local)
    local branch_name=$(find_branch_name "$ticket_id")

    if [ -z "$branch_name" ]; then
        echo -e "${YELLOW}⚠${NC} Cannot determine branch name for ticket $ticket_id"
        echo -e "   Skipping remote branch deletion\n"
        return 0
    fi

    # Check if remote branch exists
    if ! git ls-remote --exit-code --heads origin "$branch_name" >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠${NC} Remote branch not found: origin/$branch_name"
        echo -e "   Already deleted or never pushed\n"
        return 0
    fi

    echo -e "${YELLOW}→${NC} Deleting remote branch: origin/$branch_name..."
    if git push origin --delete "$branch_name"; then
        echo -e "${GREEN}✓${NC} Remote branch deleted\n"
    else
        echo -e "${RED}Error: Failed to delete remote branch${NC}"
        echo -e "It may have already been deleted via GitHub PR merge."
        echo -e "You can try manually: git push origin --delete $branch_name\n"
        return 1
    fi
}

# Mark Linear issue as done
mark_linear_done() {
    local ticket_id=$1

    echo -e "${YELLOW}Marking Linear issue as done...${NC}\n"

    # Convert to uppercase for Linear API (lin-123 → LIN-123)
    local linear_ticket=$(echo "$ticket_id" | tr '[:lower:]' '[:upper:]')

    echo -e "${YELLOW}→${NC} Marking $linear_ticket as Done..."

    # Run Claude in dontAsk mode to mark issue as done
    # Redirect stderr to hide verbose Claude output, only show errors
    if claude --permission-mode dontAsk "Mark Linear issue $linear_ticket as Done" 2>&1 | grep -q "Error:"; then
        echo -e "${YELLOW}⚠${NC} Could not automatically mark Linear issue as Done"
        echo -e "   You may need to update it manually in Linear\n"
        return 1
    else
        echo -e "${GREEN}✓${NC} Linear issue marked as Done\n"
        return 0
    fi
}

# Main function
main() {
    echo -e "${BLUE}=== Linear Ticket Cleanup ===${NC}\n"

    # Check arguments
    if [ $# -eq 0 ]; then
        show_usage
        exit 1
    fi

    if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        show_usage
        exit 0
    fi

    # Parse arguments
    local ticket_id=$(normalize_ticket_id "$1")
    local delete_remote=false

    if [ $# -eq 2 ] && [ "$2" = "--delete-remote" ]; then
        delete_remote=true
    fi

    echo -e "${GREEN}✓${NC} Ticket ID: $ticket_id\n"

    # Show what will be cleaned up
    echo -e "${BLUE}Cleanup plan:${NC}"
    echo -e "  • Worktree: ${WORKTREES_PATH}/worktree-${ticket_id}/"
    echo -e "  • Local branch: feature/${ticket_id}-* or fix/${ticket_id}-*"
    if [ "$delete_remote" = true ]; then
        echo -e "  • Remote branch: origin/feature/${ticket_id}-* or origin/fix/${ticket_id}-*"
    fi
    echo ""

    # Confirm
    read -p "Proceed with cleanup? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}ℹ${NC} Cleanup cancelled"
        exit 0
    fi
    echo ""

    # Execute cleanup
    remove_worktree "$ticket_id"
    delete_local_branch "$ticket_id"

    if [ "$delete_remote" = true ]; then
        delete_remote_branch "$ticket_id"
    fi

    # Ask about marking Linear issue as done
    local linear_ticket_upper=$(echo "$ticket_id" | tr '[:lower:]' '[:upper:]')
    echo -e "${BLUE}Mark Linear issue $linear_ticket_upper as Done?${NC}"
    read -p "(y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo ""
        mark_linear_done "$ticket_id"
    else
        echo -e "${BLUE}ℹ${NC} Skipping Linear issue update\n"
    fi

    # Success message
    echo -e "${GREEN}=== Cleanup Complete! ===${NC}\n"
    echo "Remaining worktrees:"
    git worktree list
}

# Run main function
main "$@"
