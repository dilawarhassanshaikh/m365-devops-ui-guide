# Setup Guide — One-Time Provisioning (All Portal Clicks)

Do this once before onboarding admins to the click-flow in the root README.

## 1. Azure DevOps org + project
1. https://dev.azure.com → **New organization** (free).
2. **New project** → Private visibility.
3. **Project Settings → Repos** — the default repo is created automatically.
   Either upload this repo's files via **Repos → Upload file(s)**, or import
   it via **Repos → Import repository** (paste this GitHub repo's clone URL —
   a UI action, no git CLI).

## 2. Enable Boards' "Change Request" process (see docs/BOARDS-SETUP.md)
Do this before Step 4 of the README so the work item type exists.

## 3. Key Vault (Azure Portal)
1. **Create a resource → Key Vault** → Standard tier.
2. **Access policies** → grant your Azure DevOps service connection's
   identity **Get/List** secret permissions.
3. **Secrets → Generate/Import** → add `SPNClientSecret-Staging` and
   `SPNAppId-Staging`; repeat with `-Production` suffix for the production
   service principal.
4. In Azure DevOps: **Pipelines → Library → + Variable group** → name it
   `m365dsc-secrets-staging` → toggle **Link secrets from an Azure key vault**
   → select your vault → add both secrets. Repeat for `-production`.
   (This variable group is what you'll select inside the Classic Editor's
   **Azure Key Vault** task in README Step 5 — no scripting involved.)

## 4. Entra app registrations (one per tenant: staging, production)
1. Entra admin center → **App registrations → New registration**.
2. **API permissions → Add a permission** → check the Graph/SharePoint
   permissions your chosen DSC resources need. For the v1 scope in this repo:
   - `AADConditionalAccessPolicy` → `Policy.ReadWrite.ConditionalAccess`,
     `Policy.Read.All`
   - `SPOTenantSettings` → SharePoint `Sites.FullControl.All` (application)
   - `TeamsGuestMeetingConfiguration` → `TeamworkDevice.Read.All`,
     `TeamsAppInstallation.ReadWriteForUser.All` (confirm current requirements
     against the [Microsoft365DSC permissions guide](https://microsoft365dsc.com/user-guide/get-started/permissions/)
     — the export.microsoft365dsc.com tool also lists exact permissions
     needed per resource during its own consent flow)
3. Click **Grant admin consent for [tenant]** — a button, not a script.
4. **Certificates & secrets → New client secret** → copy the value straight
   into Key Vault (Step 3) via the portal's **Secrets → Generate/Import**
   form.

## 5. Service connections in Azure DevOps
1. **Project Settings → Service connections → New service connection →
   Azure Resource Manager** → create one named
   `m365dsc-staging-service-connection`, and one named
   `m365dsc-production-service-connection` — the wizard is a guided UI form,
   pick **App registration (automatic)** and follow the prompts.

## 6. Branch policy on `main` (enforces review before merge — UI toggle)
1. **Repos → Branches → main → ⋯ → Branch policies**.
2. Turn on **Require a minimum number of reviewers**.
3. Turn on **Check for linked work items** — this is what enforces that
   every PR is tied to a Change Request work item from README Step 4.
4. Under **Build validation**, add the Classic pipeline's Build stage so it
   must pass before merge is allowed.

## 7. Dry run
Follow the root README end to end with a low-risk report-only Conditional
Access change, confirm it lands correctly in the staging tenant, then
approve to production.
