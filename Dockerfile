FROM gemvc/stcms-base:1.6.2

# Set working directory (already set in base)
WORKDIR /var/www/html

# Copy your application files
# Note: Base image already has both .htaccess files
# You can override them by copying your own .htaccess files here
# IMPORTANT: public/ folder is mounted as volume in docker-compose.yml
# Files in public/ will be overridden by the volume at runtime
COPY --chown=www-data:www-data . .

# Set proper permissions
RUN chown -R www-data:www-data /var/www/html \
    && find /var/www/html -type d -exec chmod 755 {} \; \
    && find /var/www/html -type f -exec chmod 644 {} \;

# Expose ports (already exposed in base, but explicit here)
EXPOSE 80 443

# Health check (already set in base, but can override if needed)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/ || exit 1