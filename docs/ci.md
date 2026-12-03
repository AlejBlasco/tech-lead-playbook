# Continuous integration: link check

This repository is documentation with many cross-links. Renaming a file or a heading breaks them silently, so a machine checks them. The workflow is [links.yml](../.github/workflows/links.yml) and it uses [lychee](https://github.com/lycheeverse/lychee).

## When it runs

| Trigger | Why |
|---|---|
| Pull request | Catches a broken link before it is merged |
| Push to `master` | Covers changes that did not go through a pull request |
| Mondays at 06:17 UTC | External pages can disappear without anyone touching the repository |
| Manual (`workflow_dispatch`) | To run it on demand from the Actions tab |

## What it checks

- Every Markdown file, including the ones under `.github/`.
- The issue forms in `.github/ISSUE_TEMPLATE/`.
- Heading anchors, not only files (`--include-fragments`).

It does not check spelling or formatting. `scripts/sync.sh` does not copy this workflow to other repositories.

## Absolute links to this repository

Files meant to be copied elsewhere use full URLs, because a relative path would not work in the target repository:

```text
https://github.com/AlejBlasco/tech-lead-playbook/blob/master/docs/principles.md
```

The `--remap` option checks those URLs against the checked-out files instead of the published `master`. A pull request can therefore link to a document it is adding.

Keep the single quotes around the `--remap` value. The action passes its arguments through `eval`, and inside double quotes `$1` would be replaced before lychee sees it.

If the repository or its default branch is renamed, update the URL in `--remap` and in the files that use it.

## When the check fails

1. Open the failed run. The summary lists each broken link and the file that contains it.
2. Fix the cause:
   - **File not found:** the file was moved or renamed, or the relative path is wrong.
   - **Anchor not found:** a heading changed. Anchors are built from the heading text.
   - **External URL:** open it in a browser. If the page is gone, replace or remove the link. If it only failed once, run the workflow again.
3. Push the fix. The check runs again on the pull request.

## Maintenance

- The workflow only has permission to read the repository.
- Both actions are pinned by commit SHA, with the version in a comment. To update one, change the SHA and the comment together.
- A new folder of non-Markdown files with links needs its own path in `args`.
- GitHub disables scheduled workflows in public repositories after 60 days without repository activity. Enable it again from the Actions tab.

## Related

[Definition of done](definition-of-done.md) · [Principles](principles.md#p5-automate-repetitive-work-after-it-has-hurt-twice)
