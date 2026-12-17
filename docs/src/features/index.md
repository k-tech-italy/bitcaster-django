---
title: Features
---

# Features

This page is for developers evaluating bitcaster-django or looking for the
right tool for a task. Each feature has its own page with example usage.

| Feature | What it gives you | Enabled |
|---|---|---|
| [Automatic client setup](client-setup.md) | A ready-to-use sdk client, built from your settings | Always |
| [Event triggering](event-triggering.md) | Remote events triggered by a local name | Always |
| [User synchronisation](user-synchronisation.md) | Bitcaster members aligned with your Django users | By default (`SYNC_USERS`) |
| [Django group targeting](group-targeting.md) | Notifications for the members of a Django group | With user synchronisation |
| [User management API](user-management.md) | Explicit calls to manage Bitcaster users | Always |
| [Advanced clients](advanced-clients.md) | Events triggered for given usernames or groups only | Opt-in (`CLIENT`) |
| [Runtime configuration](runtime-configuration.md) | Settings changed without a deployment | Opt-in (`constance` extra) |
| [System checks](system-checks.md) | Misconfiguration reported by `manage.py check` | Always |

## Next steps

* [Install bitcaster-django](../index.md#installation)
* [Configure and use it](../usage.md)
* [Try every feature in the demo application](../demo.md)
