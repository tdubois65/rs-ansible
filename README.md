# Forgerock DS & IDM Installation Using Ansible

This repository contains Ansible roles for the automated installation of Forgerock's Directory Services (DS) and Identity Management (IDM). It is configured to use DS as the external repository for IDM.

## System Requirements

### Target Systems
- Rocky Linux 9.2

### Ansible Controller System

- CentOS 7
- Git 1.8.3.1
- Python 2.7.5
- Ansible 2.9.27
- Network access to Github Enterprise
- Proper name resolution to target systems
- Ability to sudo locally and remote
- Full ownership of a locally mounted software staging directory or mount point (typically /opt/forgerock).

## SSH and privileged access

For Ansible to work programmatically, it requires passwordless SSH access and privilege escalation, under the loginid of the person running the playbooks.

1. [Add an SSH Key to your GitHub account](https://help.github.com/en/articles/adding-a-new-ssh-key-to-your-github-account)
1. Ensure that SSH access is configured correctly for the Ansible controller to connect to all target systems.
1. The user running the Ansible playbook or command should have sudo privileges.
1. For integration to PWD Safe, you must be able to authenticate with the Rackspace Cloud Identity Internal instance at https://identity-internal.api.rackspacecloud.com/v2.0/tokens/ (Ref: https://passwordsafe.corp.rackspace.com/docs/v1)

Additionally:
1. 'rsync' commands executed through Ansible's synchronize module fail because sudo requires a TTY, which conflicts with rsync's lack of a TTY. To overcome this, we adjust the system's rules to allow rsync to use enhanced privileges without the need for a password, temporarily.
1. /tmp is mounted with noexec, so ansible must be configured to use an alternate remote_tmp and local_tmp. This is set in ansible.cfg and requires manual creation of a shared temporary directory (/opt/forgerock/tmp) on every target host, so that Ansible will function under different user id's. See ./fix_ans_tmp.sh or execute the following on each target:
```
sudo mkdir -p /opt/forgerock/tmp
sudo chown frock:lnx-cloud-cidm-admins /opt/forgerock/tmp
sudo chmod 770 /opt/forgerock/tmp
```

## Installing Ansible

Ansible is pre-installed and managed by the Linux team.

## Project Setup

1. Clone this repository to your home directory on the ansible controller:

    ```bash
    git clone <url>/rs-ansible.git
    ```

2. Navigate into the project directory:

    ```bash
    cd rs-ansible
    ```

3. Set your host aliases to properly resolve their IP addresses to DNS names. Either manually update your /etc/hosts for proper name resolution or, you can partially automate this with the steps contained in these playbooks.

    Optional: Update the 

    ```bash
    vi playbooks/update_local_hosts.yaml
    vi playbooks/test_inventory.yaml
    ```

4. Ensure that your target systems are available to connect to via ssh and that they are correctly configured in your Ansible inventory file.

    ```bash
    vi inventory/all.yaml
    ansible -i inventory -m ping [-u your-username] [target-environment-name] [--private-key=~/.ssh/RSA-private-key.key|.pem]
    ```

## Usage

1. Modify the `inventory/group_vars/` files with your desired configuration parameters and review `roles/<role name>/defaults/main.yaml` files.

2. When applicable (i.e. tasks are not already performed manually), run these Ansible playbooks to automate some setup; run checks on host inventory (**ALWAYS review before running**):

    Review the tasks and customize to your environment. This affects your ansible controller so that it can connect to your target systems by updating the IP addresses and assigning necessary host aliases.

    ```bash
    ansible-playbook -i inventory playbooks/update_local_hosts.yaml 
    ```

    Review the playbook before running. This contains a step to update /etc/hosts on the target systems in addition to other steps you may wish to customize.

    ```bash
    ansible-playbook -i inventory playbooks/test_inventory.yaml --limit [environment or host group]
    ```

    Review the playbook before running. This creates firewall rules to open up ports that are specific to Rocky9 and the Forgerock products being installed, per environment.
    ```bash
    ansible-playbook -i inventory playbooks/firewalld.yaml 
    ```


3. These playbooks will install and configure Forgerock DS and IDM on the target systems defined in your inventory file. DS is set as the external repository for IDM, referenced as ds-idmrepo to differentiate it from the DS identity store. 

    The playbooks used for installation gather all customizations, which are source-controlled using Git, therefore the URL's to Github Enterprise must be set in your shell's environment prior to execution. You must have acquired access (See SSH and privileged access, above) to Github Enterprise. As an example, you would set the following pointers to GH in your shell startup profile and source it (e.g. ~/.bashrc):

 ### STAGING
```bash
$ export DS_GIT_REPO_URL=git@github.rackspace.com:dan6117/fr-ds.git
$ export DS_CUSTOM_GIT_REPO_URL=git@github.rackspace.com:dan6117/ds-custom.git
$ export IDM_BASE_GIT_REPO_URL=git@github.rackspace.com:dan6117/idm-base.git
$ export IDM_PROJ_GIT_REPO_URL=git@github.rackspace.com:dan6117/idm-project.git
```

```bash
$ ansible-playbook -i inventory playbooks/install-ds-usr.yaml --limit ds_usr_staging
```

```bash
$ ansible-playbook -i inventory playbooks/install-ds-idmrepo.yaml --limit ds_idmrepo_staging
$ ansible-playbook -i inventory playbooks/install-idm.yaml --limit idm_staging
```


## PROD
```bash
$ export DS_GIT_REPO_URL=git@github.rackspace.com:dan6117/fr-ds.git
$ export DS_CUSTOM_GIT_REPO_URL=git@github.rackspace.com:dan6117/ds-custom.git
$ export IDM_BASE_GIT_REPO_URL=git@github.rackspace.com:dan6117/idm-base.git
$ export IDM_PROJ_GIT_REPO_URL=git@github.rackspace.com:dan6117/idm-project.git
```

```bash
$ ansible-playbook -i inventory playbooks/install-ds-usr.yaml --limit ds_usr_prod
```

```bash
$ ansible-playbook -i inventory playbooks/install-ds-idmrepo.yaml --limit ds_idmrepo_prod
$ ansible-playbook -i inventory playbooks/install-idm.yaml --limit idm_prod
```

## Roles

- `install-ds-usr`: This role installs and configures Forgerock DS user store.

- `install-ds-idmrepo`: This role installs and configures Forgerock DS IDM repository.

- `install-idm`: This role installs and configures Forgerock IDM, using DS as the external repository.

- `java`: This role deploys the java jdk and is called from the install playbooks that require it. It is included in playbooks that need it.

- `secrets`: This role collects parameters stored in PWD Safe and sets variables that are used in the execution of tasks. It is included in playbooks that need it.

Each role includes tasks, handlers, and templates needed for the installation and configuration of the respective software package.

## Contributing

Please ensure that your code adheres to existing style guidelines and that your commit messages are clear, concise and meaningful.

# ...

---
## Project directory structure

The __playbooks__ directory is the entry point and most relevant to understanding what actually happens. Each playbook contains the high level tasks of: gathering variables as Ansible facts, satisfying dependencies and installing individual products. Some ancillary playbooks are included to support implementation specific details. 

The __roles__ directory in Ansible contains units of related code, templates, and configurations, organized in a modular structure to encourage ease of reuse across different use cases. This approach provides a generic 'Recipe' for each product, allowing for rapid ramp-up of a working baseline setup with full integration of ForgeRock components. Ansible's inherent readability allows both technical and non-technical stakeholders to understand what actions need to be performed and why, while default variables set for each product promote consistency and standardization across deployments.

```
├── inventory            # All hosts, grouped by environment and product (used to limit the scope of playbook execution)
│   └── group_vars       # Contains variables that correspond to the groups of hosts (also grouped by environment and product)
├── playbooks            # Entry point: Plays that contain all prerequisite work and describe the order of execution
│   ├── install-ds-usr.yaml
│   ├── install-ds-idmrepo.yaml
│   ├── install-idm.yaml
│   ├── install-java.yaml
│   └── test_inventory.yaml
└── roles                 # Installation topics (scenarios), grouped by product or function
    ├── install-ds-usr    # ForgeRock Directory Services items
    │   ├── defaults
    │   └── tasks
    ├── install-idm       # ForgeRock Identity Management related items
    │   ├── add_files
    │   │   ├── bin
    │   │   └── bundle
    │   ├── defaults
    │   └── tasks
    ├── install-ds-idmrepo # Installs IDM's external repository
    │   ├── defaults
    │   └── tasks
    ├── java               # Installs java
    │   ├── defaults
    │   └── tasks
    └── secrets            # Sets Ansible facts based on key name and value pairs stored in Password Safe
        ├── defaults
        └── tasks
```

## Running the installers
Note: The '--limit' argument supplies the environment (host groups defined in ./inventory/group_vars/) variable and is required. The play will fail if not given and provide an error message to that effect.

Execute each playbook in the following order:

Directory Server
```
$ ansible-playbook -i inventory playbooks/install-ds-usr.yaml --limit staging 
```
To run only the system settings, you can use the --tags option:
```
$ ansible-playbook -i inventory playbooks/install-ds-usr.yaml --limit staging --tags system-settings
```
```
Identity Management
```
$ ansible-playbook -i inventory playbooks/install-idm-repo.yaml --limit staging
```
```
$ ansible-playbook -i inventory playbooks/install-idm.yaml --limit staging
```

## Variables

Sensitive configuration items should be stored in a credential manager or otherwise encrypted and vaulted. The function of the secrets role is gather and set facts as role_vars which places them at a higher precedence than other types of variables that are used, such as role defaults or group_vars:

*__roles/secrets__*

This role collects parameters that are stored securely in the Rackspace Password Safe service. It is included as a first step in the installation playbooks for DS and IDM.

## Non-sensitive configuration items should be managed as host vars, group vars, and role defaults. These may be stored in source control (during the development stage, any placeholders will need to be migrated to a secret manager). :

*__Host inventory__*:

inventory/all.yaml

*__Environment specific (Host Group)__*:

inventory/group_vars/<group name>.yaml

*__Role Defaults__*:

roles/<role name>/defaults/main.yaml
