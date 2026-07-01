# Lab 04: Infrastructure as Code with Terraform

**Mentor:** Jhante Charles · **Difficulty:** Intermediate · **Time:** 45 minutes

## Overview

This lab replaces manual portal clicks with a single Terraform configuration file. One `main.tf` describes a Resource Group, Virtual Network, and Subnet — Terraform reads it and builds all three with four commands (`init`, `plan`, `apply`, `destroy`).

The second half of the lab adds a Network Security Group to the already-running environment, which is the real point of the exercise: Terraform compares the updated config against its state file and only builds the new piece, without touching anything that already exists.

## Architecture

```
rg-lab04-tf-javen (East US)
└── vnet-terraform (10.0.0.0/16)
    └── snet-backend (10.0.1.0/24)

nsg-web  → created in Phase 5, NOT associated to the subnet or a NIC
```

Build order (Resource Group → VNet → Subnet) wasn't specified anywhere in the config manually. Terraform resolved it automatically — see **Key Concepts** below.

![Architecture Diagram](diagrams/architecture-color.svg)

## Resources Deployed

| Resource | Name | Notes |
|---|---|---|
| Resource Group | `rg-lab04-tf-javen` | Container for everything below |
| Virtual Network | `vnet-terraform` | Address space `10.0.0.0/16` |
| Subnet | `snet-backend` | `10.0.1.0/24`, carved from the VNet |
| Network Security Group | `nsg-web` | Added in Phase 5; zero custom rules; not attached |

## Key Concepts

**Declarative, not imperative.** The portal makes you specify HOW to build something, one click at a time. Terraform config says WHAT you want, and it figures out the steps. That matters past 3 resources — codifying the desired state means the same file produces the same result every time, instead of depending on a human repeating the same sequence of clicks correctly.

**The state file is Terraform's memory.** `terraform.tfstate` is the record of every resource Terraform has created — IDs, config, relationships. Every `plan` or `apply` reads it to know what already exists. Delete it manually and Terraform doesn't get smarter, it gets amnesia: the resources are still sitting in Azure, but Terraform's record of them is gone. The next `apply` thinks it's starting from zero, and tries to recreate things that already exist (name collisions, or worse, duplicate resources you're now paying for twice).

**References build the dependency graph.** The subnet block doesn't retype `"rg-lab04-tf-javen"` as a string — it references `azurerm_resource_group.rg.name`. That reference is how Terraform knows the subnet depends on the resource group, and it uses that graph to decide build order automatically (RG → VNet → Subnet). No reference, no edge in the graph, no guaranteed order.

**Plan isolates the diff.** Adding the NSG in Phase 5 and running `terraform plan` returned `1 to add, 0 to change, 0 to destroy` — not 4. Terraform diffed the updated config against the state file, saw the RG/VNet/Subnet already matched, and flagged only the new resource. In a 3-resource lab that's a nice trick; in a production environment with hundreds of resources, it's the entire reason `plan` exists — you want to see exactly what's about to change before it does.

## Security Consideration

`nsg-web` was deployed with zero custom rules, and it was never associated to the subnet or a NIC — so as built, it enforces nothing.

Worth knowing: Azure NSGs ship with default rules even when empty — deny all inbound from the internet, but **allow all inbound from within the same VNet**, plus allow all outbound. So this isn't "wide open to the internet" by default. The actual risk is subtler and more common in real environments: a false sense of security ("I created a security resource, so I'm covered") when nothing was actually wired up, and even once attached, the default allow-all-within-VNet behavior means lateral movement between resources is wide open until someone writes explicit, tier-specific rules.

In a real environment, that's where least privilege comes in — a web subnet should only reach a backend subnet on the specific port it needs, nothing else, by default-deny. This is the kind of gap that's invisible in a portal screenshot (the NSG *exists*) and only shows up in an actual access review or pentest. Same root cause shows up in `terraform destroy` vs. deleting through the portal: delete via the portal and the state file still thinks the resource exists, so the next `plan` errors out trying to reconcile reality against a stale record. Keeping config, state, and the live environment in sync is basic hygiene that gets skipped constantly at scale — and even though Azure owns the underlying network fabric, everything inside this NSG/VNet layer is squarely the customer's side of the shared responsibility model.

## Naming Conventions

| Resource | Pattern | This Lab |
|---|---|---|
| Resource Group | `rg-lab04-tf-[yourname]` | `rg-lab04-tf-javen` |
| Virtual Network | `vnet-terraform` | `vnet-terraform` |
| Subnet | `snet-backend` | `snet-backend` |
| NSG | `nsg-web` | `nsg-web` |
| Region | — | `East US` |

## Clean Up

```
terraform destroy
```

Type the full word `yes` when prompted. Confirm in the Azure portal that `rg-lab04-tf-javen` no longer appears under Resource Groups.

Always destroy through Terraform, never by deleting the resource group manually in the portal — see the Security Consideration above for why that desyncs the state file.

## LinkedIn Posts

| # | Post | Suggested Date |
|---|---|---|
| 1 | Video Walkthrough + Key Definitions | Tue, June 30 |
| 2 | GitHub Repo | Wed, July 1 |
| 3 | One Thing I Learned | Thu, July 2 |
| 4 | What I'd Do Differently | Fri, July 3 |

Full post copy in [`linkedin-posts.md`](linkedin-posts.md).

GitHub repo: not yet pushed — link to be added here once live.

---

**Cloud Lab Series · Lab 04 · Infrastructure as Code with Terraform**

Connect with me on [LinkedIn](https://www.linkedin.com/in/javen-m-732a1115a/)
