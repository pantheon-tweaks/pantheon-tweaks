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

    protected bool is_load_success { get; protected set; }
    protected Granite.Box content_area;

    protected BasePane () {
        Object (
        );
    }

    construct {
        is_load_success = false;

        var header_icon = new Gtk.Image.from_gicon (icon);

        var title_label = new Granite.HeaderLabel (title) {
            secondary_text = description,
        };

        var header_area = new Granite.Box (Gtk.Orientation.HORIZONTAL) {
            hexpand = true
        };
        header_area.append (header_icon);
        header_area.append (title_label);

        content_area = new Granite.Box (Gtk.Orientation.VERTICAL) {
            vexpand = true,
            hexpand = true
        };

        orientation = Gtk.Orientation.VERTICAL;

        append (header_area);
        append (content_area);

        // Can't bind to this's sensitive property because the end title buttons is also included
        bind_property ("is_load_success", content_area, "sensitive", BindingFlags.DEFAULT | BindingFlags.SYNC_CREATE);
    }
}
