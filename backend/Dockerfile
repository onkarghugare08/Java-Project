# syntax=docker/dockerfile:1
# Backend: Java servlets + JSP views on Tomcat 9.
# Tomcat 9 because the code uses javax.servlet; Tomcat 10+ uses jakarta.* and won't run it.

# ---- Build the WAR with Maven ----
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build
COPY pom.xml .
RUN --mount=type=cache,target=/root/.m2 mvn -q -B dependency:go-offline
COPY src ./src
# Unit tests run here: a failing test stops the image from being built.
RUN --mount=type=cache,target=/root/.m2 mvn -q -B package

# ---- Run on Tomcat 9 as a non-root user ----
FROM tomcat:9.0-jre17-temurin
RUN set -eux; \
    # Security fixes released after the base image was built.
    apt-get update; apt-get upgrade -y --no-install-recommends; rm -rf /var/lib/apt/lists/*; \
    # pebble (Ubuntu service manager) is unused by Tomcat and carried Go CVEs.
    rm -f /usr/bin/pebble; \
    rm -rf /usr/local/tomcat/webapps/*; \
    groupadd --system app && useradd --system --gid app --no-create-home app; \
    mkdir -p /usr/local/tomcat/conf/Catalina; \
    # Trust X-Forwarded-* from the frontend proxy: real client IPs, and https later.
    sed -i 's#</Host>#  <Valve className="org.apache.catalina.valves.RemoteIpValve" remoteIpHeader="X-Forwarded-For" protocolHeader="X-Forwarded-Proto" />\n      </Host>#' /usr/local/tomcat/conf/server.xml; \
    grep -q RemoteIpValve /usr/local/tomcat/conf/server.xml; \
    chown -R app:app /usr/local/tomcat/conf/Catalina /usr/local/tomcat/webapps /usr/local/tomcat/work /usr/local/tomcat/temp /usr/local/tomcat/logs
COPY --from=build --chown=app:app /build/target/ROOT/ /usr/local/tomcat/webapps/ROOT/
USER app
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=5s --start-period=40s --retries=5 \
    CMD curl -fsS -o /dev/null http://localhost:8080/ || exit 1
CMD ["catalina.sh", "run"]
