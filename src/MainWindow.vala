/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: elementary Tweaks Developers, 2014-2020
 *                         Pantheon Tweaks Developers, 2020-2026
 */

public class PantheonTweaks.MainWindow : Adw.ApplicationWindow {
    private List<BasePane> panes;

    private Adw.ViewStack view_stack;
    private Adw.Banner unsupported_banner;

    public MainWindow (Adw.Application app) {
        Object (
            application: app
        );
    }

    ~MainWindow () {
        for (unowned List<BasePane> pane = panes; pane != null; pane = panes.first ()) {
            view_stack.remove (pane.data);
            panes.delete_link (pane);
        }
    }

    construct {
        title = _("Pantheon Tweaks");

        panes = new List<BasePane> ();
        panes.append (new Panes.AppearancePane ());
        panes.append (new Panes.FontsPane ());
        panes.append (new Panes.KeyboardPane ());
        panes.append (new Panes.MiscPane ());
        panes.append (new Panes.FilesPane ());
        panes.append (new Panes.TerminalPane ());

        view_stack = new Adw.ViewStack ();

        /*************************************************/
        /* Sidebar                                       */
        /*************************************************/
        var sidebar_header = new Adw.HeaderBar () {
            show_start_title_buttons = true,
            show_title = false
        };

        var sidebar_content = new Adw.ViewSwitcherSidebar () {
            stack = view_stack
        };

        panes.foreach ((pane) => {
            var view_stack_page = view_stack.add_titled_with_icon (
                pane,
                pane.name,
                pane.title,
                pane.icon_name
            );

            if (pane.section_title != null) {
                view_stack_page.starts_section = true;
                view_stack_page.section_title = pane.section_title;
            }
        });

        var sidebar_view = new Adw.ToolbarView () {
            content = sidebar_content
        };
        sidebar_view.add_top_bar (sidebar_header);

        var sidebar = new Adw.NavigationPage (sidebar_view, title);

        /*************************************************/
        /* Main Content                                  */
        /*************************************************/
        var content_header = new Adw.HeaderBar () {
            show_end_title_buttons = true,
            show_title = false
        };

        string banner_title = _("This application does not support changing preferences of your desktop environment");

        unowned string? desktop_environment = Environment.get_variable ("XDG_CURRENT_DESKTOP");
        if (desktop_environment != null) {
            /// TRANSLATORS: The “%s” contains a desktop environment name where the app running, e.g. GNOME
            banner_title = _("This application does not support changing preferences of %s").printf (desktop_environment);
        }

        unsupported_banner = new Adw.Banner (banner_title);

        var content_box = new Gtk.CenterBox () {
            vexpand = true,
            orientation = Gtk.Orientation.VERTICAL,
            start_widget = unsupported_banner,
            center_widget = view_stack
        };

        var content_view = new Adw.ToolbarView () {
            content = content_box
        };
        content_view.add_top_bar (content_header);

        var main_content = new Adw.NavigationPage (content_view, title);

        /*************************************************/
        /* Split View                                    */
        /*************************************************/
        var split_view = new Adw.NavigationSplitView () {
            sidebar = sidebar,
            content = main_content
        };

        var breakpoint = new Adw.Breakpoint (
            new Adw.BreakpointCondition.length (Adw.BreakpointConditionLengthType.MAX_WIDTH, 800, Adw.LengthUnit.SP)
        );
        breakpoint.add_setter (split_view, "collapsed", true);
        add_breakpoint (breakpoint);

        sidebar_content.activated.connect (() => {
            split_view.show_content = true;
        });

        content = split_view;

        width_request = 360;
        height_request = 480;
    }

    public void load () {
        if (!Util.is_on_pantheon ()) {
            unsupported_banner.revealed = true;

            // Prevent Tweaks from breaking preferences on other DEs
            return;
        }

        panes.foreach ((pane) => {
            bool ret = pane.load ();
            if (!ret) {
                Dialog.show_error_dialog (
                    _("Failed to Load %s Preference").printf (pane.title),
                    _("Make sure your Pantheon desktop installation is up to date and not incomplete.")
                );

                // continue to the next pane
                return;
            }
        });
    }
}
