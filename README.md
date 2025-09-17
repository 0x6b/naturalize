# `naturalize`

A CLI that makes your text sound more natural in US English using Apple Intelligence, reading text from stdin (when piped) or clipboard (when run interactively) and outputs an improved version.

## Prerequisites

- macOS Tahoe 26.0 or later
- Xcode 26.0 or later
- Mac that works with Apple Intelligence. See [How to get Apple Intelligence](https://support.apple.com/en-us/121115)
- Apple Intelligence enabled in System Settings

## Usage

```console
$ naturalize --help
OVERVIEW: Improve text to sound more natural in US
English using Apple Intelligence

Reads text from stdin (when piped) or clipboard (when
run interactively) and outputs improved version.

USAGE: naturalize [--temperature <temperature>]

OPTIONS:
  -t, --temperature <temperature>
                          Adjust temperature for more
                          creative (higher) or
                          conservative (lower) output
                          (0.0-1.0) (default: 0.9)
  -h, --help              Show help information.
```

i.e.

```console
$ echo "This text needs some improvement" | naturalize
# Your Input
This text needs some improvement
────────────────────────────────────────────────
# Apple Intelligence Suggestion
This text could use some enhancements.
```

## Building

```bash
$ swift build --confiburation release

# Binary will be located at:
# .build/release/naturalize
```

## License

MIT. See [LICENSE](LICENSE) for details.
