# syntax=docker/dockerfile:1
FROM node:24-bookworm-slim

ARG CODEBUDDY_VERSION=2.188.0
ARG PORT=8080

ENV NPM_CONFIG_REGISTRY=https://registry.npmmirror.com \
    NPM_CONFIG_FUND=false \
    NPM_CONFIG_AUDIT=false \
    HOME=/home/codebuddy \
    PORT=${PORT}

# 交叉构建时按目标架构取二进制，避免整段跑在 QEMU 下
ARG TARGETARCH
RUN --mount=type=cache,target=/root/.npm \
    npm install -g @tencent-ai/codebuddy-code@${CODEBUDDY_VERSION} \
 && npm cache clean --force

RUN useradd -m -d /home/codebuddy -s /bin/bash codebuddy \
 && mkdir -p /workspace && chown -R codebuddy:codebuddy /workspace /home/codebuddy

WORKDIR /workspace
USER codebuddy
VOLUME ["/home/codebuddy"]

EXPOSE ${PORT}

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+process.env.PORT+'/').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["sh", "-c", "exec codebuddy --serve --host 0.0.0.0 --port ${PORT}"] 