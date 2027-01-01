# syntax=docker/dockerfile:1
#Stage 1
# initialize build and set base image for first stage
FROM maven:3.10-eclipse-temurin-25-noble AS stage1
# speed up Maven JVM a bit
ENV MAVEN_OPTS="-XX:+TieredCompilation -XX:TieredStopAtLevel=1"
ENV DEBIAN_FRONTEND=noninteractive
RUN apt update && apt install -y gettext-base libatomic1 && rm -rf /var/lib/apt/lists/*
# set working directory
WORKDIR /app
# copy just pom.xml
COPY pom.xml .
# go-offline using the pom.xml
RUN mvn dependency:go-offline package -P production
# copy your other files
COPY ./src ./src
COPY ./frontend ./src/main/frontend
COPY ./scripts ./scripts
COPY ./*.sh ./
COPY ./*.toml ./
# VERSION arg passed from deploy.sh via --build-arg VERSION=x.y.z
ARG VERSION=1.0.0
# compile the source code and package it in a jar file
RUN mvn clean package -P production -Dmaven.test.skip=true -Drevision=${VERSION}

# same image as OWLCMS; the version is explicit so that it has the Java security fixes.
# Keep the same Ubuntu version (24.04, noble) in both stages: envsubst is copied from stage1.
FROM sapmachine:25.0.5.1-jre-ubuntu
WORKDIR /app
ENV FLYCTL_INSTALL=/app/fly
ENV DEBIAN_FRONTEND=noninteractive
# put required utilities in /app/fly/bin
# The sapmachine image ships neither curl nor wget, so install curl first.
RUN <<EOF
set -eux
apt-get update
apt-get install -y --no-install-recommends curl ca-certificates
rm -rf /var/lib/apt/lists/*
curl -fsSL -o jq https://github.com/jqlang/jq/releases/download/jq-1.6/jq-linux64
chmod +x ./jq
mkdir -p /app/fly
curl -fsSL https://fly.io/install.sh | sh
mv jq /app/fly/bin/
EOF

# Copy the versioned jar and rename to fixed name for ENTRYPOINT
COPY --from=stage1 /app/target/fly-manager-*.jar /app/fly-manager.jar
COPY --from=stage1 /app/*.sh /app/
COPY --from=stage1 /app/scripts /app/scripts
COPY --from=stage1 /app/*.toml /app/
COPY --from=stage1 /usr/bin/envsubst /usr/bin
COPY --from=stage1 /app/src/main/resources/GeoLite2/GeoLite2-City.mmdb /app
EXPOSE 8080
# No explicit -Xmx: the JVM sizes the heap from the machine's memory
# (MaxRAMPercentage=25 of the 512MB in owlcms-cloud.toml, so ~128MB).
ENTRYPOINT ["java", "-jar", "fly-manager.jar"]