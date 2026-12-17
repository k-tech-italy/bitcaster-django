---
title: Automatic client setup
---

# Automatic client setup

The [bitcaster-sdk](https://github.com/bitcaster-io/bitcaster-sdk) client is
initialized when Django starts, from the `BITCASTER` settings dictionary or
the `BITCASTER_*` environment variables. The `Client` facade shares it across
threads, so you can use the facade anywhere in your code.

## Example usage

### Configure the client in the settings

```python
BITCASTER = {
    "BAE": "https://<token>@<host>/api/o/<organization>/",
    "PROJECT": "myprj",
    "APPLICATION": "myapp",
}
```

### Configure the client from the environment

To keep the token out of your code, leave the keys out of the settings and
set the environment variables instead:

```bash
export BITCASTER_BAE="https://<token>@<host>/api/o/<organization>/"
export BITCASTER_PROJECT_SLUG="myprj"
export BITCASTER_APPLICATION="myapp"
```

### Check the connection

From `python manage.py shell`:

```python
from bitcaster_django.client import Client

Client().sdk.ping()
```

The call returns the server information, or raises an exception when the
server cannot be reached or rejects the token.

### Avoid blocking on Bitcaster

The default client waits for each response. With the asynchronous client,
requests run on a background thread and calls return a
`concurrent.futures.Future`:

```python
BITCASTER = {
    ...
    "CLIENT": "bitcaster_sdk.async_client.AsyncClient",
}
```

```python
from bitcaster_django.client import Client

future = Client().trigger_event("signup", context={"username": "alice"})

# only if you need the outcome: this waits for the response
future.result(timeout=10)
```

Errors are raised by `future.result()`, not by the call itself.

### Use your own client class

`CLIENT` accepts any subclass of the sdk clients, for example to log every
triggered event:

```python
# myproject/bitcaster.py
import logging

from bitcaster_sdk.client import Client

logger = logging.getLogger(__name__)


class LoggingClient(Client):
    def trigger_event(self, event, *args, **kwargs):
        logger.info("triggering %s", event)
        return super().trigger_event(event, *args, **kwargs)
```

```python
BITCASTER = {
    ...
    "CLIENT": "myproject.bitcaster.LoggingClient",
}
```

## Next steps

* [All the configuration keys](../usage.md#configuration)
* [Trigger your first event](event-triggering.md)
* [Validate the configuration](system-checks.md)
