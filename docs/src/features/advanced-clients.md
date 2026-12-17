---
title: Advanced clients
---

# Advanced clients

The optional clients in `bitcaster_django.advanced`, sync and async, add
helpers that trigger an event for some of its recipients only:

* `trigger_for_users()` takes a list of usernames;
* `trigger_for_groups()` takes a list of Django group pks.

## Example usage

### Enable an advanced client

```python
BITCASTER = {
    ...
    "CLIENT": "bitcaster_django.advanced.Client",
    # or, to avoid blocking: "bitcaster_django.advanced.AsyncClient"
}
```

### Trigger an event for given users

```python
from bitcaster_django.client import Client

sdk = Client().sdk
sdk.set_domain("myprj", "myapp")

sdk.django.trigger_for_users("user-signup", ["alice", "bob"], context={"plan": "pro"})
```

These helpers belong to the sdk client, not to the facade, so two things
differ from [`Client().trigger_event()`](event-triggering.md):

* you set the project and application with `set_domain()`;
* you pass the event slug defined in Bitcaster, not the local name.

### Use a local event name

To keep using your local names, read the slug from `EventConfig`:

```python
from bitcaster_django.models import EventConfig

event = EventConfig.objects.get(local_name="signup")
sdk.django.trigger_for_users(event.remote_event_slug, ["alice"])
```

### Trigger an event for Django groups

```python
from django.contrib.auth.models import Group

groups = Group.objects.filter(name__in=["managers", "sales"])
sdk.django.trigger_for_groups("report-ready", [group.pk for group in groups])
```

Users in more than one of the groups are listed once.

### Handle an empty list of recipients

Both helpers raise `ValueError` when there are no recipients, so an empty list
never turns into a message to everyone:

```python
try:
    sdk.django.trigger_for_groups("report-ready", [group.pk for group in groups])
except ValueError:
    print("nobody to notify")
```

## Next steps

* [Advanced clients reference](../usage.md#advanced-clients)
* [Target groups with Bitcaster filters instead](group-targeting.md)
