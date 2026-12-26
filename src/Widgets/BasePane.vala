/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: elementary Tweaks Developers, 2014-2020
 *                         Pantheon Tweaks Developers, 2020-2026
 */

public abstract class PantheonTweaks.BasePane : Granite.Box {
    public signal void show_toast (string message);

    public abstract bool load ();
    public abstract void do_reset ();

    public string title { get; construct set; }
    public Icon icon { get; construct set; }
    public string description { get; construct set; }

    protected Granite.Box content_area;

    protected BasePane () {
        // The build fails with "error: unable to chain up to base constructor requiring arguments" without this
        Object (
        );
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

        bind_property ("icon", header_icon, "gicon", BindingFlags.DEFAULT);

        bind_property ("title", title_label, "label", BindingFlags.DEFAULT);
        bind_property ("description", title_label, "secondary_text", BindingFlags.DEFAULT);

        orientation = Gtk.Orientation.VERTICAL;

        append (header_clamp);
        append (content_clamp);
    }
}
