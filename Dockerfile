FROM node:24

# 淘宝 npm 镜像源
RUN npm config set registry https://registry.npmmirror.com

# 安装 CodeBuddy Code CLI
RUN npm install -g @tencent-ai/codebuddy-code

# 工作目录（与 compose 挂载保持一致）
WORKDIR /workspace

# --serve 默认随机端口，这里固定为 8080 便于映射
EXPOSE 8080

# --serve 默认 auth=password（启动日志会打印随机密码）
# 如需免密访问，可在下面追加 "--", "none"（仅限可信内网环境）
CMD ["codebuddy", "--serve", "--host", "0.0.0.0", "--port", "8080"]
