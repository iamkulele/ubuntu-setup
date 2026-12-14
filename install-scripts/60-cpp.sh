set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

info "Installing cpp development packages..."

sudo apt update
sudo apt upgrade -y

sudo apt install -y \
  git curl ca-certificates unzip \
  build-essential lsb-release \
  software-properties-common \
  gcc g++ clang \
  clangd clang-format clang-tidy \
  ccache lld lldb gdb \
  valgrind strace \
  autoconf automake libtool \
  make cmake ninja-build \
