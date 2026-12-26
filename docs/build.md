# Build and source verification

Clone the development branch with Git.

```sh
git clone --branch develop https://github.com/Fegke12/leonida-patrol.git
cd leonida-patrol
git remote -v
git log -1 --oneline
```

Documentation needs no compilation. Game build commands remain unknown. Before compiling, verify the upstream tag against the supplied history, inspect manifests, lockfiles, submodules and build scripts, then record compiler versions and SDK sources here. Verify redistribution rights before packaging any dependency.

For a supplied Git bundle, use `git bundle verify /path/to/source.bundle` and `git bundle list-heads /path/to/source.bundle` inside the checkout. Inspect the v1.1.10 reference before importing. A ZIP alone cannot restore Git history.
