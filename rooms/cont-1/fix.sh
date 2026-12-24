set -e
cd ~student/shop 2>/dev/null || cd ~/shop
digest() { grep -A 1 "^$1\$" images.txt | tail -1 | tr -d ' '; }
cat > Dockerfile <<D
# The website of the shop
FROM registry.lantern.example/java:21-jdk@$(digest java:21-jdk) AS build
WORKDIR /app
COPY src src
RUN javac -d classes src/App.java
COPY get-prices.sh .
RUN --mount=type=secret,id=supplier ./get-prices.sh /run/secrets/supplier > prices.csv

FROM registry.lantern.example/java:21-jre@$(digest java:21-jre)
WORKDIR /app
COPY --from=build /app/classes classes
COPY --from=build /app/prices.csv .
RUN useradd --system app
USER app
EXPOSE 8080
CMD ["java", "-cp", "classes", "App"]
D
cat > compose.yaml <<'D'
services:

  shop:
    build: .
    ports:
      - "8080:8080"
    volumes:
      - ./photos:/app/photos:ro
    read_only: true
    tmpfs:
      - /tmp
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
    mem_limit: 300m
    pids_limit: 50
    depends_on:
      - db

  db:
    image: registry.lantern.example/postgres:17
    volumes:
      - orders:/var/lib/postgresql/data

volumes:
  orders:
D
