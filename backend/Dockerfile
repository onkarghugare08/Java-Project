# syntax=docker/dockerfile:1
# Backend: Java servlets + JSP views on Tomcat 9 (javax.servlet; Tomcat 10+ won't run it).
# One image for both places it runs:
#   - Docker Compose on a laptop or server
#   - AWS Lambda, through the Lambda Web Adapter extension (inactive outside Lambda)

# ---- 1. Build the WAR with Maven; unit tests run here and stop the build if one fails ----
# Runs on the build machine's own CPU even when the image is for another one (e.g. arm64
# for Lambda): Java bytecode is the same everywhere, and Maven is slow under emulation.
FROM --platform=$BUILDPLATFORM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build
COPY pom.xml .
RUN --mount=type=cache,target=/root/.m2 mvn -q -B dependency:go-offline \
 && mvn -q -B dependency:copy -Dartifact=org.apache.ant:ant:1.10.15 -DoutputDirectory=/tools
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 mvn -q -B package

# ---- 2. Precompile the JSPs, so the first visit after a cold start doesn't compile them ----
COPY --from=tomcat:9.0-jdk17-temurin /usr/local/tomcat/lib /tomcat/lib
COPY --from=tomcat:9.0-jdk17-temurin /usr/local/tomcat/bin/tomcat-juli.jar /tomcat/bin/
RUN java -cp "/tomcat/lib/*:/tomcat/bin/tomcat-juli.jar:/tools/*" org.apache.jasper.JspC \
        -webapp /build/target/ROOT -d /build/target/ROOT/WEB-INF/classes -webinc /tmp/jspc-web.xml \
        -compile -failFast -addwebxmlmappings -webxmlencoding UTF-8 -javaEncoding UTF-8 \
 && find target/ROOT/WEB-INF/classes -name '*.java' -delete \
 && ls target/ROOT/WEB-INF/classes/org/apache/jsp/index_jsp.class \
 && grep -q "org.apache.jsp.index_jsp" target/ROOT/WEB-INF/web.xml

# ---- 3. Runtime: Tomcat 9 ----
FROM tomcat:9.0-jre17-temurin
ENV CATALINA_HOME=/usr/local/tomcat
WORKDIR $CATALINA_HOME
RUN set -eux; \
    # Security fixes released after the base image was built.
    apt-get update; apt-get upgrade -y --no-install-recommends; rm -rf /var/lib/apt/lists/*; \
    # pebble (Ubuntu service manager) is unused by Tomcat and carried Go CVEs.
    rm -f /usr/bin/pebble; \
    rm -rf webapps/*; \
    groupadd --system app && useradd --system --gid app --no-create-home app; \
    # Writable folders live in /tmp (read-only filesystem on Lambda); see start-tomcat.sh.
    rm -rf logs temp work; \
    ln -s /tmp/tomcat/logs logs; ln -s /tmp/tomcat/temp temp; ln -s /tmp/tomcat/work work; \
    ln -s /tmp/tomcat/Catalina conf/Catalina; \
    # No shutdown port; no access-log files (Nginx/CloudFront log requests).
    sed -i 's#<Server port="8005"#<Server port="-1"#' conf/server.xml; \
    sed -i '/AccessLogValve/,/\/>/d' conf/server.xml; \
    # Trust X-Forwarded-* from the proxy in front (Nginx, or Lambda Web Adapter): real client IPs and https.
    sed -i 's#</Host>#  <Valve className="org.apache.catalina.valves.RemoteIpValve" remoteIpHeader="X-Forwarded-For" protocolHeader="X-Forwarded-Proto" />\n      </Host>#' conf/server.xml; \
    grep -q RemoteIpValve conf/server.xml; ! grep -q AccessLogValve conf/server.xml; \
    # Let ${DB_URL} etc. in context.xml read environment variables.
    echo 'org.apache.tomcat.util.digester.PROPERTY_SOURCE=org.apache.tomcat.util.digester.EnvironmentPropertySource' >> conf/catalina.properties

COPY docker/context.xml docker/logging.properties conf/
COPY --chmod=755 docker/start-tomcat.sh /usr/local/bin/start-tomcat.sh
COPY --from=build /build/target/ROOT/ webapps/ROOT/
# The JDBC driver is used by Tomcat itself (session store), so it lives in Tomcat's lib.
RUN mv webapps/ROOT/WEB-INF/lib/*.jar lib/

# AWS Lambda Web Adapter: turns Lambda invocations into HTTP requests to Tomcat on 8080.
COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:1.1.0 /lambda-adapter /opt/extensions/lambda-adapter
ENV AWS_LWA_PORT=8080 \
    AWS_LWA_READINESS_CHECK_PATH=/health.txt

USER app
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=5s --start-period=40s --retries=5 \
    CMD curl -fsS -o /dev/null http://localhost:8080/health.txt || exit 1
CMD ["/usr/local/bin/start-tomcat.sh"]
