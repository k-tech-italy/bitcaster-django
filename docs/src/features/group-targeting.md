---
title: Django group targeting
---

# Django group targeting

Each [synchronised](user-synchronisation.md) membership carries the pks of the
user's Django groups in its custom fields. Bitcaster filters can match them,
so a notification can reach the members of one group without a dedicated
distribution list.

## Example usage

### Add users to a group

```python
from django.contrib.auth import get_user_model
from django.contrib.auth.models import Group

managers, _ = Group.objects.get_or_create(name="managers")
user = get_user_model().objects.get(username="alice")

user.groups.add(managers)
```

If the pk of the group is 3, the membership of `alice` now has these custom
fields:

```json
{"groups": [3]}
```

Adding from the group side works too, and so does removing:

```python
managers.user_set.add(user)
user.groups.remove(managers)
```

Avoid `managers.user_set.clear()`: Django does not say which users it affects,
so they are not updated. Remove the users by name instead:

```python
managers.user_set.remove(*managers.user_set.all())
```

### Find the pk to use in the filter

The filter is defined on the Bitcaster server and matches the pk, not the name
of the group:

```python
Group.objects.get(name="managers").pk
```

The pk of a group can differ between environments, such as staging and
production, so check it in each one.

## Choose between filters and advanced clients

* Use a Bitcaster filter when the same notification always goes to the same
  group: your code does not need to know about it.
* Use [`trigger_for_groups()`](advanced-clients.md) when your code decides the
  groups each time.

## Next steps

* [Targeting Django groups with Bitcaster filters](../usage.md#targeting-django-groups-with-bitcaster-filters)
