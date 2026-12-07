# Build natively on the runner's platform and cross-compile for the target:
# much faster than building under QEMU emulation for arm images.
FROM --platform=$BUILDPLATFORM golang:alpine AS builder

ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
ARG BUILD_DATE
ARG GIT_COMMIT
ARG IMGUR_CLIENT_ID

WORKDIR /usr/src/goeland

# Dependencies first: this layer stays cached until go.mod/go.sum change,
# and is shared by every target platform.
COPY go.mod go.sum ./
RUN go mod download && go mod verify

COPY . .
RUN CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=$TARGETARCH GOARM=${TARGETVARIANT#v} \
    go build -trimpath -o /goeland \
    -ldflags "-w -s -X github.com/slurdge/goeland/version.GitCommit=${GIT_COMMIT} -X github.com/slurdge/goeland/version.BuildDate=${BUILD_DATE} -X github.com/slurdge/goeland/internal/goeland/fetch.clientID=${IMGUR_CLIENT_ID}"

FROM alpine
COPY --from=builder --chown=1000 /goeland /goeland
USER 1000
WORKDIR /data
ENTRYPOINT ["/goeland"]
CMD ["daemon"]
