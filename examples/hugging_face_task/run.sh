#!/bin/bash
#
# Run a task from a HuggingFace task dataset.
# Set HF_DATASET to the dataset repo id first.
#
# Usage:
#   cd examples/hugging_face_task
#   ./run.sh                    # Run default task (Investment Banking)
#   ./run.sh 42                 # Run task at index 42
#   ./run.sh task_abc123        # Run task by ID
#
# Prerequisites:
#   - Docker running
#   - LLM API key set in agents/.env
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

export EXAMPLE_DIR="$SCRIPT_DIR"
export ENVIRONMENT_DIR="$REPO_DIR/environment"
export AGENTS_DIR="$REPO_DIR/agents"
export GRADING_DIR="$REPO_DIR/grading"
# Give each concurrent run its own ENV_PORT (also selects its compose project)
export ENV_URL="${ENV_URL:-http://localhost:${ENV_PORT:-8080}}"

echo "============================================================"
echo "HUGGING FACE TASK"
echo "============================================================"
echo "Example dir:     $EXAMPLE_DIR"
echo "Repo dir: $REPO_DIR"
echo "============================================================"

# Install agent dependencies
echo "Installing agent dependencies..."
cd "$AGENTS_DIR"
uv sync --locked

# huggingface_hub is already available via the locked agents environment

# Install grading dependencies
echo "Installing grading dependencies..."
cd "$GRADING_DIR"
uv sync --locked

# Run main.py with any arguments passed to this script
cd "$AGENTS_DIR" && uv run python "$EXAMPLE_DIR/main.py" "$@"
