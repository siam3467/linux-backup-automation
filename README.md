# Linux Backup & Recovery Automation

## Overview
A Bash-based Linux backup and recovery automation tool designed to create compressed backups of important directories, verify backup integrity using SHA256 checksums, and restore files when needed.

## Features
- Automated directory backup using Bash.
- Timestamp-based backup naming.
- Compressed archives using tar and gzip.
- SHA256 checksum generation.
- Backup archive integrity verification.
- Automatic restoration of backup files.
- Seven-day backup retention policy.
- Logging and backup reports.
- Daily scheduled backup using Cron.

## Technologies
- Linux (Ubuntu)
- Bash Scripting
- tar and gzip
- SHA256
- Cron
- find, du, date

## Project Structure

```text
linux-backup-automation/
├── backup.sh
├── restore.sh
├── source/
├── backups/
├── logs/
├── reports/
├── .gitignore
└── README.md
```

## Installation

```bash
git clone YOUR_REPOSITORY_URL
cd linux-backup-automation
chmod +x backup.sh restore.sh
```

## Run Backup

```bash
./backup.sh
```

## Verify Backup

```bash
cd backups
sha256sum -c backup_*.tar.gz.sha256
```

## Restore Backup

```bash
cd ..
./restore.sh BACKUP_FILENAME.tar.gz
```

Restored files are saved in the `restored/` directory.

## Cron Scheduling

Example: Run backup every day at 2 AM.

```bash
0 2 * * * /bin/bash /path/to/backup.sh
```

## Retention Policy

Backups older than seven days are automatically removed.

## Author
**MD. Siam**

GitHub: https://github.com/siam3467
