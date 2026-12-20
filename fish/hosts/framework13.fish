# framework13-specific paths & tools
fish_add_path ~/scripts
fish_add_path ~/.nix-profile/bin

# nix (added by Nix installer)
if test -e ~/.nix-profile/etc/profile.d/nix.fish
    source ~/.nix-profile/etc/profile.d/nix.fish
end
