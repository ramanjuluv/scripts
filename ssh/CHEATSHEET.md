# OpenSSH cheat sheet

```bash
ssh user@host
ssh -p 2222 user@host
ssh -v user@host                         # diagnostic detail; repeat -v if needed
ssh -J user@jump-host user@target        # jump host
ssh -L 5433:localhost:5432 user@host     # local port forward
ssh -N -L 8080:localhost:80 user@host    # forwarding only
scp file.txt user@host:/remote/path/
scp -r directory user@host:/remote/path/
sftp user@host
```

Generate a modern key, start the agent, and add the private key:

```bash
ssh-keygen -t ed25519 -C 'device-purpose'
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
ssh-add -l
```

Never share the private key. Transfer only the `.pub` file. On Unix, OpenSSH
normally expects `~/.ssh` to be mode `700` and private keys mode `600`.

An explicit `~/.ssh/config` entry makes repeated connections readable:

```sshconfig
Host devbox
    HostName dev.example.com
    User developer
    IdentityFile ~/.ssh/id_ed25519
```

Then use `ssh devbox`. Before accepting a new host key, verify its fingerprint
through a trusted channel; do not reflexively delete `known_hosts` entries.

Diagnostics:

```bash
ssh -G devbox                  # resolved client configuration
ssh-keygen -lf ~/.ssh/id_ed25519.pub
ssh-keygen -F dev.example.com
ssh-add -l
```

Official manuals: `man ssh`, `man ssh_config`, and
<https://man.openbsd.org/ssh>.
