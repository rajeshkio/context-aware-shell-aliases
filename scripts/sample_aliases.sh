#!/bin/bash

# Context-Aware Alias Reminder - Sample Aliases
# Customize this file to add your own shortcuts

# Navigation aliases
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias l='ls -la'
alias ll='ls -lh'

# Git aliases
alias ga='git add'
alias gc='git commit'
alias gco='git checkout'
alias gl='git log --oneline -10'
alias gp='git push'
alias gs='git status'
alias gd='git diff'
alias gb='git branch'

# Kubernetes aliases (if kubectl is installed)
if command -v kubectl &> /dev/null; then
    alias k='kubectl'
    alias kg='kubectl get'
    alias kgp='kubectl get pods'
    alias kgd='kubectl get deployments'
    alias kgs='kubectl get services'
    alias kd='kubectl describe'
    alias kdp='kubectl describe pod'
    alias kl='kubectl logs'
    alias klf='kubectl logs -f'
fi

# Docker aliases (if docker is installed)
if command -v docker &> /dev/null; then
    alias dps='docker ps -a'
    alias di='docker images'
    alias dlogs='docker logs -f'
    alias dstop='docker stop $(docker ps -q)'
    alias dclean='docker system prune -af'
    alias dexec='docker exec -it'
fi

# Pulumi aliases (if pulumi is installed)
if command -v pulumi &> /dev/null; then
    alias p='pulumi'
    alias pup='pulumi up'
    alias pdown='pulumi destroy'
    alias ppreview='pulumi preview'
    alias pstack='pulumi stack'
    alias pref='pulumi refresh'
    
    # Advanced Pulumi helpers
    purn() {
        if [ -z "$1" ]; then
            echo "Usage: purn <resource-name>"
            return 1
        fi
        pulumi stack export | jq -r ".deployment.resources[] | select(.urn | contains(\"$1\")) | .urn"
    }
    
    plist() {
        pulumi stack export | jq -r '.deployment.resources[].urn'
    }
    
    pprotected() {
        pulumi stack export | jq -r '.deployment.resources[] | select(.protect == true) | .urn'
    }
    
    pdelete() {
        if [ -z "$1" ]; then
            echo "Usage: pdelete <urn>"
            return 1
        fi
        pulumi state delete "$1"
    }
    
    pfind() {
        if [ -z "$1" ]; then
            echo "Usage: pfind <search-term>"
            return 1
        fi
        pulumi stack export | jq -r ".deployment.resources[] | select(.urn | contains(\"$1\"))"
    }
    
    pstatus() {
        pulumi stack --show-urns
    }
fi

# Terraform aliases (if terraform is installed)
if command -v terraform &> /dev/null; then
    alias tf='terraform'
    alias tfa='terraform apply'
    alias tfp='terraform plan'
    alias tfd='terraform destroy'
    alias tfi='terraform init'
    alias tfv='terraform validate'
    alias tff='terraform fmt'
fi

# Node.js/npm aliases (if npm is installed)
if command -v npm &> /dev/null; then
    alias nr='npm run'
    alias ni='npm install'
    alias nrd='npm run dev'
    alias nrb='npm run build'
    alias nrs='npm run start'
    alias nrt='npm run test'
fi

# Python aliases
if command -v python3 &> /dev/null; then
    alias py='python3'
    alias pip='pip3'
    alias venv='python3 -m venv'
    alias activate='source venv/bin/activate'
fi

# System utilities
alias myip='curl -s ifconfig.me'
alias ports='netstat -tuln'
alias meminfo='free -h'
alias cpuinfo='lscpu'

# Disk usage helpers
alias dus='du -sh * | sort -h'
alias dfs='df -h'

# Process helpers
alias psg='ps aux | grep -v grep | grep -i -e VSZ -e'
alias topcpu='ps aux --sort=-%cpu | head -10'
alias topmem='ps aux --sort=-%mem | head -10'

# Safety aliases (ask before overwriting)
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'

# Colorized output (if available)
if command -v gls &> /dev/null; then
    # macOS with GNU coreutils
    alias ls='gls --color=auto'
fi

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
fi
