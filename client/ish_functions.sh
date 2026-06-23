# ==========================================
# iSH Cold Storage Node - Client Functions
# Source this file in your ~/.bashrc
# ==========================================

# 1. Load the environment variables
ISH_ENV_FILE="$HOME/.ish_node.env"

if [ -f "$ISH_ENV_FILE" ]; then
    source "$ISH_ENV_FILE"
else
    echo "Warning: iSH configuration file not found at $ISH_ENV_FILE"
    echo "Please create it using the .env.example template."
fi

# 2. Build the base URL dynamically
# Defaults if not set in .env
ISH_NODE_IP="${ISH_NODE_IP:-127.0.0.1}"
ISH_NODE_PORT="${ISH_NODE_PORT:-8000}"
export ISH_BASE_URL="http://${ISH_NODE_IP}:${ISH_NODE_PORT}"

# ==========================================
# Commands
# ==========================================

# Upload a file to the iPhone
ish-push() {
    local filename="$1"
    if [ -z "$filename" ]; then
        echo "Usage: ish-push <filename>"
        return 1
    fi
    if [ ! -f "$filename" ]; then
        echo "Error: File '$filename' not found."
        return 1
    fi
    echo "Pushing $filename to Cold Storage (${ISH_NODE_IP})..."
    curl --progress-bar -T "$filename" "${ISH_BASE_URL}/$(basename "$filename")"
}

# Download a file from the iPhone
ish-pull() {
    local filename="$1"
    if [ -z "$filename" ]; then
        echo "Usage: ish-pull <filename>"
        return 1
    fi
    echo "Pulling $filename from Cold Storage (${ISH_NODE_IP})..."
    curl -# -O "${ISH_BASE_URL}/$filename"
}

# List files currently on the iPhone
ish-ls() {
    echo "Files in Cold Storage at ${ISH_NODE_IP}:"
    curl -s "${ISH_BASE_URL}/" | grep -o 'href="[^"]*"' | cut -d'"' -f2 | grep -v '^/$'
}

# Advanced: Debug upload if connections are failing
ish-push-debug() {
    local filename="$1"
    if [ -z "$filename" ] || [ ! -f "$filename" ]; then
        echo "Usage: ish-push-debug <filename>"
        return 1
    fi
    curl -v --progress-bar -T "$filename" "${ISH_BASE_URL}/$(basename "$filename")"
}
