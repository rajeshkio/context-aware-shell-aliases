#!/bin/bash

# Context-Aware Alias Reminder - Help System
# Provides commands to view, filter, and toggle alias reminders

show_all_aliases() {
    cat << 'EOF'
📚 All Available Shortcuts
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Navigation:
  ..          → cd ..
  ...         → cd ../..
  l           → ls -la

Git shortcuts:
  ga          → git add
  gc          → git commit
  gco         → git checkout
  gl          → git log --oneline -10
  gp          → git push
  gs          → git status

Kubernetes shortcuts:
  k           → kubectl
  kg          → kubectl get
  kgp         → kubectl get pods
  kgd         → kubectl get deployments
  kd          → kubectl describe
  kdp         → kubectl describe pod

Pulumi basic:
  p           → pulumi
  pup         → pulumi up
  pdown       → pulumi destroy
  ppreview    → pulumi preview
  pstack      → pulumi stack

Pulumi advanced:
  purn <n>    → Get resource URN
  plist       → List all resources
  pprotected  → List protected resources
  pdelete <n> → Remove from state (keep infra)
  pdestroy <n>→ Destroy infrastructure
  pfind <term>→ Search resources
  pstatus     → Quick stack status

Docker shortcuts:
  dps         → docker ps -a
  dlogs       → docker logs -f
  dstop       → docker stop $(docker ps -q)
  dclean      → docker system prune -af

Terraform shortcuts:
  tf          → terraform
  tfa         → terraform apply
  tfp         → terraform plan
  tfd         → terraform destroy

Node.js shortcuts:
  nr          → npm run
  ni          → npm install
  nrd         → npm run dev
  nrb         → npm run build

System utilities:
  myip        → Show public IP
  ports       → Show listening ports

Commands:
  halias      → Show this help
  halias-off  → Disable startup reminders
  halias-on   → Enable startup reminders

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
EOF
}

show_filtered_aliases() {
    local filter="$1"
    
    case "$filter" in
        git)
            echo "Git shortcuts:"
            echo "  ga  → git add"
            echo "  gc  → git commit"
            echo "  gco → git checkout"
            echo "  gl  → git log --oneline -10"
            echo "  gp  → git push"
            echo "  gs  → git status"
            ;;
        k8s|kubernetes)
            echo "Kubernetes shortcuts:"
            echo "  k   → kubectl"
            echo "  kg  → kubectl get"
            echo "  kgp → kubectl get pods"
            echo "  kd  → kubectl describe"
            ;;
        pulumi|p)
            echo "Pulumi shortcuts:"
            echo ""
            echo "Basic:"
            echo "  p        → pulumi"
            echo "  pup      → pulumi up"
            echo "  pdown    → pulumi destroy"
            echo ""
            echo "Advanced:"
            echo "  purn <n> → Get resource URN"
            echo "  plist    → List all resources"
            echo "  pdelete <n> → Remove from state"
            echo "  pprotected → List protected resources"
            ;;
        docker)
            echo "Docker shortcuts:"
            echo "  dps     → docker ps -a"
            echo "  dlogs   → docker logs -f"
            echo "  dstop   → docker stop all containers"
            echo "  dclean  → docker system prune"
            ;;
        terraform|tf)
            echo "Terraform shortcuts:"
            echo "  tf      → terraform"
            echo "  tfa     → terraform apply"
            echo "  tfp     → terraform plan"
            echo "  tfd     → terraform destroy"
            ;;
        node|npm)
            echo "Node.js shortcuts:"
            echo "  nr      → npm run"
            echo "  ni      → npm install"
            echo "  nrd     → npm run dev"
            echo "  nrb     → npm run build"
            ;;
        *)
            echo "Usage: halias [git|k8s|pulumi|docker|terraform|node|system]"
            ;;
    esac
}

halias() {
    if [ -z "$1" ]; then
        show_all_aliases
    else
        show_filtered_aliases "$1"
    fi
}

halias-off() {
    echo "Disabling startup alias reminders..."
    
    # Update bashrc if it exists
    if [ -f ~/.bashrc ]; then
        if grep -q "export SHOW_ALIASES" ~/.bashrc; then
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=false/' ~/.bashrc
            else
                sed -i 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=false/' ~/.bashrc
            fi
        fi
    fi
    
    # Update zshrc if it exists
    if [ -f ~/.zshrc ]; then
        if grep -q "export SHOW_ALIASES" ~/.zshrc; then
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=false/' ~/.zshrc
            else
                sed -i 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=false/' ~/.zshrc
            fi
        fi
    fi
    
    export SHOW_ALIASES=false
    echo "✓ Reminders disabled. Use 'halias-on' to re-enable."
}

halias-on() {
    echo "Enabling startup alias reminders..."
    
    # Update bashrc if it exists
    if [ -f ~/.bashrc ]; then
        if grep -q "export SHOW_ALIASES" ~/.bashrc; then
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=true/' ~/.bashrc
            else
                sed -i 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=true/' ~/.bashrc
            fi
        fi
    fi
    
    # Update zshrc if it exists
    if [ -f ~/.zshrc ]; then
        if grep -q "export SHOW_ALIASES" ~/.zshrc; then
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=true/' ~/.zshrc
            else
                sed -i 's/export SHOW_ALIASES=.*/export SHOW_ALIASES=true/' ~/.zshrc
            fi
        fi
    fi
    
    export SHOW_ALIASES=true
    echo "✓ Reminders enabled."
}
