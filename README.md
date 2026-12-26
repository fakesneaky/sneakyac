# sneakyac

Open-source anti-cheat resource for FiveM, licensed under GPL-3.0-or-later.

## Installation

1. Download or clone this repository into your server's `resources/sneakyac` directory.
2. Configure `sneakyac.cfg` and adjust the identifiers and permissions in `sneakyac_permissions.cfg` for your server.
3. Add the following to `server.cfg`, after starting the default `chat` resource:

```cfg
exec @sneakyac/sneakyac.cfg
exec @sneakyac/sneakyac_permissions.cfg
ensure sneakyac
```

## Configuration

- `sneakyac.cfg`: detection settings, filters, allowed entity models and optional Discord webhook.
- `sneakyac_permissions.cfg`: ACE permissions and principal assignments.
- `reload [module]`: reload configuration and permissions; modules include `entities`, `explosion`, `chat` and `ptfx`.

Project events, configuration keys and permission names use the `sneakyac` namespace. Existing integrations must use the new names.

## License

Distributed under the GNU General Public License, version 3 or any later version.

