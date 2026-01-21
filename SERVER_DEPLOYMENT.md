# Server Deployment & Data Sync Instructions

This guide explains how to deploy your local code and synchronize your local database to the live server.

## 1. Local Database Backup

A backup of your local database has been created at:
`server/backup_gym_erp.sql`

This backup includes commands to **DROP** existing tables on the target database and recreate them with your local data. This ensures the server will be an exact replica of your local state.

## 2. Pushing Code to Server

If you haven't pushed your code changes yet, run the following commands in your terminal:

```bash
git add .
git commit -m "Update codebase and prepare for deployment"
git push origin main
```

_(Replace `main` with your branch name if different)_

## 3. Resetting & Pushing Data to Live Server

We have created a script that runs using Node.js, so you don't need to install any external tools like `psql` manually.

### Steps:

1.  **Get your Live Database URL** from your live server's `.env` file or hosting dashboard.
2.  Open a terminal in your local `server` directory.
3.  **Important:** Run module installation to ensure all dependencies are ready. You must do this on the server:
    ```bash
    npm install
    ```
4.  Run the restore script:

```bash
# Syntax
node restore_db.js "YOUR_LIVE_DATABASE_URL" --yes

# Example
node restore_db.js "postgresql://user:password@live-server-ip:5432/gym_erp" --yes
```

5.  **Critical Final Steps:**
    Restore the database client and fix ID sequences:

    ```bash
    npx prisma generate
    npm run db:fix-seq
    ```

    _(Restoring data can throw off the auto-increment counters, and schema changes require a client update)_

6.  Restart your server:
    ```bash
    pm2 restart 26  # or 'gym_server'
    ```

This script executes the `backup_gym_erp.sql` file directly against your live database using the project's existing dependencies.

## 4. Post-Deployment Checks

1. Restart your node server on the live environment (optional but recommended to clear any caches).
2. Login to the live application with your local credentials.
3. Verify that new fields (e.g., `backup_ip_address`) and data are present.

## ⚠️ Important Warning

**This process will DELETE all existing data on the live server** and replace it with your local data. Ensure this is exactly what you want to do before proceeding.
