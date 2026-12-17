---
title: User synchronisation
---

# User synchronisation

Signal handlers on your `AUTH_USER_MODEL` mirror each Django user to the
configured Bitcaster application. There is nothing to call: save your users
as usual.

| Django | Bitcaster |
|---|---|
| User created or saved | User registered, or its membership updated |
| `is_active` changed and saved | Membership activated or suspended |
| Groups changed | Group pks updated in the membership custom fields |
| User deleted | Application membership deleted |

Errors while talking to Bitcaster are logged and never prevent a Django user
from being saved or deleted.

## Example usage

### Follow a user through its lifecycle

```python
from django.contrib.auth import get_user_model

User = get_user_model()

# registered in Bitcaster as an active member
user = User.objects.create_user("alice", email="alice@example.com")

# membership suspended
user.is_active = False
user.save()

# membership activated again
user.is_active = True
user.save()

# membership deleted
user.delete()
```

### Subscribe users to a distribution list

Users with an email address are also subscribed to the configured list:

```python
BITCASTER = {
    ...
    "DISTRIBUTION_LIST": "mylist",
}
```

### Register the users you already have

Existing users are registered the next time they are saved. To register all
of them at once, save each one from `python manage.py shell`:

```python
from django.contrib.auth import get_user_model

for user in get_user_model().objects.all():
    user.save(update_fields=["is_active"])
```

The same loop is needed after a `QuerySet.update()`, which Django performs
without sending the signals the synchronisation relies on.

### Turn the synchronisation off

```python
BITCASTER = {
    ...
    "SYNC_USERS": False,
}
```

You can still [manage users explicitly](user-management.md).

### Find the failures

Failures are logged with the username by the `bitcaster_django.handlers`
logger. To collect them in a file:

```python
LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "handlers": {
        "bitcaster": {"class": "logging.FileHandler", "filename": "bitcaster.log"},
    },
    "loggers": {
        "bitcaster_django.handlers": {"handlers": ["bitcaster"], "level": "ERROR"},
    },
}
```

With the asynchronous client, request errors stay in the returned future and
are not logged by this logger.

## Next steps

* [Details and known limitations](../usage.md#user-synchronisation)
* [Target the members of a Django group](group-targeting.md)
