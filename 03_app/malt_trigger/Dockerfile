FROM docker:27-cli
WORKDIR /app
RUN apk add --no-cache bash python3 py3-pip \
  && pip3 install --break-system-packages --no-cache-dir \
    "fastapi>=0.115" "uvicorn[standard]>=0.32" "pydantic>=2.0"
COPY app.py .
ENV MANDANT_ROOT=/mandant
EXPOSE 8093
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8093"]