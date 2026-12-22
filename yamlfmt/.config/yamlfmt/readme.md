This directory is stowed to `~/.config/yamlfmt`. The yamlfmt CLI uses `.yamlfmt`
here as its global fallback, including when run from Neovim. The other files are
project templates; tools don’t automatically load them from this directory. For
clangd, the project config must be named .clangd.
