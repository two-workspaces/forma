# Forma's own release binaries (forma-server, the HTTP API, and the forma CLI), pinned to a
# release and checked against their SHA-256. Upstream publishes no container image; its
# Dockerfile builds the same static musl binaries FROM scratch. The wrapper puts Caddy in
# front: every modelling route needs the bearer key, and a bad variable shows a page that
# says why instead of a crash loop. Bumping FORMA_VERSION means updating both sums.
FROM caddy:2.11.9-alpine

# upgrade: github wrong-nebula/forma
ARG FORMA_VERSION=0.4.5
ARG FORMA_SERVER_SHA256=f88b454afd24a3ee0d72cd1114cd6e4b1768523169a70711540561c9837d40a1
ARG FORMA_CLI_SHA256=a4c382c4588bb89127f3a5661ea2afa042b1fc3ac605b951d950fda4316863ef
RUN set -eux; \
	base="https://github.com/wrong-nebula/forma/releases/download/v${FORMA_VERSION}"; \
	cd /tmp; \
	wget -q "$base/forma-server-linux-x86_64-musl.tar.gz" "$base/forma-linux-x86_64-musl.tar.gz"; \
	echo "${FORMA_SERVER_SHA256}  forma-server-linux-x86_64-musl.tar.gz" | sha256sum -c -; \
	echo "${FORMA_CLI_SHA256}  forma-linux-x86_64-musl.tar.gz" | sha256sum -c -; \
	tar -xzf forma-server-linux-x86_64-musl.tar.gz -C /usr/local/bin forma-server; \
	tar -xzf forma-linux-x86_64-musl.tar.gz -C /usr/local/bin forma; \
	rm -f /tmp/*.tar.gz; \
	apk add --no-cache bash tini; \
	adduser -D -H -u 10001 forma; \
	forma-server --help | head -1

COPY Caddyfile notice.Caddyfile /etc/caddy/
COPY index.html /srv/forma/index.html
COPY --chmod=0755 railway-start /usr/local/bin/railway-start
ENV PORT=8080
EXPOSE 8080
USER forma
ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/railway-start"]
