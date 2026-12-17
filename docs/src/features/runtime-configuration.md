---
title: Runtime configuration
---

# Runtime configuration

With the `constance` extra, settings such as the endpoint, project,
application and distribution list can be edited through
[django-constance](https://django-constance.readthedocs.io/), without a new
deployment. `DEBUG` and the other options forwarded to the sdk client are the
exception: they are read from the settings only.

## Example usage

### Enable runtime configuration

Install the extra:

```bash
pip install "bitcaster-django[constance]"
```

Then declare the keys to manage, each prefixed with `BITCASTER_`:

```python
INSTALLED_APPS = [
    ...
    "constance",
    "bitcaster_django",
]

CONSTANCE_BACKEND = "constance.backends.database.DatabaseBackend"

CONSTANCE_CONFIG = {
    "BITCASTER_BAE": ("", "Bitcaster Application Endpoint"),
    "BITCASTER_PROJECT": ("", "Bitcaster project slug"),
    "BITCASTER_APPLICATION": ("", "Bitcaster application slug"),
    "BITCASTER_DISTRIBUTION_LIST": ("", "Distribution list for synced users"),
}
```

An empty value falls back to the `BITCASTER` settings dictionary. Finally,
create the constance table:

```bash
python manage.py migrate
```

### Change a value

Use the **Config** page of the Django admin, or set the value in code:

```python
from constance import config

config.BITCASTER_PROJECT = "another-project"
```

### Pause the user synchronisation

Declare `SYNC_USERS` with the default to apply, then switch it off when needed,
for example during a large import:

```python
CONSTANCE_CONFIG = {
    ...
    "BITCASTER_SYNC_USERS": (True, "Keep Bitcaster users aligned"),
}
```

```python
from constance import config

config.BITCASTER_SYNC_USERS = False
```

## Changes and running processes

A new project, application, distribution list or `SYNC_USERS` value is read at
the next call, in every process.

The sdk client itself is built from `BAE` and `CLIENT`. When one of these
changes, it is rebuilt in the process that saved the value only. If your site
runs several worker processes, restart them after changing the endpoint.

## Next steps

* [Configuration resolution order](../usage.md#runtime-configuration-with-django-constance)
* [Try it in the demo application](../demo.md#runtime-configuration-django-constance)
