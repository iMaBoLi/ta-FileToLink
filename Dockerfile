# Use the prebuilt, regularly updated Telegram Bot API image.
# This avoids compiling the large C++ project during Railway deployments.
FROM aiogram/telegram-bot-api:10.5

ENV TELEGRAM_LOCAL=1 \
    TELEGRAM_HTTP_IP_ADDRESS=0.0.0.0 \
    TELEGRAM_HTTP_PORT=8081

EXPOSE 8081
