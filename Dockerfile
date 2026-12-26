FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake git ca-certificates libasound2-dev libx11-dev \
    libxrandr-dev libxi-dev libxcursor-dev libxinerama-dev libgl1-mesa-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY CMakeLists.txt ./
COPY src ./src
COPY include ./include
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build --parallel 2

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    libasound2 libgl1 libx11-6 libxrandr2 libxi6 libxcursor1 libxinerama1 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 10001 app
COPY --from=build /src/build/bin/carblang /usr/local/bin/carblang
USER app
WORKDIR /app
ENTRYPOINT ["carblang"]