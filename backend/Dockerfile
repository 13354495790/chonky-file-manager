FROM rust:1.88-bookworm AS build
WORKDIR /app
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN cargo build --locked --release

FROM debian:bookworm-slim
RUN useradd --system --uid 10001 --create-home app
COPY --from=build /app/target/release/remote-file-manager /usr/local/bin/remote-file-manager
USER app
ENV FILE_MANAGER_BIND=0.0.0.0:8181
EXPOSE 8181
ENTRYPOINT ["/usr/local/bin/remote-file-manager"]
