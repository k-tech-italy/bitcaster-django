---
title: User management API
---

# User management API

When you need explicit control, for example with
[user synchronisation](user-synchronisation.md) turned off, the `Client`
facade exposes calls at two levels:

| Level | Methods | User identified by |
|---|---|---|
| Configured application | `register_user()`, `unregister_user()` | Username |
| Organization | `add_user()`, `update_user()`, `delete_user()` | Email |

## Example usage

### Manage the members of the application

```python
from bitcaster_django.client import Client

client = Client()

# create the user if missing, and make it a member
client.register_user("alice", "Alice", "Smith", "alice@example.com")

# suspend the membership
client.register_user("alice", "Alice", "Smith", "alice@example.com", active=False)

# delete the membership
client.unregister_user("alice")
```

### Store custom fields on the membership

```python
client.register_user(
    "alice",
    "Alice",
    "Smith",
    "alice@example.com",
    custom_fields={"department": "sales"},
)
```

When user synchronisation is enabled, it sends its own custom fields
(`groups`) each time the user is saved.

### Manage the users of the organization

```python
client.add_user("bob@example.com", "Bob", "Jones")
client.update_user("bob@example.com", "Robert", "Jones")
client.delete_user("bob@example.com")
```

`delete_user()` returns the HTTP response and does not raise an exception when
the server refuses the request, so check the result:

```python
client.delete_user("bob@example.com").raise_for_status()
```

### Use the helper class

`BitcasterUserMixin` wraps the creation and deletion of one user:

```python
from bitcaster_django.mixins import BitcasterUserMixin

bitcaster_user = BitcasterUserMixin("bob@example.com")
bitcaster_user.create()
bitcaster_user.delete()
```

## Next steps

* [Managing users](../usage.md#managing-users)
* [Using the sdk directly](../usage.md#using-the-sdk-directly)
