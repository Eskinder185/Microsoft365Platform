# Portfolio Website — Microsoft 365 Platform Administration Lab

A static portfolio site that presents the **Microsoft 365 Platform Administration Lab** project for recruiters, hiring managers, and technical interviewers.

**Tech stack:** HTML, CSS, and JavaScript only — no build step required.

---

## What This Website Is

This site summarizes the lab project in a recruiter-friendly format:

- Business problem and solution
- Tools, artifacts, and workflow
- Security and PowerShell automation focus
- Sample findings from script runs
- Resume alignment and interview talking points
- Clear disclaimer that all data is simulated

It links to files in the main GitHub repository (documentation, scripts, reports).

---

## Run Locally

### Option 1 — Open directly

Double-click `index.html` or open it in your browser:

```
m365-platform-administration-lab/website/index.html
```

GitHub repository links will work after you update `REPO_BASE` in `script.js`.

### Option 2 — Local web server (recommended)

Run the server from the **lab root** (not `website/`) so documentation links work locally:

**Python:**

```bash
cd m365-platform-administration-lab
python -m http.server 8080
```

Open **http://localhost:8080/website/**

> If you run the server from `website/` only, "View on GitHub" doc links may not resolve. Use the lab root as shown above.

**Node.js (npx):**

```bash
cd m365-platform-administration-lab
npx serve .
```

Open `http://localhost:3000/website/` (port may vary).

---

## Before Publishing — Create the GitHub Repository

The site links to **https://github.com/Eskinder185/m365-platform-administration-lab**. That repository must exist on GitHub or links will return **404**.

### One-time setup (from the lab folder)

```bash
cd m365-platform-administration-lab
git init
git add .
git commit -m "Add Microsoft 365 Platform Administration Lab portfolio project"
git branch -M main
git remote add origin https://github.com/Eskinder185/m365-platform-administration-lab.git
git push -u origin main
```

1. Create an empty repo on GitHub first: [github.com/new](https://github.com/new)  
   - Name: `m365-platform-administration-lab`  
   - Do **not** add a README (you already have one)
2. Run the commands above.
3. Refresh the site — GitHub links will work.

| Item | Value |
|------|-------|
| GitHub profile | [github.com/Eskinder185](https://github.com/Eskinder185) |
| Repository | `m365-platform-administration-lab` |
| Config in `script.js` | `GITHUB_USER`, `GITHUB_REPO`, `GITHUB_BRANCH` |

---

## Deploy on GitHub Pages

### Method A — Deploy from `/website` folder (recommended)

1. Push the repository to GitHub.
2. Go to **Repository Settings → Pages**.
3. Under **Build and deployment**:
   - **Source:** Deploy from a branch
   - **Branch:** `main` (or your default branch)
   - **Folder:** `/website`
4. Click **Save**.
5. Your site will be available at:
   ```
   https://eskinder185.github.io/m365-platform-administration-lab/
   ```
   *(Enable Pages on the `m365-platform-administration-lab` repo — Settings → Pages → folder `/website`.)*

### Method B — Dedicated `gh-pages` branch

```bash
cd m365-platform-administration-lab/website
git subtree push --prefix website origin gh-pages
```

Then set Pages source to the `gh-pages` branch, root folder.

### Method C — Separate repo for the site only

Copy the `website/` folder into a new repository named `eskinder185.github.io` for a user site at `https://eskinder185.github.io` (you already have [eportfolio](https://eskinder185.github.io/eportfolio) on user Pages).

---

## Deploy on Netlify

1. Sign in at [netlify.com](https://www.netlify.com).
2. Click **Add new site → Import an existing project**.
3. Connect your GitHub repository.
4. Build settings:
   - **Base directory:** `m365-platform-administration-lab/website`
   - **Build command:** *(leave empty)*
   - **Publish directory:** `.` or `/`
5. Deploy.

Or drag-and-drop the `website/` folder into Netlify Drop.

---

## Deploy on Vercel

1. Sign in at [vercel.com](https://vercel.com).
2. **Add New Project** → Import your GitHub repository.
3. Set **Root Directory** to `m365-platform-administration-lab/website`.
4. Framework preset: **Other** (no build command).
5. Deploy.

---

## File Structure

```
website/
├── index.html          # Main portfolio page (all sections)
├── styles.css          # Responsive layout and components
├── script.js           # Navigation, scroll spy, GitHub link config
├── README.md           # This file
└── assets/
    └── favicon.svg     # Site icon
```

---

## Sections on the Site

1. Hero — title, subtitle, summary, action buttons
2. Business Problem
3. Project Solution
4. Tools Used
5. Project Artifacts (cards with GitHub links)
6. Governance Workflow (timeline)
7. Security & Compliance Focus
8. Automation & PowerShell
9. Sample Findings (stats from script run)
10. What I Learned
11. Resume Alignment
12. Interview Explanation
13. Disclaimer

---

## Optional Enhancements

- Add screenshots to `assets/` (terminal output, report tables) and embed in the Findings section
- Add Google Analytics or Plausible after publishing
- Add a custom domain in GitHub Pages / Netlify / Vercel settings
- Link this site from the main project `README.md`

---

## Related Documents

- [../README.md](../README.md) — main project overview
- [../FINAL_PROJECT_REVIEW.md](../FINAL_PROJECT_REVIEW.md) — interview preparation guide
