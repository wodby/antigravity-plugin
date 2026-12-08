---
name: wodby2-cluster
description: Choose, compare costs, create, size, scale and upgrade a Wodby 2 cluster. Use for hosting and budget questions too, including during migration planning. Covers managed Kubernetes, self-hosted K3s, Wodby Cloud and demo clusters, capacity and upgrades.
---

# Create and operate a cluster

A cluster is where app environments run. Creating or resizing one usually costs money and is slow to undo, so this workflow is mostly about deciding well before acting.

Read [Choose a cluster option](https://wodby.com/docs/2.0/clusters/choose-platform/) with `read_wodby_docs` when the choice is open.

## Choose the kind

| Kind | Runs on | Choose it when |
| --- | --- | --- |
| Managed Kubernetes | The user's cloud account, through a Kubernetes integration | They want resources in their own account and its Kubernetes service |
| K3s | An existing or rented Linux server with dedicated, non-shared CPU | They want to avoid managed Kubernetes costs and can manage the server's lifecycle and network |
| Wodby Cloud | Wodby-managed infrastructure | They want Wodby to create and operate it; requires a paid plan |
| Demo | A temporary Wodby Cloud cluster | They are evaluating Wodby; it is free and deleted after 24 hours, with its apps |

Check what exists first with `list_clusters` and `list_integrations`. An existing cluster with room is usually the answer; do not create a cluster to get around an error on another one.

## Compare costs when budget matters

Compare K3s on an existing or rented dedicated server, Wodby Cloud, and managed Kubernetes in the user's cloud account. Include K3s even when the organization has no Wodby 2 clusters or Kubernetes integrations: it uses the Connect server flow. A connected cloud integration is a convenience, not evidence that its cluster is cheapest. Demo clusters are temporary trials, not production hosting.

Recommend from the application's CPU and memory requests, persistent data and disk headroom, availability needs, and the user's willingness to operate a server. Low traffic alone does not establish a suitable machine size. Read the [K3s requirements](https://wodby.com/docs/2.0/clusters/k3s/) before proposing a server; the installation minimum is not the application's capacity requirement. Offer K3s as a budget candidate when server management and a single K3s server are acceptable; explain that the user manages the OS, networking and recovery from server failure. Worker nodes can add capacity later, but the K3s server still runs Kubernetes and receives all public traffic, so apps are unreachable while it is down. Prefer managed operation when that matters more to the user.

Compare total recurring costs: server or worker nodes, storage, backups, load balancers and other applicable provider fees, plus Wodby platform or Cloud usage. Paid plans include no Wodby Cloud usage, so all of it is additional spending on top of the plan charge. Persistent Wodby Cloud clusters can't be single-node: each one has a load balancer and the scalable cluster fee, even at one node. Do not call a choice cheapest without verified current prices and sizing. When those are unavailable, state which costs are unknown and make a conditional recommendation; do not infer a node's price from a cluster fee or storage rate. Missing prices do not rule out a hosting option.

## Create

1. `prepare_cluster_creation` resolves defaults and returns the questions that are still open. It creates nothing. Answer its questions from the user or from `get_kubernetes_cluster_options` (regions, versions, machine types of an integration) or `get_wodby_cloud_options`; run it again after each answer.
2. Before creating, tell the user what will be created, where, with which machine type and how many nodes, and that it is billed by the cloud provider or by Wodby. Creating a cluster needs their decision on exactly that.
3. Create it with `create_cluster`, `create_wodby_cloud_cluster` or `create_k3s_cluster`, and follow the task with `wait_for_task`. Provisioning takes many minutes.

Sizing: a single-node cluster uses fewer nodes but is not automatically the cheapest hosting option. It cannot be scaled or made highly available later. Production that must survive a node failure needs multiple nodes and a suitable storage and availability design, in different zones where the provider offers them. Size from what the applications request, not from a guess: the sum of their CPU and memory requests has to fit with room for cluster infrastructure and spare capacity.

K3s: `create_k3s_cluster` creates the record and leaves the cluster awaiting its server. The user runs the installation command, shown once on the cluster's page in the dashboard, on the server as root; you cannot run it. The server needs at least 2 dedicated, non-shared CPUs, 2 GB of RAM, 20 GB of disk, a supported Linux on amd64 and outbound access to Wodby. Such a cluster starts as one server; the user can add capacity later by joining worker nodes (see Watch and scale). For a Wodby 1 migration, plan a separate target server; do not suggest installing K3s over the running source.

## Watch and scale

`get_cluster` shows a cluster's state, nodes ready of total, node limits and whether upgrades are pending. `get_cluster_metrics` and `list_cluster_node_metrics` show current use per cluster and per node.

- A service that stays pending usually asks for more than any node has free. Compare the services' requests with node capacity before adding nodes; lowering an inflated request is often the fix.
- `scale_cluster` changes a node pool's minimum and maximum on a managed or Wodby Cloud cluster that is not single-node. More nodes cost more from the moment they exist; fewer nodes move workloads, which restarts them.
- A K3s cluster grows by joining worker nodes, not with `scale_cluster`. `get_k3s_join_command` returns a one-time command that the user runs as root on another server sharing a private network with the K3s server, such as a cloud VPC or a WireGuard or Tailscale network; you cannot run it. Give the command only to the user who asked, as with the installation command. The cluster must be in OK status on current infrastructure. `list_k3s_cluster_nodes` shows each node and the persistent volumes stored on it. `remove_k3s_cluster_node` moves a worker's workloads to other nodes and removes it; a worker that stores persistent volumes is refused unless the user accepts losing their data, and the user then runs the uninstall command on that server. The K3s server cannot be removed, and Wodby never scales or replaces K3s nodes itself. When the join command is refused because the K3s server uses a public address, the user first connects the server to a private network; `list_k3s_server_private_addresses` then shows the private addresses the server has, and `switch_k3s_server_address` moves the server's cluster traffic to one. K3s restarts once, the Kubernetes API pauses for about a minute while apps keep running, and the public IP stays the same. Tell the user before you switch.
- The cluster autoscaler reacts to what workloads request, not to what they use. Raising a maximum does nothing while requests fit on the current nodes.

## Upgrade

A cluster has two things to keep current: the Wodby infrastructure version and the stacks of its infrastructure apps (gateway, monitoring and others). When both are behind, the infrastructure version goes first.

Upgrades change what every application on the cluster runs on. Read [Cluster updates](https://wodby.com/docs/2.0/clusters/updates/) and tell the user what is pending before anything is upgraded. Where the upgrade tools are not available to you, the user starts the upgrade from the cluster's Infrastructure page; clusters with automatic infrastructure upgrades get them on their own, and Wodby Cloud clusters always do.

`get_cluster` shows what is pending: `infraOutdated` with `infraUpgradeTargetVersion` for the infrastructure, `infraAppsOutdated` for its apps. Upgrade the infrastructure with `upgrade_cluster_infra`, wait for its task with `wait_for_task`, then upgrade the apps with `upgrade_cluster_infra_apps` after reading `get_cluster_infra_app_upgrade_changelog` with the user. Both need the cluster in OK status; one that is not is a `wodby2-troubleshoot` job first. Wodby upgrades Wodby Cloud clusters itself, and both tools refuse them.

The Kubernetes version is a separate upgrade. `get_kubernetes_version_upgrade_plan` lists the direct targets (the newest patch of the current minor first, then the next minor), with blockers and warnings; tell the user what it says, then `upgrade_kubernetes_version` with one of its targets. On a managed cluster the provider replaces every worker node, even for a patch: every pod restarts, and a single-node cluster or an app with one replica is unavailable for a few minutes, so tell the user before you upgrade. A single-node managed cluster's new node also gets a new public IP: Wodby moves the technical domains to it, but custom domains with an A record to the old IP stop working until the user updates them. K3s is upgraded in place. The Kubernetes API can be briefly unavailable, and the upgrade cannot be undone. Wodby Cloud and serverless clusters are refused. Automatic Kubernetes upgrades, set with `update_cluster_settings`, are off by default on managed clusters for the same reason; before turning them on, tell the user that each one replaces every node during its time window.

To refresh a managed cluster's worker nodes, use `recycle_cluster_nodes`; workloads move and restart, and new deployments wait until it ends. EKS moves each node group to its latest node image and leaves a group that already runs it in place, so read the task log before saying nodes were replaced. AKS and DigitalOcean replace every node. DigitalOcean runs one node short during each replacement, except on a single-node cluster, which gets a temporary second node first so its workloads move instead of stopping. A single-node managed cluster's new node also gets a new public IP: Wodby moves the technical domains to it, but custom domains with an A record to the old IP stop working until the user updates them. Tell the user before you recycle a single-node cluster. It is refused while application operations are active, and for GKE, OVHcloud, K3s, serverless and Wodby Cloud clusters.

Prefer a quiet hour for production, and check `get_cluster` and the applications' state afterward.

## Report

State the cluster, what was created or changed, the task and its result, the cluster's state now, and what it costs or saves where you know. Name anything left for the user, such as the K3s installation command.
