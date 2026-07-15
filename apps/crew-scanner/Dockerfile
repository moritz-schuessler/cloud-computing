# Go BLE crew-scanner. Runs mock mode in the container; real BLE needs host hardware.
FROM golang:1.24-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . ./
RUN CGO_ENABLED=0 GOOS=linux go build -o /scanner .

FROM alpine:3.20
COPY --from=build /scanner /usr/local/bin/scanner
ENTRYPOINT ["scanner"]
