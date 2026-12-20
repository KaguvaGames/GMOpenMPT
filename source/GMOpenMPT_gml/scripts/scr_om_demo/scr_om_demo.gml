// The demo's buttons, sliders and texts. The pages are in scr_om_pages, the autotest in scr_om_tests.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the Android and iOS scripts turn it on: there are no environment variables
#macro Autotest:DEMO_AUTOTEST true // the configuration Autotest does too
#macro DEMO_BACK #12161f
#macro DEMO_PANEL #1b2230
#macro DEMO_LINE #2d3850
#macro DEMO_TEXT #e8eef8
#macro DEMO_SOFT #8b9ab5
#macro DEMO_HOT #ffb454
#macro DEMO_COOL #5cc8ff
#macro DEMO_GOOD #7bdc9a
#macro DEMO_BAD #ff7a7a

/// @param {Real} _size height of the letters' line in pixels
function demo_text(_x, _y, _text, _color = DEMO_TEXT, _size = 24, _align = fa_left)
{
    draw_set_font(fnt_om);
    draw_set_halign(_align);
    var _s = _size / 32;
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color)
{
    draw_rectangle_color(_x, _y, _x + _w - 1, _y + _h - 1, _color, _color, _color, _color, false);
}
function demo_round(_x, _y, _w, _h, _color, _r = 12)
{
    draw_roundrect_color_ext(_x, _y, _x + _w - 1, _y + _h - 1, _r, _r, _color, _color, false);
}
function demo_dot(_x, _y, _r, _color) { draw_circle_color(_x, _y, _r, _color, _color, false); }
function demo_mouse_in(_x, _y, _w, _h)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
}
/// A button: true when it was clicked or touched just now
function demo_button(_x, _y, _w, _h, _text, _lit = false, _size = 24)
{
    var _over = demo_mouse_in(_x, _y, _w, _h);
    demo_round(_x, _y, _w, _h, _lit ? #2c6e93 : (_over ? #35435f : #27324a));
    demo_text(_x + _w / 2, _y + _h / 2 - _size * 0.68, _text, _lit ? c_white : DEMO_TEXT, _size, fa_center);
    return _over && mouse_check_button_pressed(mb_left) && !obj_om_app.autotest;
}
/// A slider. Returns the value it has now
function demo_slider(_key, _x, _y, _w, _name, _value, _low, _high, _digits = 2)
{
    static _held = "";
    if (!mouse_check_button(mb_left)) _held = "";
    if (mouse_check_button_pressed(mb_left) && demo_mouse_in(_x - 10, _y, _w + 20, 56) && !obj_om_app.autotest) _held = _key;
    if (_held == _key) _value = lerp(_low, _high, clamp((device_mouse_x_to_gui(0) - _x) / _w, 0, 1));
    var _at = _x + _w * clamp((_value - _low) / (_high - _low), 0, 1);
    demo_text(_x, _y, _name, DEMO_SOFT, 20);
    demo_text(_x + _w, _y, string_format(_value, 1, _digits), DEMO_TEXT, 20, fa_right);
    demo_round(_x, _y + 36, _w, 8, DEMO_LINE, 6);
    demo_round(_x, _y + 36, max(8, _at - _x), 8, DEMO_COOL, 6);
    demo_dot(_at, _y + 40, 11, c_white);
    return _value;
}
/// 0:07
function demo_clock(_seconds)
{
    var _s = max(0, floor(_seconds));
    var _r = _s mod 60;
    return string(_s div 60) + ":" + (_r < 10 ? "0" : "") + string(_r);
}
/// A color for each channel or instrument
function demo_color(_index, _light = 220) { return make_color_hsv((_index * 37 + 140) mod 255, 130, _light); }

/// draw_triangle_color leaves holes on iPhones (2024.14), a primitive does not
function demo_triangle(_x1, _y1, _x2, _y2, _x3, _y3, _c1, _c2, _c3)
{
    draw_primitive_begin(pr_trianglefan);
    draw_vertex_color(_x1, _y1, _c1, draw_get_alpha());
    draw_vertex_color(_x2, _y2, _c2, draw_get_alpha());
    draw_vertex_color(_x3, _y3, _c3, draw_get_alpha());
    draw_primitive_end();
}
