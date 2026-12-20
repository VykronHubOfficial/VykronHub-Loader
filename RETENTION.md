# Publication retention

Production publication notes retained: QUIET273, ACTIVE255 and ACTIVE252. Panel250 and other current test notes remain separate from production records. Older release notes/manifests were removed from the current tree at the owner's request. Current feature test branches remain separate.

The official `loader.lua`, legacy compatibility entry points, build inputs, caches, tests and Git history are unchanged. Old entry paths remain available because saved Auto Execute/bootstrap scripts can still refer to them; deleting those paths could break legitimate startup. Numbered helpers used by the current build are source dependencies, not disposable release packages.

GitHub Releases was empty when checked. No repository, branch, tag, workflow or Git history was deleted. Exact paths and local ZIP backups are in the owner's `outputs/GitHub-Retention259/` directory. Keep the current publication and two predecessors for future note/manifest cleanup. This policy is not an automated deletion job.
