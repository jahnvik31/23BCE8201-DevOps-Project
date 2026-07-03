# ─────────────────────────────────────────────────────────────────────────────
# Dockerfile — ABC Technologies Corporate Website
# Base: nginx:alpine (lightweight ~23MB)
# Serves static HTML/CSS/JS files via Nginx
# ─────────────────────────────────────────────────────────────────────────────

FROM nginx:alpine

# Metadata labels
LABEL maintainer="ABC Technologies <devops@abc-technologies.io>"
LABEL version="1.0"
LABEL description="ABC Technologies corporate website served via Nginx"

# Remove default Nginx content
RUN rm -rf /usr/share/nginx/html/*

# Copy website files
COPY index.html about.html services.html careers.html contact.html gallery.html \
     /usr/share/nginx/html/

COPY css/ /usr/share/nginx/html/css/
COPY js/  /usr/share/nginx/html/js/

# Copy custom Nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Set correct permissions
RUN chown -R nginx:nginx /usr/share/nginx/html && \
    chmod -R 755 /usr/share/nginx/html

# Expose HTTP port
EXPOSE 80

# Health check — verify site is up every 30 seconds
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -q --spider http://localhost/index.html || exit 1

# Run Nginx in foreground
CMD ["nginx", "-g", "daemon off;"]
