---
title: Features
---

# Features

This page is for developers evaluating bitcaster-django or looking for the
right tool for a task. It summarises what the app does; each section links to
the details in [Getting started](usage.md).

| Feature | What it gives you | Enabled |
|---|---|---|
| [Automatic client setup](#automatic-client-setup) | A ready-to-use sdk client, built from your settings | Always |
| [Event triggering](#event-triggering) | Remote events triggered by a local name | Always |
| [User synchronisation](#user-synchronisation) | Bitcaster members aligned with your Django users | By default (`SYNC_USERS`) |
| [Django group targeting](#django-group-targeting) | Notifications for the members of a Django group | With user synchronisation |
| [User management API](#user-management-api) | Explicit calls to manage Bitcaster users | Always |
| [Advanced clients](#advanced-clients) | Events triggered for given usernames or groups only | Opt-in (`CLIENT`) |
| [Runtime configuration](#runtime-configuration) | Settings changed without a restart | Opt-in (`constance` extra) |
| [System checks](#system-checks) | Misconfiguration reported by `manage.py check` | Always |

## Automatic client setup

The [bitcaster-sdk](https://github.com/bitcaster-io/bitcaster-sdk) client is
initialized when Django starts, from the `BITCASTER` settings dictionary or
the `BITCASTER_*` environment variables. The `Client` facade shares it across
threads, so you can use the facade anywhere in your code.

The `CLIENT` setting selects the sdk client class: blocking (the default),
asynchronous, or your own subclass.

See [Configuration](usage.md#configuration).

## Event triggering

Your code triggers events by a local name, and the `EventConfig` model maps
that name to the event slug on the Bitcaster server:

```python
from bitcaster_django.client import Client

Client().trigger_event("signup", context={"username": user.username})
```

The mapping is stored in the database and editable from the Django admin, so a
slug can change without a new deployment.

See [Triggering events](usage.md#triggering-events).

## User synchronisation

Signal handlers on your `AUTH_USER_MODEL` mirror each Django user to the
configured Bitcaster application:

| Django | Bitcaster |
|---|---|
| User created or saved | User registered, or its membership updated |
| `is_active` changed and saved | Membership activated or suspended |
| Groups changed | Group pks updated in the membership custom fields |
| User deleted | Application membership deleted |

Users with an email address can also be subscribed to a distribution list
(`DISTRIBUTION_LIST`). Errors while talking to Bitcaster are logged and never
prevent a Django user from being saved or deleted.

Bulk operations such as `QuerySet.update()` are not synchronised. See
[User synchronisation](usage.md#user-synchronisation) for this and the other
known limitations.

## Django group targeting

Each synchronised membership carries the pks of the user's Django groups.
Bitcaster filters can match them, so a notification can reach the members of
one group without a dedicated distribution list.

See [Targeting Django groups with Bitcaster filters](usage.md#targeting-django-groups-with-bitcaster-filters).

## User management API

When you need explicit control, the `Client` facade exposes:

* `register_user()` and `unregister_user()` for membership of the configured
  application;
* `add_user()`, `update_user()` and `delete_user()` for users of the
  organization.

See [Managing users](usage.md#managing-users).

## Advanced clients

The optional clients in `bitcaster_django.advanced`, sync and async, add
helpers that trigger an event for some of its recipients only:

* `trigger_for_users()` takes a list of usernames;
* `trigger_for_groups()` takes a list of Django group pks.

Both raise `ValueError` when there are no recipients, so an empty list never
turns into a message to everyone.

See [Advanced clients](usage.md#advanced-clients).

## Runtime configuration

With the `constance` extra, settings such as the endpoint, project,
application and distribution list can be edited through
[django-constance](https://django-constance.readthedocs.io/). The sdk client
is reinitialized when one of them changes, with no restart.

See [Runtime configuration with django-constance](usage.md#runtime-configuration-with-django-constance).

## System checks

`python manage.py check` validates the `BITCASTER` configuration:

| Check | Reported when |
|---|---|
| `bitcaster_django.E001` | `BAE` is not configured |
| `bitcaster_django.E002` | `BAE` is not a valid endpoint URL |
| `bitcaster_django.E003` | `CLIENT` cannot be imported or is not an sdk client class |
| `bitcaster_django.E004` | `PROJECT` is missing while `SYNC_USERS` is enabled |
| `bitcaster_django.E005` | `APPLICATION` is missing while `SYNC_USERS` is enabled |
| `bitcaster_django.W001` | The `BITCASTER` dictionary contains an unknown key |

## Next steps

* [Install bitcaster-django](index.md#installation)
* [Configure and use it](usage.md)
* [Try every feature in the demo application](demo.md)
