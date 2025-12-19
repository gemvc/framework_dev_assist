# Docker Setup for STCMS

Production-ready Docker setup using `gemvc/stcms-base:1.6.2` base image.

## Features

- ✅ **Base image** - Uses `gemvc/stcms-base:1.6.2` (includes PHP 8.2, Apache, Composer, gemvc/stcms)
- ✅ **Public folder as volume** - `public/` folder is mounted as a named volume for persistence
- ✅ **Pre-built assets** - Assets should be built before pushing to image
- ✅ **Production optimized** - OPcache, APCu enabled

## Quick Start

### 1. Build assets (before Docker build)

```bash
npm install
npm run build
```

This creates `public/assets/build/` with compiled React assets.

### 2. Build Docker image

```bash
docker-compose build
```

Or manually:
```bash
docker build -t stcms:latest .
```

### 3. Run container

```bash
docker-compose up -d
```

### 4. Check logs

```bash
docker-compose logs -f
```

## Volume Configuration

### Public Folder Volume

The `public/` folder is mounted as a **named volume** (`stcms-public`):

```yaml
volumes:
  - stcms-public:/var/www/html/public
```

**Benefits:**
- ✅ **Persistence** - Files persist even if container is removed
- ✅ **Updates** - Can update files without rebuilding image
- ✅ **Backup** - Easy to backup the volume
- ✅ **Performance** - Named volumes are faster than bind mounts

### Initial Setup

On first run, the volume will be empty. The image contains the initial `public/` structure:
- `index.php` - Entry point
- `.htaccess` - Apache configuration
- `assets/build/` - Pre-built assets

**To populate the volume initially:**

```bash
# Copy from image to volume
docker run --rm -v stcms-public:/data -v $(pwd)/public:/source \
  alpine sh -c "cp -r /source/* /data/"
```

Or simply ensure your local `public/` folder has all necessary files before first run.

### Development Mode

For development, you can use a bind mount instead:

```yaml
volumes:
  # Comment out named volume
  # - stcms-public:/var/www/html/public
  # Use bind mount for live updates
  - ./public:/var/www/html/public
```

## Environment Variables

Create `.env` file in project root:

```env
APP_ENV=production
CACHE_DRIVER=apcu
DEFAULT_LANGUAGE=en
API_BASE_URL=https://api.example.com
```

## Volume Management

### List volumes

```bash
docker volume ls
```

### Inspect volume

```bash
docker volume inspect stcms-public
```

### Backup volume

```bash
docker run --rm -v stcms-public:/data -v $(pwd):/backup \
  alpine tar czf /backup/stcms-public-backup.tar.gz -C /data .
```

### Restore volume

```bash
docker run --rm -v stcms-public:/data -v $(pwd):/backup \
  alpine sh -c "cd /data && tar xzf /backup/stcms-public-backup.tar.gz"
```

### Remove volume

```bash
docker volume rm stcms-public
```

## Production Deployment

### Build and Push Workflow

```bash
# 1. Build assets locally
npm install
npm run build

# 2. Build Docker image
docker build -t your-registry/stcms:latest .

# 3. Push to registry
docker push your-registry/stcms:latest

# 4. Deploy on server
docker pull your-registry/stcms:latest
docker-compose up -d
```

## Troubleshooting

### Public folder is empty

The volume starts empty. Copy files from image:

```bash
docker run --rm -v stcms-public:/data gemvc/stcms-base:1.6.2 \
  sh -c "cp -r /var/www/html/public/* /data/ 2>/dev/null || true"
```

### Permission issues

```bash
docker exec -u root stcms-app chown -R www-data:www-data /var/www/html/public
```

### Check volume contents

```bash
docker run --rm -v stcms-public:/data alpine ls -la /data
```

## Why Public Folder as Volume?

✅ **Persistence** - Uploaded files, user content persists  
✅ **Updates** - Update assets without rebuilding image  
✅ **Backup** - Easy to backup user-generated content  
✅ **Performance** - Named volumes are optimized for Docker  
