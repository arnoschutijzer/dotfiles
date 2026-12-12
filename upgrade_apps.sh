#!/bin/zsh

# Put brew on PATH for this script.
eval "$(/opt/homebrew/bin/brew shellenv)"

brew upgrade --greedy --yes && brew cleanup

sudo mas upgrade
