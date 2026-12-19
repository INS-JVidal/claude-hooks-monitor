FROM golang:1.24-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /bin/monitor ./cmd/monitor/
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /bin/hook-client ./cmd/hook-client/

FROM alpine:3.21
RUN apk add --no-cache ca-certificates
COPY --from=builder /bin/monitor /usr/local/bin/monitor
COPY --from=builder /bin/hook-client /usr/local/bin/hook-client
ENTRYPOINT ["monitor"]
