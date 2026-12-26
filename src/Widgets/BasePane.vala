/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: elementary Tweaks Developers, 2014-2020
 *                         Pantheon Tweaks Developers, 2020-2026
 */

public abstract class PantheonTweaks.BasePane : Adw.Bin {
    public abstract bool load ();
    protected abstract void do_reset ();

    public string icon_name { get; construct set; }
    public string title { get; construct set; }
    public string description { get; construct set; }
    public string? section_title { get; construct set; default = null; }
    public bool is_load_success { get; protected set; }

    protected Granite.Box content_area;

    private Adw.ToastOverlay content_overlay;

    protected BasePane () {
    }

    construct {
        var header_icon = new Gtk.Image.from_icon_name (icon_name) {
            icon_size = Gtk.IconSize.LARGE
        };

        var title_label = new Granite.HeaderLabel (title) {
            size = Granite.HeaderLabel.Size.H2,
            valign = Gtk.Align.CENTER,
            secondary_text = description
        };

        var header_area = new Granite.Box (Gtk.Orientation.HORIZONTAL, Granite.Box.Spacing.HALF);
        header_area.append (header_icon);
        header_area.append (title_label);
        header_area.add_css_class ("header-area");

        var header_clamp = new Adw.Clamp () {
            child = header_area,
            maximum_size = 600,
            tightening_threshold = 600
        };

        content_area = new Granite.Box (Gtk.Orientation.VERTICAL) {
            vexpand = true,
            hexpand = true
        };
        content_area.add_css_class ("content-area");

        var content_clamp = new Adw.Clamp () {
            child = content_area,
            maximum_size = 600,
            tightening_threshold = 600,
            vexpand = true
        };

        var content_scrolled = new Gtk.ScrolledWindow () {
            child = content_clamp
        };

        content_overlay = new Adw.ToastOverlay () {
            child = content_scrolled
        };

        var reset = new Gtk.Button.with_label (_("Reset to Default"));

        var bottom_bar = new Gtk.ActionBar ();
        bottom_bar.pack_end (reset);

        var toolbar_view = new Adw.ToolbarView () {
            content = content_overlay
        };
        toolbar_view.add_top_bar (header_clamp);
        toolbar_view.add_bottom_bar (bottom_bar);

        child = toolbar_view;

        reset.clicked.connect (on_click_reset);

        bind_property ("icon_name", header_icon, "icon_name", BindingFlags.DEFAULT);
        bind_property ("title", title_label, "label", BindingFlags.DEFAULT);
        bind_property ("description", title_label, "secondary_text", BindingFlags.DEFAULT);

        bind_property ("is_load_success", content_area, "sensitive", BindingFlags.DEFAULT | BindingFlags.SYNC_CREATE);
        bind_property ("is_load_success", reset, "sensitive", BindingFlags.DEFAULT | BindingFlags.SYNC_CREATE);
    }

    private void on_click_reset () {
        var reset_confirm_dialog = new Granite.MessageDialog.with_image_from_icon_name (
            _("Reset to Default?"),
            _("All settings in this pane will be restored to the factory defaults. This action can't be undone."),
            "dialog-warning", Gtk.ButtonsType.CANCEL
        ) {
            modal = true,
            transient_for = (Gtk.Window) get_root ()
        };
        var reset_button = reset_confirm_dialog.add_button (_("Reset"), Gtk.ResponseType.ACCEPT);
        reset_button.add_css_class (Granite.CssClass.DESTRUCTIVE);
        reset_confirm_dialog.response.connect ((response_id) => {
            if (response_id != Gtk.ResponseType.ACCEPT) {
                reset_confirm_dialog.destroy ();
                return;
            }

            do_reset ();
            reset_confirm_dialog.destroy ();
            show_toast (N_("Reset settings successfully"));
        });
        reset_confirm_dialog.present ();
    }

    protected void show_toast (string message) {
        var toast = new Adw.Toast (_(message));
        content_overlay.add_toast (toast);
    }
}
