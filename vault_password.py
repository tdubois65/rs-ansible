#!/usr/bin/env python

import os

# TODO: Retrieve from password safe
print(os.environ.get('VAULT_PASSWORD', ''))
