---
title: Event triggering
---

# Event triggering

Your code triggers events by a local name, and the `EventConfig` model maps
that name to the event slug on the Bitcaster server. The mapping is stored in
the database, so a slug can change without a new deployment.

Events are triggered on the configured `PROJECT` and `APPLICATION`.

## Example usage

### Map a local name to a remote event

Add an **Event config** from the Django admin, or create it in code:

```python
from bitcaster_django.models import EventConfig

EventConfig.objects.create(local_name="signup", remote_event_slug="user-signup")
```

To ship the mapping with your project, use a data migration:

```python
from django.db import migrations


def create_events(apps, schema_editor):
    EventConfig = apps.get_model("bitcaster_django", "EventConfig")
    EventConfig.objects.get_or_create(
        local_name="signup", defaults={"remote_event_slug": "user-signup"}
    )


class Migration(migrations.Migration):
    dependencies = [
        ("myapp", "0001_initial"),
        ("bitcaster_django", "0001_initial"),
    ]
    operations = [migrations.RunPython(create_events, migrations.RunPython.noop)]
```

### Trigger the event

```python
from bitcaster_django.client import Client

Client().trigger_event("signup", context={"username": "alice"})
```

The values in `context` are available to the message templates in Bitcaster.

### Trigger after the transaction commits

Inside a transaction, wait for the commit so that no notification is sent for
data that is rolled back:

```python
from django.db import transaction

from bitcaster_django.client import Client


def place_order(order):
    with transaction.atomic():
        order.save()
        transaction.on_commit(
            lambda: Client().trigger_event("order-placed", context={"order": str(order.pk)})
        )
```

### Handle errors

Unlike the user synchronisation, `trigger_event()` does not hide errors. A
local name with no `EventConfig` raises `Http404`, which becomes a "not found"
page if a view does not catch it:

```python
import logging

from django.http import Http404

from bitcaster_django.client import Client

logger = logging.getLogger(__name__)


def notify_signup(username):
    try:
        Client().trigger_event("signup", context={"username": username})
    except Http404:
        logger.error("the 'signup' event is not mapped to a Bitcaster event")
    except Exception:
        logger.exception("unable to notify the signup of %s", username)
```

## Next steps

* [Trigger an event for some users only](advanced-clients.md)
* [Configuration reference](../usage.md#configuration)
