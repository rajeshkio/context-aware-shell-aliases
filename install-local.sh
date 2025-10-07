#!/bin/bash

# Context-Aware Shell Aliases - Local Installer
# Installs from files in the cloned repository
# Use this when you want to customize scripts before installing

set -e

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="${SCRIPT_DIR}/scripts"

print_header() {
    echo ""
    echo -e "${BOLD}${BLUE}================================================${NC}"
    echo -e "${BOLD}  Context-Aware Shell Aliases Installer${NC}"
    echo -e "${BOLD}  (Local Installation)${NC}"
    echo -e "${BOLD}${BLUE}================================================${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

detect_shell() {
    local shell_name=$(basename "$SHELL")
    
    if [[ "$shell_name" == "bash" ]]; then
        DETECTED_SHELL="bash"
        SHELL_RC="$HOME/.bashrc"
    elif [[ "$shell_name" == "zsh" ]]; then
        DETECTED_SHELL="zsh"
        SHELL_RC="$HOME/.zshrc"
    else
        print_error "Unsupported shell: $shell_name"
        print_info "This installer supports bash and zsh only"
        exit 1
    fi
    
    print_success "Detected shell: $DETECTED_SHELL"
}

check_local_files() {
    print_info "Checking for required files..."
    
    local missing_files=()
    
    if [ ! -f "${SCRIPTS_DIR}/alias_reminder.sh" ]; then
        missing_files+=("scripts/alias_reminder.sh")
    fi
    
    if [ ! -f "${SCRIPTS_DIR}/alias_help.sh" ]; then
        missing_files+=("scripts/alias_help.sh")
    fi
    
    if [ ! -f "${SCRIPTS_DIR}/sample_aliases.sh" ]; then
        missing_files+=("scripts/sample_aliases.sh")
    fi
    
    if [ ${#missing_files[@]} -gt 0 ]; then
        print_error "Missing required files:"
        for file in "${missing_files[@]}"; do
            echo "  - $file"
        done
        echo ""
        print_info "Make sure you're running this from the cloned repository"
        exit 1
    fi
    
    print_success "All required files found"
}

backup_existing_config() {
    if [ -f "$SHELL_RC" ]; then
        local backup_file="${SHELL_RC}.backup.$(date +%Y%m%d_%H%M%S)"
        cp "$SHELL_RC" "$backup_file"
        print_success "Backed up existing config to: $backup_file"
    fi
}

install_scripts() {
    print_info "Installing scripts from local repository..."
    
    # Copy detection script
    cp "${SCRIPTS_DIR}/alias_reminder.sh" "$HOME/.alias_reminder.sh"
    chmod +x "$HOME/.alias_reminder.sh"
    print_success "Installed: alias_reminder.sh"
    
    # Copy help script
    cp "${SCRIPTS_DIR}/alias_help.sh" "$HOME/.alias_help.sh"
    chmod +x "$HOME/.alias_help.sh"
    print_success "Installed: alias_help.sh"
}

install_sample_aliases() {
    print_info "Installing sample aliases..."
    
    # Check if aliases already exist
    if grep -q "# Context-Aware Aliases" "$SHELL_RC" 2>/dev/null; then
        print_warning "Sample aliases already installed, skipping"
        return
    fi
    
    echo "" >> "$SHELL_RC"
    echo "# Context-Aware Aliases - Sample shortcuts" >> "$SHELL_RC"
    cat "${SCRIPTS_DIR}/sample_aliases.sh" >> "$SHELL_RC"
    
    print_success "Installed sample aliases"
}

integrate_with_shell() {
    print_info "Integrating with $DETECTED_SHELL..."
    
    # Check if already integrated
    if grep -q "# Context-Aware Alias Reminder System" "$SHELL_RC" 2>/dev/null; then
        print_warning "Already integrated with $SHELL_RC"
        return
    fi
    
    cat >> "$SHELL_RC" << 'INTEGRATION_EOF'

# Context-Aware Alias Reminder System
export SHOW_ALIASES=true
export ALIAS_REMINDER_FREQUENCY=always

# Load alias help functions
if [ -f ~/.alias_help.sh ]; then
    source ~/.alias_help.sh
fi

# Show context-aware alias reminders on startup
if [ -f ~/.alias_reminder.sh ]; then
    source ~/.alias_reminder.sh
fi

# Track last shown context to prevent spam
LAST_ALIAS_CONTEXT=""

# Override cd to show context-aware reminders
cd() {
    builtin cd "$@" || return $?
    
    if [ "$SHOW_ALIASES" = "true" ]; then
        local current_context=""
        
        # Build context signature
        if git rev-parse --git-dir > /dev/null 2>&1; then
            current_context="${current_context}git,"
        fi
        
        if [ -f "Pulumi.yaml" ] || [ -f "Pulumi.yml" ]; then
            current_context="${current_context}pulumi,"
        fi
        
        if kubectl config current-context > /dev/null 2>&1; then
            current_context="${current_context}k8s,"
        fi
        
        if [ -f "Dockerfile" ] || [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ]; then
            current_context="${current_context}docker,"
        fi
        
        if [ -f "main.tf" ] || ls *.tf &>/dev/null 2>&1; then
            current_context="${current_context}terraform,"
        fi
        
        if [ -f "package.json" ]; then
            current_context="${current_context}node,"
        fi
        
        # Only show reminder if context changed
        if [ "$current_context" != "$LAST_ALIAS_CONTEXT" ]; then
            if [ -f ~/.alias_reminder.sh ]; then
                local old_freq="$ALIAS_REMINDER_FREQUENCY"
                export ALIAS_REMINDER_FREQUENCY=always
                source ~/.alias_reminder.sh
                export ALIAS_REMINDER_FREQUENCY="$old_freq"
            fi
            LAST_ALIAS_CONTEXT="$current_context"
        fi
    fi
}
INTEGRATION_EOF

    print_success "Integrated with $SHELL_RC"
}

configure_preferences() {
    echo ""
    echo -e "${BOLD}Configuration Options${NC}"
    echo ""
    
    # Ask about reminder frequency
    echo "How often should reminders appear?"
    echo "  1) Always (on every context change)"
    echo "  2) Daily (once per day)"
    echo "  3) Never (disabled, use 'halias' command only)"
    echo ""
    read -p "Choose (1-3) [default: 1]: " freq_choice
    
    case "$freq_choice" in
        2)
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' 's/export ALIAS_REMINDER_FREQUENCY=.*/export ALIAS_REMINDER_FREQUENCY=daily/' "$SHELL_RC"
            else
                sed -i 's/export ALIAS_REMINDER_FREQUENCY=.*/export ALIAS_REMINDER_FREQUENCY=daily/' "$SHELL_RC"
            fi
            print_success "Set frequency to: daily"
            ;;
        3)
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=false/' "$SHELL_RC"
            else
                sed -i 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=false/' "$SHELL_RC"
            fi
            print_success "Reminders disabled (use 'halias' command to view)"
            ;;
        *)
            print_success "Set frequency to: always"
            ;;
    esac
}

