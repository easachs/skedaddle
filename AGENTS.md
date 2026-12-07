# Skedaddle project instructions

- Never modify `main` directly.
- Use descriptive branches for discrete assignments.
- Preserve existing human changes.
- Make meaningful, logically grouped commits.
- Never merge into `main` without explicit human approval.
- Never push to Heroku or deploy anywhere.
- Do not push to GitHub without explicit authorization.
- Never expose or commit secrets.
- Do not access production services or databases.
- Do not incur external API costs.
- Codex and the human developer share the same conventional Rails development and test environments.
- Keep temporary agent restrictions outside permanent application architecture.
- Obtain explicit approval before introducing a specialized development mode.
- Prefer the project's existing tooling and Rails conventions.
- Prefer conventional Rails architecture and minimal dependencies.
- Avoid unnecessary abstractions and premature refactoring.
- Preserve existing functionality unless explicitly instructed otherwise.
- Write regression tests for functional changes.
- Run relevant tests and report failures honestly.
- Independently resolve routine local development issues.
- Discuss substantial architectural changes before implementing them.
- Request approval before destructive operations, substantial system changes or major architectural decisions.
- At task completion, report changes, tests, limitations, commits and recommended next steps.

## Local development

- Treat the local development environment as an ordinary
  developer workstation, not a production environment.
- Routine local database reads and writes, migrations,
  test execution, and service startup are authorized.
- Prefer straightforward commands over elaborate
  temporary infrastructure or auditing scripts.
- Do not introduce additional isolation mechanisms
  unless explicitly requested or genuinely necessary.
- Avoid spending disproportionate effort on operational
  safeguards for routine development tasks.
- Request authorization before destructive operations,
  production access, or potentially billable API calls.
