# install-script Specification

## Purpose

TBD - created by archiving change add-install-script. Update Purpose after archive.

## Requirements

### Requirement: Local Installation

The installation script SHALL support copying configuration files from the local repository to the target project.

#### Scenario: Local installation of all configurations

**Given** the user is in the ai-dev-dotfiles repository directory  
**When** the user executes `./install.sh --all --target /path/to/project`  
**Then** all Claude Code and Cursor configuration files are copied to the target project  
**And** installation success statistics are displayed

#### Scenario: Local installation of selective configurations

**Given** the user is in the ai-dev-dotfiles repository directory  
**When** the user executes `./install.sh --claude-agents --cursor-rules --target /path/to/project`  
**Then** only Claude agents and Cursor rules are copied to the target project  
**And** other configuration types are not installed

---

### Requirement: Remote Installation

The installation script SHALL support installing configurations from a remote repository via `curl | bash`.

#### Scenario: Remote installation of all configurations

**Given** the user is in any project directory  
**When** the user executes `curl -fsSL <URL>/install.sh | bash -s -- --all`  
**Then** the script automatically clones the repository to a temporary directory  
**And** all configuration files are copied to the current directory  
**And** the temporary directory is cleaned up

#### Scenario: Remote installation of a specific branch

**Given** the user needs to install a specific version of the configuration  
**When** the user executes `curl -fsSL <URL>/install.sh | bash -s -- --all --branch v1.0.0`  
**Then** the script clones the repository of the specified branch/tag  
**And** the configuration files of that version are installed

---

### Requirement: Selective Installation

The installation script SHALL support selecting the types of configurations to install via parameters.

#### Scenario: Install Claude Code configurations

**Given** the user only needs Claude Code configurations  
**When** the user executes `./install.sh --claude`  
**Then** Claude agents, skills, commands, and settings are installed  
**And** Cursor configurations are not installed

#### Scenario: Install Cursor configurations

**Given** the user only needs Cursor configurations  
**When** the user executes `./install.sh --cursor`  
**Then** Cursor commands and rules are installed  
**And** Claude Code configurations are not installed

#### Scenario: Install a single configuration type

**Given** the user only needs a specific type of configuration  
**When** the user executes `./install.sh --claude-agents`  
**Then** only files under the `.claude/agents/` directory are installed

---

### Requirement: Conflict Handling

The installation script SHALL detect and handle files with the same name that already exist in the target project.

#### Scenario: Skip existing files by default

**Given** `.claude/agents/code-reviewer.md` already exists in the target project  
**When** the user executes `./install.sh --claude-agents`  
**Then** the existing file is skipped and not overwritten  
**And** a list of skipped files is displayed

#### Scenario: Force overwrite existing files

**Given** `.claude/agents/code-reviewer.md` already exists in the target project  
**When** the user executes `./install.sh --claude-agents --force`  
**Then** the existing file is overwritten  
**And** a list of overwritten files is displayed

---

### Requirement: Preview Mode

The installation script SHALL support a preview mode that shows the actions to be performed without actually executing them.

#### Scenario: Dry-run mode preview

**Given** the user wants to preview the installation operation  
**When** the user executes `./install.sh --all --dry-run`  
**Then** a list of files to be installed is displayed  
**And** a list of files to be skipped is displayed  
**And** no files are actually copied

---

### Requirement: Interactive Installation

The installation script SHALL support interactive selection of the configurations to install.

#### Scenario: Start interactive menu without parameters

**Given** the user executes the script without providing any installation parameters  
**When** the user executes `./install.sh`  
**Then** an interactive selection menu is displayed  
**And** the user can select the types of configurations to install  
**And** the installation is executed after confirmation

#### Scenario: Skip menu in non-interactive mode

**Given** the user executes the script in a CI/CD environment  
**When** the user executes `./install.sh --all --non-interactive`  
**Then** no interactive menu is displayed  
**And** the installation is executed directly

---

### Requirement: Log Output

The installation script SHALL provide clear log output and support different levels of detail.

#### Scenario: Normal log output

**Given** the user executes the installation  
**When** during the installation process  
**Then** colored logs (INFO, SUCCESS, WARN, ERROR) are displayed  
**And** installation statistics (number of installed/skipped/failed files) are displayed after completion

#### Scenario: Silent mode

**Given** the user only cares about error messages  
**When** the user executes `./install.sh --all --quiet`  
**Then** only error and warning messages are displayed  
**And** success messages are not displayed

#### Scenario: Detailed mode

**Given** the user needs debugging information  
**When** the user executes `./install.sh --all --verbose`  
**Then** a detailed execution process is displayed  
**And** including detailed information such as file paths and directory creation

---

### Requirement: Help Information

The installation script SHALL provide complete help information.

#### Scenario: Show help

**Given** the user needs to understand script usage  
**When** the user executes `./install.sh --help`  
**Then** complete parameter descriptions are displayed  
**And** usage examples are displayed

#### Scenario: Show version

**Given** the user needs to confirm the script version  
**When** the user executes `./install.sh --version`  
**Then** the script version number is displayed

---

### Requirement: Error Handling

The installation script SHALL handle error conditions gracefully.

#### Scenario: Missing dependency

**Given** git is not installed on the system  
**When** the user executes a remote installation  
**Then** a clear error message is displayed indicating that git needs to be installed  
**And** the script exits with a non-zero exit code

#### Scenario: Target directory does not exist

**Given** the user specifies a non-existent target directory  
**When** the user executes `./install.sh --all --target /nonexistent/path`  
**Then** an error message is displayed indicating that the target directory does not exist  
**And** the script exits with a non-zero exit code

#### Scenario: Network error

**Given** the network connection fails  
**When** the user executes a remote installation  
**Then** a network error message is displayed  
**And** the script exits with a non-zero exit code

#### Scenario: Partial file installation failure

**Given** some files fail to install (e.g., due to permissions)  
**When** an error occurs during installation  
**Then** other files continue to be installed  
**And** a list of failed files is reported at the end  
**And** the script exits with a non-zero exit code

---
