#!/bin/bash
#
# Run the simple_task example end-to-end.
#
# Usage:
#   cd examples/simple_task
#   ./run.sh
#
# Prerequisites:
#   - Docker running
#   - LLM API key set in agents/.env and grading/.env
#

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

export EXAMPLE_DIR="$SCRIPT_DIR"
export ENVIRONMENT_DIR="$REPO_DIR/environment"
export AGENTS_DIR="$REPO_DIR/agents"
export GRADING_DIR="$REPO_DIR/grading"
# Give each concurrent run its own ENV_PORT (also selects its compose project)
export ENV_URL="${ENV_URL:-http://localhost:${ENV_PORT:-8080}}"

echo "============================================================"
echo "SIMPLE TASK EXAMPLE"
echo "============================================================"
echo "Example dir:     $EXAMPLE_DIR"
echo "Repo dir: $REPO_DIR"
echo "============================================================"

# Install agent dependencies (includes requests)
echo "Installing agent dependencies..."
cd "$AGENTS_DIR"
uv sync --locked

# Install grading dependencies
echo "Installing grading dependencies..."
cd "$GRADING_DIR"
uv sync --locked

# Run the main script using uv from agents dir (which has requests)
cd "$EXAMPLE_DIR"
cd "$AGENTS_DIR" && uv run python "$EXAMPLE_DIR/main.py"
