# SPDX-FileCopyrightText: Freya Bruhin (The Compiler) <mail@qutebrowser.org>
#
# SPDX-License-Identifier: GPL-3.0-or-later

import pytest

from qutebrowser.qt.core import QUrl
from qutebrowser.browser import browsertab


class TestAction:

    def test_run_string_valid(self, qtbot, web_tab):
        url_1 = QUrl("qute://testdata/data/backforward/1.txt")
        url_2 = QUrl("qute://testdata/data/backforward/2.txt")

        with qtbot.wait_signal(web_tab.load_finished):
            web_tab.load_url(url_1)
        with qtbot.wait_signal(web_tab.load_finished):
            web_tab.load_url(url_2)

        assert web_tab.url() == url_2
        with qtbot.wait_signal(web_tab.load_finished):
            web_tab.action.run_string("Back")
        assert web_tab.url() == url_1

    @pytest.mark.parametrize("member", ["blah", "PermissionUnknown"])
    def test_run_string_invalid(self, qtbot, web_tab, member):
        with pytest.raises(
            browsertab.WebTabError,
            match=f"{member} is not a valid web action!",
        ):
            web_tab.action.run_string(member)


class TestHistory:

    def test_clear_drops_back_forward(self, qtbot, web_tab):
        """history.clear() must drop back/forward entries but keep current.

        Guards against the pollution caused by :tab-unload/:tab-load on
        WebEngine, where load_items can't restore multi-entry history and
        every cycle appends to the existing stack.
        """
        urls = [
            QUrl("qute://testdata/data/backforward/1.txt"),
            QUrl("qute://testdata/data/backforward/2.txt"),
            QUrl("qute://testdata/data/backforward/3.txt"),
        ]
        for url in urls:
            with qtbot.wait_signal(web_tab.load_finished):
                web_tab.load_url(url)

        assert len(web_tab.history) == 3
        assert web_tab.history.can_go_back()

        web_tab.history.clear()

        assert len(web_tab.history) == 1
        assert web_tab.url() == urls[-1]
        assert not web_tab.history.can_go_back()
        assert not web_tab.history.can_go_forward()
