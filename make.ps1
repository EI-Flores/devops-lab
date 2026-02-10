param(
  [Parameter(Position=0)]
  [string]$Task = "help"
)

$ErrorActionPreference = "Stop"

$ComposeFile = ".\docker\compose.platform.yml"

function Say($msg) { Write-Host "==> $msg" }

function CmdExists($cmd) {
  $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue)
}

function AssertFile($path) {
  if (-not (Test-Path $path)) { throw "Required file not found: $path" }
}

function Compose {
  param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ComposeArgs
  )

  AssertFile $ComposeFile

  & docker compose -f $ComposeFile @ComposeArgs

  if ($LASTEXITCODE -ne 0) {
    throw "docker compose failed with exit code $LASTEXITCODE"
  }
}

function TaskPassword {
  Say "Jenkins initial admin password:"
  docker exec -it devops-jenkins cat /var/jenkins_home/secrets/initialAdminPassword
}



function TaskHelp {
@"
DevOps Lab - Tasks
  .\make.ps1 doctor       Checks local prerequisites
  .\make.ps1 up           Bring platform up (Jenkins + Registry)
  .\make.ps1 status       Show containers status
  .\make.ps1 logs         Tail logs (all)
  .\make.ps1 logs-jenkins Tail Jenkins logs
  .\make.ps1 destroy      Stop platform (keeps volumes)
  .\make.ps1 nuke         Remove platform + volumes (DELETES Jenkins data)

"@ | Write-Host
}


function TaskDoctor {
  Say "Checking prerequisites..."

  if (-not (CmdExists "git")) { throw "Git not found. Install Git for Windows." }
  Say ("git: " + (git --version))

  if (-not (CmdExists "docker")) { throw "Docker CLI not found. Install Docker Desktop." }
  Say ("docker: " + (docker --version))

  # Docker daemon reachable?
  try {
    docker info | Out-Null
    Say "Docker daemon: OK"
  } catch {
    throw "Docker daemon not reachable. Start Docker Desktop."
  }

  # Compose plugin check
  try {
    docker compose version | Out-Null
    Say "docker compose: OK"
  } catch {
    throw "docker compose not available. Update Docker Desktop."
  }

  if (CmdExists "wsl") {
    Say "wsl: available"
  } else {
    Say "wsl: not found (recommended, but not mandatory yet)"
  }

  AssertFile $ComposeFile
  Say "Doctor check: OK"
}

function TaskUp {
  Say "Bringing platform up (Jenkins + Registry)..."
  Compose up -d
  Say "Done."
  Say "Jenkins: http://localhost:8080"
  Say "Registry: http://localhost:5000/v2/_catalog"
}

function TaskStatus {
  Say "Platform status:"
  Compose ps
}

function TaskLogs {
  Say "Tailing logs (Ctrl+C to stop)..."
  Compose logs -f --tail=200
}

function TaskLogsJenkins {
  Say "Tailing Jenkins logs (Ctrl+C to stop)..."
  Compose logs -f --tail=200 jenkins
}

function TaskDestroy {
  Say "Stopping platform (keeping volumes)..."
  Compose down
  Say "Done."
}

function TaskNuke {
  Say "NUKE: removing platform + volumes (THIS DELETES JENKINS DATA)..."
  Compose down -v
  Say "Done."
}



switch ($Task) {
  "help"         { TaskHelp }
  "doctor"       { TaskDoctor }
  "up"           { TaskUp }
  "status"       { TaskStatus }
  "logs"         { TaskLogs }
  "logs-jenkins" { TaskLogsJenkins }
  "destroy"      { TaskDestroy }
  "nuke"         { TaskNuke }
  "password"     { TaskPassword }
  default        { throw "Unknown task: $Task. Use: .\make.ps1 help" }
}