print_completion() {
    echo ""
    echo -e "${BOLD}${GREEN}================================================${NC}"
    echo -e "${BOLD}${GREEN}  Installation Complete!${NC}"
    echo -e "${BOLD}${GREEN}================================================${NC}"
    echo ""
    echo "Next steps:"
    echo ""
    echo "  1. Reload your shell:"
    echo -e "     ${BLUE}source $SHELL_RC${NC}"
    echo ""
    echo "  2. Navigate to any project directory to see context-aware reminders"
    echo ""
    echo "  3. Try these commands:"
    echo -e "     ${BLUE}halias${NC}       - Show all available shortcuts"
    echo -e "     ${BLUE}halias git${NC}   - Show git shortcuts only"
    echo -e "     ${BLUE}halias-off${NC}   - Disable reminders"
    echo -e "     ${BLUE}halias-on${NC}    - Enable reminders"
    echo ""
    echo "Files created:"
    echo "  • ~/.alias_reminder.sh   (detection script)"
    echo "  • ~/.alias_help.sh       (help system)"
    echo "  • $SHELL_RC (updated)"
    echo ""
    echo -e "${YELLOW}⚠${NC}  To apply changes now, run: ${BLUE}source $SHELL_RC${NC}"
    echo ""
    echo "To customize further:"
    echo "  • Edit scripts in: ${SCRIPTS_DIR}"
    echo "  • Run this installer again to update your installation"
    echo ""
}

uninstall() {
    print_info "Uninstalling context-aware alias system..."
    
    # Remove scripts
    rm -f "$HOME/.alias_reminder.sh"
    rm -f "$HOME/.alias_help.sh"
    rm -f "$HOME/.alias_reminder_last_shown"
    
    # Remove integration from shell config
    if [ -f "$SHELL_RC" ]; then
        # Create backup before modifying
        cp "$SHELL_RC" "${SHELL_RC}.pre-uninstall"
        
        # Remove the integration block
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' '/# Context-Aware Alias Reminder System/,/^cd()/d' "$SHELL_RC"
            sed -i '' '/^cd()/,/^}/d' "$SHELL_RC"
        else
            sed -i '/# Context-Aware Alias Reminder System/,/^cd()/d' "$SHELL_RC"
            sed -i '/^cd()/,/^}/d' "$SHELL_RC"
        fi
    fi
    
    print_success "Uninstalled successfully"
    print_info "Backup saved to: ${SHELL_RC}.pre-uninstall"
    print_info "Reload your shell to complete: source $SHELL_RC"
}

main() {
    # Check for uninstall flag
    if [[ "$1" == "--uninstall" ]] || [[ "$1" == "-u" ]]; then
        detect_shell
        uninstall
        exit 0
    fi
    
    print_header
    
    detect_shell
    check_local_files
    
    echo ""
    print_info "Installing from: $SCRIPTS_DIR"
    read -p "Continue with installation? (y/n) " -n 1 -r
    echo ""
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Installation cancelled"
        exit 0
    fi
    
    echo ""
    backup_existing_config
    install_scripts
    install_sample_aliases
    integrate_with_shell
    configure_preferences
    print_completion
}

# Run main function
main "$@"
