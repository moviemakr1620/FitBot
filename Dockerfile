FROM python:3.10-slim

WORKDIR /app

ARG TIMEZONE=America/New_York
ENV TZ=${TIMEZONE}

RUN apt-get update && apt-get install -y --no-install-recommends nano tzdata \
    && ln -sf /usr/share/zoneinfo/${TIMEZONE} /etc/localtime \
    && echo "${TIMEZONE}" > /etc/timezone \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

CMD ["python", "bot.py"]
