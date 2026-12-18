# Frontend: Nginx serves the static site (CSS, JS, fonts, images, static pages)
# and forwards everything else (JSP pages, form posts) to the backend.
# Mainline branch: 1.30.6 (stable) had unfixed CVEs at the time of the last scan.
FROM nginxinc/nginx-unprivileged:1.31-alpine
# Pick up Alpine security fixes released after the base image was built.
USER root
RUN apk upgrade --no-cache
USER 101
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY public/ /usr/share/nginx/html/
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/nginx-health || exit 1
