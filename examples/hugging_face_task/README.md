# Hugging Face Task Example

Run tasks from a HuggingFace task dataset. Set `HF_DATASET` to its repo id. The dataset must hold `tasks_and_rubrics.json`, `world_descriptions.json` and `world_files_zipped/`.

## Quick Start

```bash
cd examples/hugging_face_task

# HuggingFace dataset repo id to load tasks from
export HF_DATASET=<owner>/<dataset>

# Set your LLM provider's API key
export GOOGLE_API_KEY=...      # or
export ANTHROPIC_API_KEY=...   # or
export OPENAI_API_KEY=...

./run.sh 0    # task index or id (or set HF_TASK)
```

The script will:
1. Download task data from HuggingFace
2. Start the environment container
3. Populate the environment with the world snapshot
4. Configure all MCP servers
5. Run the agent
6. Save the final snapshot
7. Run grading and display results

## Running Different Tasks

```bash
# Run task at a specific index
./run.sh 42

# Run task by ID
./run.sh task_abc123

# Or pass it via env var
HF_TASK=42 ./run.sh
```

## Output

Results are saved to `output/<task_id>/`:

| File | Description |
|------|-------------|
| `trajectory.json` | Agent's conversation history and tool calls |
| `final_snapshot.zip` | Final state of the environment |
| `grades.json` | Grading results with scores and rationale |
| `initial_messages.json` | Task prompt (from HuggingFace) |
| `agent_config.json` | Agent configuration used |
| `verifiers.json` | Grading criteria (from HuggingFace rubric) |

## How It Works

Unlike `simple_task` which uses static pre-defined files, this example dynamically fetches everything from HuggingFace:

```
┌─────────────────────┐
│   HuggingFace       │
│   $HF_DATASET       │
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐    ┌─────────────────────┐    ┌─────────────────────┐
│  1. Download Task   │───▶│  2. Run Agent       │───▶│  3. Grade Results   │
│  - Task prompt      │    │  - All MCP servers  │    │  - Compare snapshots│
│  - World snapshot   │    │  - Execute task     │    │  - Evaluate rubric  │
│  - Rubric criteria  │    │  - Save trajectory  │    │  - Calculate score  │
└─────────────────────┘    └─────────────────────┘    └─────────────────────┘
```

## Configuration

### Changing the Model

Edit `orchestrator_config.json`:

```json
{
  "model": "anthropic/claude-sonnet-4-20250514"
}
```

### Using Fewer MCP Servers

The default `mcp_config_all_servers.json` starts all 9 servers. For faster startup, you can create a custom config with only the servers your task needs. Check the world description in the HuggingFace dataset to see which apps are required.

## Available MCP Servers

| Server | Description |
|--------|-------------|
| `calendar_server` | Calendar and scheduling |
| `chat_server` | Chat/messaging |
| `code_execution_server` | Python code execution |
| `spreadsheets_server` | Spreadsheets/spreadsheet manipulation |
| `filesystem_server` | File operations |
| `mail_server` | Email |
| `pdfs_server` | PDF reading and manipulation |
| `presentations_server` | Presentations/slides |
| `documents_server` | Documents/document editing |

## Troubleshooting

### Task not found

The dataset contains 480 tasks indexed 0-479. Use `--task-index` for numeric indices or `--task-id` for specific task IDs.

### Environment fails to start

Check Docker is running and ports aren't in use:
```bash
docker ps
lsof -i :8080
```

### Agent timeout

For complex tasks, the agent may need more steps. Modify `max_steps` in `main.py`:
```python
agent_config = {
    "agent_config_values": {"timeout": 3600, "max_steps": 100},  # Increase from 50
    ...
}
```
