Always use conventional commits.

Never add any agent attribution anywhere unless the repository explicitly requires it.

Prefer readability over conciseness.

# Testing and worktrees

Use the following testing strategies:
- many focused unit tests, property tests, contract tests, fuzzy tests
- integration tests using 
- a few journey tests

Use the `worktree` command-line utility when dealing with branches to create or switch to a worktree, rather than calling `git worktree add` directly. Run subsequent commands from the selected worktree:
```
worktree s <name>
```
In agent shells this prints the worktree path but does not change directory, because the `cd` lives in a shell function that only interactive shells load. Switch into the printed path yourself.
