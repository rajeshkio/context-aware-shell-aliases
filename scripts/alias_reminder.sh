#!/bin/bash

# Context-Aware Alias Reminder - Detection Script
# Detects your current environment and shows relevant shortcuts

SHOW_ALIASES=${SHOW_ALIASES:-true}
ALIAS_REMINDER_FREQUENCY=${ALIAS_REMINDER_FREQUENCY:-always}

should_show_reminder() {
    if [ "$SHOW_ALIASES" != "true" ]; then
        return 1
    fi
    
    if [ "$ALIAS_REMINDER_FREQUENCY" = "never" ]; then
        return 1
    fi
    
    if [ "$ALIAS_REMINDER_FREQUENCY" = "daily" ]; then
        local last_shown_file="$HOME/.alias_reminder_last_shown"
        local today=$(date +%Y-%m-%d)
        
        if [ -f "$last_shown_file" ]; then
            local last_shown=$(cat "$last_shown_file")
            if [ "$last_shown" = "$today" ]; then
                return 1
            fi
        fi
        
        echo "$today" > "$last_shown_file"
    fi
    
    return 0
}

show_context_aliases() {
    local aliases_to_show=()
    local context_found=false
    
    # Check git context
    if git rev-parse --git-dir > /dev/null 2>&1; then
        aliases_to_show+=("Git: ga (add) | gc (commit) | gco (checkout) | gp (push)")
        context_found=true
    fi
    
    # Check Pulumi context
    if [ -f "Pulumi.yaml" ] || [ -f "Pulumi.yml" ]; then
        aliases_to_show+=("Pulumi: purn <n> | pdelete <n> | pprotected | pfind <term>")
        context_found=true
    fi
    
    # Check Kubernetes context
    if kubectl config current-context > /dev/null 2>&1; then
        aliases_to_show+=("K8s: kg (get) | kgp (pods) | kd (describe)")
        context_found=true
    fi
    
    # Check Docker context
    if [ -f "Dockerfile" ] || [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ]; then
        aliases_to_show+=("Docker: dps (ps -a) | dlogs (logs -f) | dstop (stop all)")
        context_found=true
    fi
    
    # Check Terraform context
    if [ -f "main.tf" ] || compgen -G "*.tf" > /dev/null 2>&1; then
        aliases_to_show+=("Terraform: tf (terraform) | tfa (apply) | tfp (plan)")
        context_found=true
    fi
    
    # Check Node.js context
    if [ -f "package.json" ]; then
        aliases_to_show+=("Node: nr (npm run) | ni (npm install) | nrd (npm run dev)")
        context_found=true
    fi
    
    # Show generic shortcuts if no context detected
    if [ "$context_found" = false ]; then
        aliases_to_show+=("Navigation: .. (up 1) | ... (up 2) | l (ls -la)")
    fi
    
    if [ ${#aliases_to_show[@]} -gt 0 ]; then
        echo ""
        echo "💡 Quick shortcuts available:"
        for alias_line in "${aliases_to_show[@]}"; do
            echo "   $alias_line"
        done
        echo "   Type 'halias' for complete list, 'halias-off' to disable"
        echo ""
    fi
}

if should_show_reminder; then
    show_context_aliases
fi
