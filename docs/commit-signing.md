# Signing your commits

**What:** a signature proves a commit really came from you. Without it,
anyone can set `git config user.email` to your email and GitHub shows their
commit under your name. Signed commits get a green **Verified** badge.

**Simplest way: an SSH key.** You likely already have one for GitHub.

## Set up (Windows, Git Bash, about 5 minutes)

```bash
# 1. Use an SSH key just for signing (or reuse your auth key)
ssh-keygen -t ed25519 -C "git signing" -f ~/.ssh/id_ed25519_signing

# 2. Tell git to sign every commit with it
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519_signing.pub
git config --global commit.gpgsign true
git config --global tag.gpgsign true

# 3. Add the public key to GitHub as a *signing* key
gh auth refresh -s admin:ssh_signing_key
gh ssh-key add ~/.ssh/id_ed25519_signing.pub --type signing --title "Laptop signing"
```

## See it working

```bash
git commit --allow-empty -m "test: signed commit"
git log --show-signature -1     # shows the signature
```

Push it on a branch and open the commit on GitHub: it says **Verified**.

To check locally, tell git which keys you trust:

```bash
echo "$(git config user.email) $(cat ~/.ssh/id_ed25519_signing.pub)" >> ~/.ssh/allowed_signers
git config --global gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers
git log --show-signature -1     # now: Good "git" signature
```

## Then enforce it on main

Once your own commits show Verified, turn the rule on:

```bash
./scripts/github-settings.sh --require-signatures
```

Squash merges made on github.com are signed by GitHub, so PRs from bots or
Claude (whose branch commits are unsigned) can still be merged with the
**Squash and merge** button. A direct push of an unsigned commit to `main`
is refused.

**Guard the key:** protect it with a passphrase. If the laptop is lost,
delete the key under GitHub > Settings > SSH and GPG keys.
