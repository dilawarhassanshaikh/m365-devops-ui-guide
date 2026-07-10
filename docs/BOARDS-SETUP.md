# Boards Setup — "Change Request" Work Item (UI-only, no process XML)

Azure DevOps lets you customize a process and its work item types entirely
through settings screens if your organization uses the **Inherited process**
model (default for new orgs). No XML editing required.

## 1. Create an inherited process (if not already using one)
1. **Organization Settings → Boards → Process**.
2. Find the process your project uses (e.g., **Basic**, **Agile**, **Scrum**).
   If it says "System process," click **... → Create inherited process**,
   name it e.g. `M365ChangeControl`, base it on **Basic**.
3. Go to **Project Settings → Project configuration → General** and switch
   your project to the new inherited process if it isn't already
   (Organization Settings → Boards → Process → your inherited process →
   **Projects** tab → **Add project**).

## 2. Add the "Change Request" work item type
1. **Organization Settings → Boards → Process → [your inherited process]**.
2. Click **+ New work item type** → name it `Change Request`, pick an icon
   (e.g., a shield or gear).
3. Click into the new type → **Layout** tab → **+ New field** (or reuse
   existing fields) and add:
   - `Tenant` — dropdown field, values: `Staging`, `Production`
   - `What's changing` — multi-line text field
   - `Why` — multi-line text field
   - `Related DSC resource` — dropdown, values: `AADConditionalAccessPolicy`,
     `SPOTenantSettings`, `TeamsGuestMeetingConfiguration`
4. **States** tab → customize the workflow states to match the README flow:
   `New → Pending Review → Staging Validated → Pending Approval → Deployed`
   (drag to reorder, click **+ Add state** for each).

## 3. Confirm the Development-tab PR linking works
Work items in Azure DevOps automatically show a **Development** panel where
you can click **+ Add link → Existing item → Pull Request** and search for
the PR by branch name — this is built in, nothing to configure.

## 4. (Optional) Add a Boards query for visibility
1. **Boards → Queries → New query**.
2. Filter: Work Item Type = `Change Request`, State ≠ `Deployed`.
3. Save as **Open Change Requests** and pin it to your team's Boards
   dashboard so approvers see pending items without hunting for them.
