# Workspace instructions

When looking for `AGENTS.md` instructions, read only `./AGENTS.md` in the current working directory, if it exists. Do not search for, open, or read `AGENTS.md` files in parent or ancestor directories, including in a batch with other commands. If the current working directory has no `AGENTS.md`, proceed without a local instruction file.

# Code standards
Use **conventional commits** to commit all changes. Commit every set of changes as soon as it is complete (one logical change per commit), e.g. `feat: add state overrides for 1936 world`.

Add no excessive information in your code. If you believe that your code is self-explanatory enough, do not add unnecessary comments on it. For example, this is a bad comment:
```rust
/// Parsed command line.
#[derive(Debug, Default, Clone)]
pub struct Options {
    pub target: Option<PathBuf>,
    pub pid: Option<u32>,
    pub verbose: bool,
    pub no_color: bool,
    pub ascii: bool,
    pub show_help: bool,
    pub show_version: bool,
}
```

This is a good comment:
```rust
impl Distro {
    /// Reads `/etc/os-release`; never fails.
    pub fn detect() -> Self {
        let fields = read_os_release();
        let get = |key: &str| {
            fields
                .iter()
                .find(|(k, _)| k == key)
                .map(|(_, v)| v.clone())
                .unwrap_or_default()
        };
        let id = get("ID");
        let name = {
            let pretty = get("PRETTY_NAME");
            if pretty.is_empty() {
                if id.is_empty() {
                    "this system".to_string()
                } else {
                    id.clone()
                }
            } else {
                pretty
            }
        };
        let family = family_of(&id, &get("ID_LIKE"));
        Distro { id, name, family }
    }
```