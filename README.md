# cc-focus-notify

A small public **Claude Code plugin marketplace** containing one plugin: [`focus-notify`](./plugins/focus-notify) — focus-aware desktop notifications for macOS & Linux.

## Quick start

```bash
/plugin marketplace add <your-gh-user>/cc-focus-notify
/plugin install focus-notify@focus-notify-marketplace
```

## Repo layout

```
cc-focus-notify/
├── .claude-plugin/
│   └── marketplace.json          # marketplace manifest (lists plugins)
└── plugins/
    └── focus-notify/
        ├── .claude-plugin/
        │   └── plugin.json       # plugin manifest
        ├── hooks/
        │   └── hooks.json        # Stop + Notification hooks
        ├── scripts/
        │   └── notify.sh         # focus check + notify (mac/linux)
        └── README.md
```

## License

MIT
