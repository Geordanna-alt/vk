FROM maven:3.9-eclipse-temurin-25

WORKDIR /app

COPY pom.xml checkstyle.xml ./
RUN mvn -B -q dependency:go-offline

RUN mvn -B exec:java -Dexec.mainClass=com.microsoft.playwright.CLI \
      -Dexec.args="install --with-deps chromium"

COPY src ./src

CMD ["mvn", "-B", "test"]
