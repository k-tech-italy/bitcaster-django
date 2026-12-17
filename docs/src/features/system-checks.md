---
title: System checks
---

# System checks

The `BITCASTER` configuration is validated by the Django system check
framework, so mistakes show up before the first event is triggered:

| Check | Reported when |
|---|---|
| `bitcaster_django.E001` | `BAE` is not configured |
| `bitcaster_django.E002` | `BAE` is not a valid endpoint URL |
| `bitcaster_django.E003` | `CLIENT` cannot be imported or is not an sdk client class |
| `bitcaster_django.E004` | `PROJECT` is missing while `SYNC_USERS` is enabled |
| `bitcaster_django.E005` | `APPLICATION` is missing while `SYNC_USERS` is enabled |
| `bitcaster_django.W001` | The `BITCASTER` dictionary contains an unknown key |

The checks do not contact the server. To test the connection, see
[Check the connection](client-setup.md#check-the-connection).

## Example usage

### Check the configuration

```bash
python manage.py check --tag bitcaster
```

With a missing project, for example, the output is:

```text
SystemCheckError: System check identified some issues:

ERRORS:
?: (bitcaster_django.E004) Bitcaster PROJECT is not configured but user synchronisation (SYNC_USERS) is enabled.
	HINT: Set BITCASTER = {"PROJECT": "<slug>"} in your settings, set the BITCASTER_PROJECT_SLUG environment variable, or disable SYNC_USERS.

System check identified 1 issue (0 silenced).
```

### Fail the build on warnings

Warnings do not fail the command by default. In a CI pipeline, use:

```bash
python manage.py check --tag bitcaster --fail-level WARNING
```

### Silence a warning

Keys that bitcaster-django does not know are still forwarded to the sdk client,
so `W001` can be intentional. For example, `TIMEOUT` sets the maximum duration
of each request, in seconds:

```python
BITCASTER = {
    ...
    "TIMEOUT": 10,
}

SILENCED_SYSTEM_CHECKS = ["bitcaster_django.W001"]
```

## Next steps

* [Configuration reference](../usage.md#configuration)
