# Runbook - DevOps Lab

## Goal
One-command experience:
- `.\make.ps1 up`
- `.\make.ps1 test`
- `.\make.ps1 destroy`

## Requirements (Windows)
- Windows 11 Pro
- Docker Desktop (WSL2 backend)
- Git
- WSL2 + Ubuntu (recommended)
- (later) kubectl, kind/k3d, terraform

## Troubleshooting
- If Docker is not running: start Docker Desktop
- If WSL issues: `wsl --shutdown` then reopen Docker Desktop