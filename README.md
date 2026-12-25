# Manage M365 Tenant Configuration — Click-Only Admin Guide

This repo is a **guide**, not an app. It walks a Microsoft 365 administrator
through implementing Microsoft's reference architecture —
["Manage Microsoft 365 tenant configuration by using Microsoft365DSC and Azure DevOps"](https://learn.microsoft.com/en-us/azure/architecture/example-scenario/devops/manage-microsoft-365-tenant-configuration-microsoft365dsc-devops) —
**entirely through clicks in Microsoft's own web UIs.** No PowerShell is
hand-written, no YAML is hand-edited, no custom app is built.

Every step below maps to a numbered step in the source article, so you can
cross-reference exactly what's being replaced with a UI click.

| Article does this manually/in code | This guide does it via |
|---|---|
| Admin hand-edits a DSC config file | **Microsoft365DSC Export GUI** generates the baseline; small edits happen in **Azure Repos' web file editor** |
| Admin creates a PR from the CLI/IDE | **Azure Repos web UI** → New pull request button |
| Pipeline defined in YAML | **Azure Pipelines Classic Editor** — drag-and-drop stages/tasks, zero YAML |
| Admin approves in a pipeline notification | **Azure Boards work item** — a "Change Request" form the admin fills out, linked to the pipeline approval |

---

## Prerequisites (one-time setup)

- Azure DevOps organization (free, Basic plan, up to 5 users) — https://dev.azure.com
- Azure subscription for Key Vault. Check the pricing for your region and usage.
- Confirm that your organization and project allow Classic release pipelines. If creation is disabled, the editor in Step 5 may be unavailable.
- Check [parallel job capacity](https://learn.microsoft.com/en-us/azure/devops/pipelines/licensing/concurrent-jobs) before scheduling a run. New organizations may need to request a free grant.
- Global/Conditional Access admin rights on the staging and production M365 tenants

---

## Step 1 — Generate your baseline config with the Export GUI (no code)

This replaces the article's "admin edits a config file" step with a pure
click flow — you never write raw PowerShell syntax, only review it.

1. Go to **https://export.microsoft365dsc.com**.
2. Click **Sign in** and consent with a Global Admin account on the tenant you
   want to baseline (do this against **staging** first).
3. In the resource picker, check only the resources you're managing in v1:
   - `AADConditionalAccessPolicy`
   - `SPOTenantSettings`
   - `TeamsGuestMeetingConfiguration`
4. Click **Generate Export**. The tool connects to your tenant read-only and
   produces a `.ps1` DSC file representing your *current* configuration.
5. Click **Download**.

![Mock screenshot: Export GUI resource picker](docs/assets/step1-export-gui.svg)

This downloaded file is your working baseline — it already has correct
Microsoft365DSC syntax for every resource, so any future edit is a value
change inside an existing block, not new code.

## Step 2 — Import the baseline into Azure Repos (no git CLI)

1. In your Azure DevOps project, go to **Repos**.
2. Click the **⋯** next to the repo name → **Upload file(s)**.
3. Drag in the `.ps1` file you downloaded, into a `dsc/` folder path, commit
   directly to `main` (this is your starting point, not a change yet).

![Mock screenshot: Repos upload file dialog](docs/assets/step2-repos-upload.svg)

## Step 3 — Make a change using the Repos web editor (no local tools)

1. In **Repos → Files**, browse to your `dsc/` file and click it.
2. Click **Edit** (top right) — this opens Azure DevOps's built-in browser
   code editor.
3. Change only the value you need — e.g., inside the
   `AADConditionalAccessPolicy` block, change `State = 'disabled'` to
   `State = 'enabled'`. The surrounding structure was already generated
   correctly in Step 1, so you're editing a value, not writing DSC syntax.
4. Click **Commit** → choose **Create a new branch for this commit** → name
   it e.g. `change/enable-mfa-policy` → **Commit**.
5. Azure DevOps will prompt **Create a pull request** — click it.

![Mock screenshot: Repos web editor and commit dialog](docs/assets/step3-repos-web-editor.svg)

This is the article's steps 1–3, done entirely with clicks.

## Step 4 — Raise a Change Request in Azure Boards (approval trail)

Rather than approving directly off a pipeline notification, use a Boards
work item so there's a readable change record separate from the code diff.

1. Go to **Boards → Work Items → New Work Item → Change Request** (create
   this work item type once — see `docs/BOARDS-SETUP.md`).
2. Fill in the form: *What's changing*, *Why*, *Tenant (staging/production)*,
   and link the **Pull Request** from Step 3 under the **Development** tab
   (Boards UI has a built-in "link to pull request" picker — no typing IDs).
3. Set the work item's **State** to `Pending Review` and assign it to your
   approver.

![Mock screenshot: Boards Change Request work item](docs/assets/step4-boards-change-request.svg)

## Step 5 — Build the pipeline with the Classic Editor (no YAML)

Do this once, up front — after it exists, admins never touch it again, only
click **Run** and **Approve**.

1. Go to **Pipelines → Releases → New pipeline** (Classic Editor, not the
   YAML-based "New pipeline" option).
2. **Start with an Empty job**.
3. Add **Stage 1: Build**
   - Add task: **PowerShell** → Type: *Inline script* → paste in the linked
     `Install-Module Microsoft365DSC` + syntax-check snippet from
     `docs/CLASSIC-PIPELINE-TASKS.md` (copy-paste once, not authored).
4. Add **Stage 2: Compile & Deploy to Staging**
   - Add task: **Azure Key Vault** (built-in task from the Marketplace picker)
     → point it at your Key Vault, select the staging secrets.
   - Add task: **Azure PowerShell** → *Inline script* → the
     `Start-DscConfiguration` snippet from the same doc.
   - Under this stage's **Pre-deployment conditions**, set **Trigger** to
     *After stage* = Build.
5. Add **Stage 3: Deploy to Production**
   - Same two tasks as Stage 2, pointed at production secrets.
   - Under **Pre-deployment conditions → Gates and approvals → Approvals**,
     add the approver(s) — this is the click-based equivalent of the article's
     step 9 approval gate.
6. **Save**. Set the pipeline's trigger: **Continuous deployment trigger** →
   on → filter to the branch created by merged PRs (`main`).

![Mock screenshot: Classic Release pipeline with three stages](docs/assets/step5-classic-pipeline.svg)

## Step 6 — Merge, validate, approve — all in the UI

1. Reviewer opens the PR from the Boards work item's **Development** link →
   reviews the diff → **Approve** → **Complete** (merges into `main`).
2. This triggers the Classic Release pipeline automatically. Watch progress
   under **Pipelines → Releases** — each stage shows a colored status dot.
3. Once **Deploy to Staging** shows green, go back to your **Change Request**
   work item, verify the setting in the staging tenant (Entra/SharePoint
   admin center — visually confirm), and change the work item **State** to
   `Staging Validated`.
4. The **Deploy to Production** stage will show **Pending approval** — the
   approver clicks into the release, clicks **Approve**, optionally adds a
   comment. Deployment to production runs automatically.
5. Update the Change Request work item **State** to `Deployed`.

![Mock screenshot: production approval dialog](docs/assets/step6-approval.svg)

---

## Repo contents

```
README.md                        This guide
dsc/                              Reference DSC files — generated by the Export
                                   GUI (Step 1), not hand-written
  baseline-exports/               Drop your Export GUI output here per tenant
docs/SETUP.md                     One-time provisioning: Key Vault, app registrations,
                                   service connections — all portal UI steps
docs/BOARDS-SETUP.md              How to create the "Change Request" work item
                                   type once (UI steps, no process XML editing)
docs/CLASSIC-PIPELINE-TASKS.md    The 2 copy-paste script snippets referenced in
                                   Step 5 — the only "code" that exists in this
                                   repo, and it's pasted into a UI task field once
docs/assets/                      Mock screenshots embedded above (illustrative
                                   wireframes, not exact captures of the real UI)
```

## Cost

Budget separately for Basic users beyond the free allowance, hosted pipeline capacity and Key Vault operations. Check your organization’s available minutes under **Organization settings → Pipelines → Parallel jobs**.
No custom hosting, no Functions, no Static Web App — there's no app to host.
