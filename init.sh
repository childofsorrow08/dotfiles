set -e

BASEDIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
echo "Conf dir: $BASEDIR"

cp "/etc/nixos/configuration.nix" "$BASEDIR/old-cfg.nix"
cp "/etc/nixos/hardware-configuration.nix" "$BASEDIR/hardware-configuration.nix"

sudo rm -rf "/etc/nixos"
sudo ln -s "$BASEDIR" "/etc/nixos"

sudo nixos-rebuild switch