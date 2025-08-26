# Start from Maven + JDK base (Debian slim)
#FROM maven:3.9.4-eclipse-temurin-17
FROM maven:3.8-openjdk-11

LABEL maintainer="devops-team@example.com" \
      description="Custom Jenkins agent for building Java apps with Maven, SonarQube, Docker, and linting"

# Install required utilities + Docker CLI + Git
RUN apt-get update && apt-get install -y \
    docker.io \
    git \
    curl \
    unzip \
    bash \
    && rm -rf /var/lib/apt/lists/*

# Install SonarQube Scanner
#ENV SONAR_SCANNER_VERSION=5.0.1.3006
#RUN curl -sSLo /tmp/sonar.zip https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-${SONAR_SCANNER_VERSION}-linux.zip \
RUN curl -sSlo /tmp/sonar.zip  https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-7.2.0.5079-linux-x64.zip \
    && unzip /tmp/sonar.zip -d /opt \
    && mv /opt/sonar-scanner-* /opt/sonar-scanner \
    && ln -s /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner \
    && rm /tmp/sonar.zip

# Install Checkstyle (example Java linter)
ENV CHECKSTYLE_VERSION=10.16.0
RUN curl -L -o /opt/checkstyle.jar https://github.com/checkstyle/checkstyle/releases/download/checkstyle-${CHECKSTYLE_VERSION}/checkstyle-${CHECKSTYLE_VERSION}-all.jar

# Set PATH for SonarQube scanner
ENV PATH="/opt/sonar-scanner/bin:$PATH"

# Default work directory
WORKDIR /workspace

# Jenkins overrides entrypoint, but bash is useful for debugging
CMD ["bash"]
