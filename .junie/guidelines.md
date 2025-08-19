# Development Guidelines for Ansible VPS Deployment

This document provides guidelines and instructions for developing and maintaining the Ansible playbook for VPS deployment.

## Build/Configuration Instructions

### Prerequisites

- Ansible (version 2.9 or higher recommended)
- SSH access to the target server
- Proper SSH key configuration

### Initial Setup

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd ansible-example
   ```

2. Configure your inventory:
   - Update the `inventory/manual.yaml` file with your server details
   - Create or update host variables in `host_vars/<your-hostname>.yaml`

3. Configure vault for sensitive information:
   - Create a vault file based on `group_vars/sample-vault.yaml`
   - Encrypt your vault file:
     ```bash
     ansible-vault encrypt group_vars/your-vault.yaml
     ```

### Running Playbooks

1. Basic server setup:
   ```bash
   ansible-playbook -i inventory smart.yaml --limit your-server-hostname
   ```

2. Run specific tags:
   ```bash
   ansible-playbook -i inventory smart.yaml --tags web,database --limit your-server-hostname
   ```

3. Run with vault:
   ```bash
   ansible-playbook -i inventory smart.yaml --ask-vault-pass
   ```

## Testing Information

### Testing Approach

This project uses several testing methods:

1. **Syntax checking**: Validate playbook syntax before execution
2. **Check mode**: Run playbooks in check mode to see what would change
3. **Targeted testing**: Test specific roles or tasks

### Running Tests

#### Syntax Check

```bash
ansible-playbook -i inventory smart.yaml --syntax-check
```

#### Check Mode (Dry Run)

```bash
ansible-playbook -i inventory smart.yaml --check
```

#### Testing Specific Roles

```bash
ansible-playbook -i inventory smart.yaml --tags database --check
```

### Example Test Playbook

Below is a simple test playbook that can be used as a template for creating new tests:

```yaml
---
- name: Test playbook
  hosts: localhost
  connection: local
  gather_facts: no
  
  tasks:
    - name: Test task - Echo a message
      debug:
        msg: "This is a test task"
        
    - name: Test task - Check if directory exists
      stat:
        path: /path/to/check
      register: dir_check
      
    - name: Show result
      debug:
        msg: "The directory {{ 'exists' if dir_check.stat.exists else 'does not exist' }}"
```

Run this test with:

```bash
ansible-playbook test-playbook.yaml --check
```

### Adding New Tests

1. Create a new YAML file with your test tasks
2. Use the `hosts: localhost` and `connection: local` for local testing
3. Include tasks that verify the expected behavior
4. Run the test in check mode first to ensure it works as expected

## Code Style and Development Guidelines

### Project Structure

- **group_vars/**: Contains variables that apply to groups of hosts
- **host_vars/**: Contains variables specific to individual hosts
- **inventory/**: Contains inventory files defining hosts and groups
- **roles/**: Contains role definitions with tasks, handlers, templates, etc.

### Role Organization

Roles follow a standard structure:

- **tasks/**: Contains the main list of tasks to be executed
- **handlers/**: Contains handlers that can be notified by tasks
- **templates/**: Contains templates that can be deployed via the template module
- **defaults/**: Contains default variables for the role
- **files/**: Contains files that can be deployed via the copy module

### Coding Standards

1. **Indentation**: Use 2 spaces for indentation
2. **Variable Naming**:
   - Use snake_case for variable names
   - Prefix role-specific variables with the role name (e.g., `smart_nginx_*`)
3. **Task Naming**: Always include a descriptive name for tasks
4. **Tags**: Use tags to organize tasks for selective execution
5. **Conditionals**: Use when clauses for conditional execution
6. **Handlers**: Use handlers for actions that need to be run only when a change is made

### Best Practices

1. **Modularity**: Break down complex tasks into smaller, reusable components
2. **Idempotence**: Ensure tasks can be run multiple times without causing errors
3. **Security**: Use vault for sensitive information
4. **Documentation**: Document variables, tasks, and roles
5. **Version Control**: Use meaningful commit messages and branch names

### Debugging Tips

1. Use the `--verbose` flag for more detailed output:
   ```bash
   ansible-playbook -i inventory smart.yaml --verbose
   ```

2. Use the `debug` module to print variables:
   ```yaml
   - name: Debug variable
     debug:
       var: my_variable
   ```

3. Use the `register` keyword to capture task output for debugging:
   ```yaml
   - name: Run command
     command: some_command
     register: command_result
     
   - name: Show command result
     debug:
       var: command_result
   ```