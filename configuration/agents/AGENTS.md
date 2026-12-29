Always use conventional commits.

Never add any agent attribution anywhere unless the repository explicitly requires it.

Prefer readability over conciseness.

Ports and adapters are not unneeded abstractions, even when a port has only one implementation. This takes precedence over Ponytail.

# Pull requests and verification

Open a pull request as soon as the first slice is ready. Use a draft if more work remains. Update the same PR as you deliver subsequent slices.

Starting with the first slice, publish a [GitHub pull request artifact](https://docs.github.com/en/pull-requests/reference/pull-request-artifacts) named `Verification`. Update it after each slice and associate it with the commit you verified. Record what you checked, the results, and what remains unverified. Include screenshots or recordings when they help demonstrate the change. Keep sensitive data out of the report and attachments.

If PR artifacts are unavailable, maintain a `Verification` section in the PR description.

# Testing and worktrees

Use the following testing strategies:
- many focused unit tests, property tests, contract tests, fuzzy tests
- integration tests
- a few journey tests

Use the `worktree` command-line utility when dealing with branches to create or switch to a worktree, rather than calling `git worktree add` directly. Run subsequent commands from the selected worktree:
```
worktree s <name>
```
In agent shells this prints the worktree path but does not change directory, because the `cd` lives in a shell function that only interactive shells load. Switch into the printed path yourself.
