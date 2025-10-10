# postgres-dev

Multi-architecture PostgreSQL development images with C extension build tools.

## Images

Built for `linux/amd64` and `linux/arm64`:

- `ghcr.io/curt/postgres-dev:17-alpine`
- `ghcr.io/curt/postgres-dev:16-alpine`
- etc.

## What's included

- PostgreSQL base image (postgres:${PG_MAJOR}-${VARIANT})
- Build essentials (gcc, make, etc.)
- PostgreSQL development headers
- Clang 19 + LLVM 19 (for JIT compilation support)

## Usage

Use these images as a base for building PostgreSQL C extensions:

```dockerfile
FROM ghcr.io/curt/postgres-dev:17-alpine

# Copy your extension source code
COPY . /build
WORKDIR /build

# Build and install the extension
RUN make && make install
```

Example for a multi-stage build (recommended for production):

```dockerfile
# Build stage
FROM ghcr.io/curt/postgres-dev:17-alpine AS builder
COPY . /build
WORKDIR /build
RUN make && make install

# Runtime stage
FROM postgres:17-alpine
COPY --from=builder /usr/local/lib/postgresql /usr/local/lib/postgresql
COPY --from=builder /usr/local/share/postgresql/extension /usr/local/share/postgresql/extension
```

## Local development

```bash
# Build for local testing
make build-local PG_MAJOR=17 VARIANT=alpine

# Test the image
make test

# Build and push multi-arch
make build REGISTRY=ghcr.io/curt
```

## GitHub Actions

The workflow (`.github/workflows/build.yml`) automatically builds and pushes images for multiple PostgreSQL versions when:
- Changes to `Dockerfile` or the workflow are pushed to `main`
- Manually triggered via workflow_dispatch

**Matrix strategy:** Builds all combinations of:
- PostgreSQL versions: 16, 17
- Variants: alpine
- Architectures: amd64, arm64

**Output:** Images pushed to `ghcr.io` with tags like:
- `ghcr.io/curt/postgres-dev:17-alpine`
- `ghcr.io/curt/postgres-dev:17-alpine-20251006` (dated)

Manual trigger:
```bash
gh workflow run build.yml -f pg_major=17 -f variant=alpine
```

## Architecture decisions

1. **Why multi-arch?** Developers use both Intel/AMD (amd64) and Apple Silicon (arm64) machines
2. **Why native runners?** GitHub Actions provides native runners for both amd64 and arm64, enabling fast parallel builds
3. **Why separate Clang/LLVM?** Required for PostgreSQL JIT compilation support in extensions
4. **Why date-tagged images?** Allows pinning to specific builds while `latest` keeps updating

## Getting started

### Initial setup

1. **Configure registry settings:**
   - In `Makefile`: Change `REGISTRY ?= ghcr.io/curt` if using a different org/username
   - In `.github/workflows/build.yml`: `IMAGE_NAME` uses `${{ github.repository }}` automatically

2. **Initialize git repository:**
   ```bash
   cd /path/to/postgres-dev
   git init
   git add .
   git commit -m "Initial commit: PostgreSQL dev toolchain builder"
   ```

3. **Test locally before pushing:**
   ```bash
   # Build for your local architecture
   make build-local PG_MAJOR=17 VARIANT=alpine

   # Verify build tools work
   make test
   ```

4. **Push to GitHub:**
   ```bash
   # Create repo on GitHub first, then:
   git remote add origin git@github.com:curt/postgres-dev.git
   git push -u origin main
   ```

5. **Configure GitHub repository:**
   - Go to Settings → Actions → General → Workflow permissions
   - Select "Read and write permissions"
   - Check "Allow GitHub Actions to create and approve pull requests"

6. **Verify workflow runs:**
   - Check Actions tab after push
   - Images should appear in Packages section when complete

### Using the images

Once published, the downstream `postgis-base58id` project will reference these images:
```dockerfile
FROM ghcr.io/curt/postgres-dev:17-alpine
# ... compile extension
```

## Project history

Originally part of a monolithic `postgis-base58id` Makefile that mixed:
- Building dev toolchain images
- Compiling C extensions
- Building final runtime images

Split into three projects (Oct 2025) to:
- Cache and reuse toolchain images across extension versions
- Version extension binaries independently as GitHub releases
- Enable independent rebuilds of runtime images without recompilation

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Author

Curt Gilman
