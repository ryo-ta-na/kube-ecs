FROM public.ecr.aws/docker/library/python:3.13-alpine

WORKDIR /app
COPY server.py .

EXPOSE 8080
CMD ["python", "server.py"]