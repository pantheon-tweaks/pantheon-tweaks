/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: elementary Tweaks Developers, 2014-2020
 *                         Pantheon Tweaks Developers, 2020-2026
 */

public class PantheonTweaks.MainWindow : Adw.ApplicationWindow {
    private unowned string desktop_environment;
    private Adw.ViewStack view_stack;
    private Adw.ToastOverlay content_overlay;
    private Adw.Banner unsupported_banner;
    private Gtk.Button reset_button;
    private Adw.ToolbarView content_view;

    private struct PaneInfo {
        public BasePane child;
        public string name;
        public string title;
        public string icon_name;
        public string? section_title;
    }
    private static PaneInfo[] panes = {
        PaneInfo () {
            child         = new Panes.AppearancePane (),
            name          = "appearance",
            title         = N_("Appearance"),
            icon_name     = "preferences-desktop",
            section_title = N_("General"),
        },
        PaneInfo () {
            child         = new Panes.FontsPane (),
            name          = "fonts",
            title         = N_("Fonts"),
            icon_name     = "preferences-desktop-font",
            section_title = null,
        },
        PaneInfo () {
            child         = new Panes.MiscPane (),
            name          = "misc",
            title         = N_("Miscellaneous"),
            icon_name     = "application-x-addon",
            section_title = null,
        },
        PaneInfo () {
            child         = new Panes.FilesPane (),
            name          = "files",
            title         = N_("Files"),
            icon_name     = "system-file-manager",
            section_title = N_("Applications"),
        },
        PaneInfo () {
            child         = new Panes.TerminalPane (),
            name          = "terminal",
            title         = N_("Terminal"),
            icon_name     = "utilities-terminal",
            section_title = null,
        },
    };

    public MainWindow (Adw.Application app) {
        Object (
            application: app
        );
    }

    construct {
        title = _("Pantheon Tweaks");

        desktop_environment = Environment.get_variable ("XDG_CURRENT_DESKTOP");

        view_stack = new Adw.ViewStack ();

        content_overlay = new Adw.ToastOverlay () {
            child = view_stack
        };

        /*************************************************/
        /* Sidebar                                       */
        /*************************************************/
        var sidebar_header = new Adw.HeaderBar () {
            show_start_title_buttons = true
        };

        var sidebar_content = new Adw.ViewSwitcherSidebar () {
            stack = view_stack
        };

        foreach (unowned var pane in panes) {
            var page = view_stack.add_titled_with_icon (
                pane.child,
                pane.name,
                _(pane.title),
                pane.icon_name
            );

            if (pane.section_title != null) {
                page.starts_section = true;
                page.section_title = _(pane.section_title);
            }
        }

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

        unsupported_banner = new Adw.Banner (
            _("This application does not support your desktop environment “%s”").printf (desktop_environment)
        );

        var content_box = new Gtk.CenterBox () {
            vexpand = true,
            orientation = Gtk.Orientation.VERTICAL,
            start_widget = unsupported_banner,
            center_widget = content_overlay
        };

        reset_button = new Gtk.Button.with_label (_("Reset to Default")) {
            sensitive = false
        };

        var bottom_bar = new Gtk.ActionBar ();
        bottom_bar.pack_end (reset_button);

        content_view = new Adw.ToolbarView () {
            content = content_box
        };
        content_view.add_top_bar (content_header);
        content_view.add_bottom_bar (bottom_bar);

        var main_content = new Adw.NavigationPage (content_view, title);

        reset_button.clicked.connect (on_click_reset);

        view_stack.bind_property ("visible_child", reset_button, "sensitive", BindingFlags.DEFAULT,
            (_, _visible_child, ref _sensitive) => {
                _sensitive.set_boolean (((BasePane) _visible_child.get_object ()).is_load_success);
                return true;
            },
            (BindingTransformFunc) null
        );

        /*************************************************/
        /* Split View                                    */
        /*************************************************/
        var split_view = new Adw.NavigationSplitView () {
            sidebar = sidebar,
            content = main_content
        };

        content = split_view;
    }

    public void load () {
        if (desktop_environment != "Pantheon") {
            unsupported_banner.revealed = true;

            // Prevent Tweaks from breaking preferences on other DEs
            return;
        }

        foreach (unowned var pane in panes) {
            bool ret = pane.child.load ();
            if (!ret) {
                Dialog.show_error_dialog (
                    _("Failed to Load %s Preference").printf (_(pane.title)),
                    _("Make sure your Pantheon desktop installation is up to date and not incomplete.")
                );

                return;
            }
        }
    }

    private void on_click_reset () {
        var reset_confirm_dialog = new Granite.MessageDialog.with_image_from_icon_name (
            _("Reset to Default?"),
            _("All settings in this pane will be restored to the factory defaults. This action can't be undone."),
            "dialog-warning", Gtk.ButtonsType.CANCEL
        ) {
            modal = true,
            transient_for = this
        };

        var accept_button = reset_confirm_dialog.add_button (_("Reset"), Gtk.ResponseType.ACCEPT);
        accept_button.add_css_class (Granite.CssClass.DESTRUCTIVE);

        reset_confirm_dialog.response.connect ((response_id) => {
            if (response_id != Gtk.ResponseType.ACCEPT) {
                reset_confirm_dialog.destroy ();
                return;
            }

            ((BasePane) view_stack.visible_child).do_reset ();
            reset_confirm_dialog.destroy ();
            show_toast (N_("Reset settings successfully"));
        });

        reset_confirm_dialog.present ();
    }

    private void show_toast (string message) {
        var toast = new Adw.Toast (_(message));
        content_overlay.add_toast (toast);
    }
}
