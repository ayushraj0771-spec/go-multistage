# -------- Stage 1: Build the Go app --------
FROM golang:1.21-alpine AS builder
WORKDIR /app

# Copy source code and module files
COPY go.mod ./
COPY main.go ./

# Download dependencies
RUN go mod download

# Build a static Linux binary named "app"
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o app .

# -------- Stage 2: Minimal runtime image --------
FROM alpine:latest
WORKDIR /root/

# Copy only the compiled binary from the builder stage
COPY --from=builder /app/app ./app

# Document exposed port
EXPOSE 8080

# Start the server
CMD ["./app"]
