# SPDX-FileCopyrightText: Freya Bruhin (The Compiler) <mail@qutebrowser.org>
#
# SPDX-License-Identifier: GPL-3.0-or-later

import pytest
import pytest_bdd as bdd
bdd.scenarios('tabunload.feature')


@pytest.fixture(autouse=True)
def clean_up_unloaded(quteproc):
    """Don't leak session.lazy_restore or unloaded tabs into other tests.

    "I clean up open tabs" reuses the current tab, which might be unloaded.
    """
    yield
    quteproc.set_setting('session.lazy_restore', 'false')
    # Not about:blank, as the next test waits for that to load.
    quteproc.open_url('data:text/plain,cleanup', new_tab=True)
    quteproc.send_cmd(':tab-only --pinned close')


@bdd.when("I wait until the placeholder is loaded")
def wait_for_placeholder(quteproc):
    quteproc.wait_for(
        message="load status for * url='qute://unloaded*'>: LoadStatus.success")
