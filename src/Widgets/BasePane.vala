/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: elementary Tweaks Developers, 2014-2020
 *                         Pantheon Tweaks Developers, 2020-2026
 */

public abstract class PantheonTweaks.BasePane : Adw.Bin {
    public signal void show_toast (string message);

    public abstract bool load ();
    public abstract void do_reset ();

    public string title { get; construct set; }
    public Icon icon { get; construct set; }
    public string description { get; construct set; }

    public bool is_load_success { get; protected set; }
    protected Granite.Box content_area;

    protected BasePane () {
    }

    construct {
        var header_icon = new Gtk.Image.from_gicon (icon) {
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

        bind_property ("icon", header_icon, "gicon", BindingFlags.DEFAULT);

        bind_property ("title", title_label, "label", BindingFlags.DEFAULT);
        bind_property ("description", title_label, "secondary_text", BindingFlags.DEFAULT);

        bind_property ("is_load_success", content_area, "sensitive", BindingFlags.DEFAULT | BindingFlags.SYNC_CREATE);

        var toolbar_view = new Adw.ToolbarView () {
            content = content_scrolled,
            top_bar_style = Adw.ToolbarStyle.RAISED
        };
        toolbar_view.add_top_bar (header_clamp);

        child = toolbar_view;
    }
}
