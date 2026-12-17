FROM maven:3.9-eclipse-temurin-25

ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

WORKDIR /app

COPY pom.xml checkstyle.xml ./
RUN mvn -B -q dependency:go-offline

RUN mvn -B exec:java -Dexec.mainClass=com.microsoft.playwright.CLI \
      -Dexec.args="install --with-deps chromium"

RUN mkdir -p /home/ubuntu/.m2 \
    && cp -a /root/.m2/. /home/ubuntu/.m2/ \
    && chown -R ubuntu:ubuntu /home/ubuntu /app /ms-playwright
ENV HOME=/home/ubuntu
ENV MAVEN_CONFIG=/home/ubuntu/.m2
USER ubuntu

COPY --chown=ubuntu:ubuntu src ./src

CMD ["mvn", "-B", "test"]
