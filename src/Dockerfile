ARG FOLDER=/app
FROM python:3.11
# WORKDIR /code
# COPY requirements.txt .
# RUN pip3 install --no-cache-dir -r requirements.txt
COPY . /app
WORKDIR ${FOLDER}
COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt
EXPOSE 80
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "80"]
# EXPOSE 8080
# CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
# root/dockerfile
