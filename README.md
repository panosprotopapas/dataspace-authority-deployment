<!-- Centered logo at 50% width -->
<p align="center">
    <img src="./datacore.jpg" width="50%" alt="Datacore Logo">
</p>

# 🏛️ Deploy DataCore Authority Components

Welcome to the DataCore Authority deployment guide! This document will walk you through setting up the core administrative components for your DataCore Data Space deployment.

## 📋 Prerequisites

Before you begin, ensure you have:

-   Docker and Docker Compose installed
-   Administrative access to the server infrastructure
-   Ansible installed for automated participant setup
-   A publicly accessible domain for the authority services

## 🛠️ Deployment Steps

### Step 1: Initial Setup

🔧 **Run the setup script** to configure your authority deployment:

```bash
./setup-deployment.sh
```

During this process, you'll need to provide an "admin" participant-id (connector-id) for administrative access.

### Step 2: Configure Public Routes

🌐 **Set up reverse proxy configuration** for the core services:

-   DAPS (Data & Service Provider)
-   Logging House Server
-   Vocabulary Hub

Consult the generated `nginx.conf` file for an example Nginx configuration to achieve proper routing.

### Step 3: Prepare Persistent Storage

💾 **Create Docker volumes** for the vocabulary hub to ensure persistent data:

```bash
docker volume create sth-app-data
docker volume create sth-db-data
```

This ensures your vocabulary hub settings will persist across container restarts.

### Step 4: Initial Container Startup

🐳 **Launch the authority services**:

```bash
docker compose up -d
```

> ⚠️ **Note:** It's normal for the logging-house-server and oauth2proxy containers to fail during initial startup. They will stabilize after participant configuration.

### Step 5: Initialize Vocabulary Hub

📚 **Once the vocabulary hub is running**, initialize it with:

```bash
docker compose run --rm installer
```

### Step 6: Configure Participants

👥 **Set up DAPS and participant connectors** using the Ansible playbook:

```bash
cd ansible-playbooks
ansible-playbook setup-daps-and-new-connectors.yml
```

> 💡 **Important:** If you need admin access to the Logging House Server, ensure you run this playbook for the participant-id you defined as admin in Step 1.

After running this playbook for at least one participant, both containers should stabilize and start properly (allow 1-2 minutes).

### Step 7: Finalize Logging House Server

🏠 **Restart the Logging House Server** for proper initialization:

```bash
docker compose restart logging-house-server
```

### Step 8: Deploy Participant Connectors

🔗 **Using the generated admin participant files** and the participant-deployment repository, deploy your connectors and related components.

Refer to the participant-deployment repository documentation for detailed connector setup instructions.

## 🎯 What's Next?

Once your authority components are deployed, you can:

-   ✅ Manage participant registrations
-   📊 Monitor data space activities through the Logging House Server
-   🔒 Control access through DAPS
-   📖 Manage shared vocabularies and schemas

## 📞 Support

For technical assistance or questions about authority deployment, please contact Inlecom's development team.

---
