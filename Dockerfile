FROM nginx:alpine

# Cloud Run requires the app to listen on the port defined by the PORT env variable.
# The default port is 8080.
ENV PORT=8080

# Copy static website assets to Nginx default public directory
COPY index.html /usr/share/nginx/html/
COPY styles.css /usr/share/nginx/html/

# Copy Nginx template configuration to templates directory.
# The standard nginx docker image automatically processes templates in /etc/nginx/templates/*.template
# and outputs them to /etc/nginx/conf.d/ with environment variables substituted using envsubst.
COPY nginx.conf.template /etc/nginx/templates/default.conf.template

# Expose port (Cloud Run automatically redirects traffic to the port configured/exposed)
EXPOSE 8080
