# Incremental Backups

Three bash scripts for creating space-efficient incremental backups using rsync and hard links. Each backup appears as a full snapshot while only storing changed files, making it ideal for regular automated backups with minimal storage overhead.

## Scripts

- **daily.sh** - Creates daily snapshots with rotation
- **weekly.sh** - Promotes daily.0 to weekly snapshots
- **monthly.sh** - Promotes daily.0 to monthly snapshots

## Usage

```bash
# Daily backup
./daily.sh <source_dir> <destination_dir> [num_snapshots] [rsync_path]

# Weekly archive (run after daily)
./weekly.sh <destination_dir> [num_snapshots]

# Monthly archive (run after daily)  
./monthly.sh <destination_dir> [num_snapshots]
```

### Cron Setup

Add to your crontab (`crontab -e`):

```bash
# Daily backup at 2 AM
0 2 * * * /path/to/daily.sh /home/user/documents /backups/docs

# Weekly backup on Sundays at 3 AM
0 3 * * 0 /path/to/weekly.sh /backups/docs

# Monthly backup on 1st of month at 4 AM
0 4 1 * * /path/to/monthly.sh /backups/docs
```

## Defaults

- Daily: 7 snapshots
- Weekly: 4 snapshots  
- Monthly: 12 snapshots
- rsync: `rsync` (from PATH)

## Examples

### Basic Usage
```bash
# Create daily backup with defaults (7 snapshots)
./daily.sh /home/user/documents /backups/docs

# Create weekly archive from most recent daily
./weekly.sh /backups/docs

# Create monthly archive from most recent daily
./monthly.sh /backups/docs
```

### Custom Retention
```bash
# Keep 14 daily snapshots instead of 7
./daily.sh /home/user/data /backups/data 14

# Keep 8 weekly snapshots instead of 4
./weekly.sh /backups/data 8

# Keep 24 monthly snapshots (2 years)
./monthly.sh /backups/data 24
```

### Multiple Sources
```bash
# Backup different directories
./daily.sh /etc /backups/system
./daily.sh /var/www /backups/web
./daily.sh /home/user /backups/user

# Archive each separately
./weekly.sh /backups/system
./weekly.sh /backups/web
./weekly.sh /backups/user
```

## Inspiration

Based on [Mike Rubel's rsync snapshots](http://www.mikerubel.org/computers/rsync_snapshots/)