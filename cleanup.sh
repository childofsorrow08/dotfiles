sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations old
sudo nix-collect-garbage --delete-older-than 1h

nix-env --profile ~/.local/state/nix/profiles/home-manager --delete-generations old
nix-collect-garbage --delete-older-than 1h

rm -rf ~/.cache/nix