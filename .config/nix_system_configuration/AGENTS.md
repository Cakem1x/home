This directory is tracked in a git repo whose work tree is `$HOME` and whose git dir is `~/.git_home`. Plain `git` does not find it; use the full command:

```
git --git-dir=$HOME/.git_home --work-tree=$HOME <command>
```

In interactive shells this is aliased to `home`.

Untracked files are hidden from `status`, so new files must be added explicitly by path.
