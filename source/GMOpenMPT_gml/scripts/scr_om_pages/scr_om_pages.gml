// The demo's pages. Each has title, step(seconds), draw() and clean().

#macro DEMO_LAYERS [["Pad 1", "Pad 2", "Pad 3"], ["Bass"], ["Kick", "Snare", "Hat"], ["Arpeggio", "Arp echo"], ["Lead", "Lead echo"]]

// ------------------------------------------------------------------------------------------------ the player

/// @param {Real} _which 0 = the .it, 1 = the .mod, 2 = two songs in one file
function DemoPlayerPage(_which) constructor
{
    title = "Player";
    files = ["openmpt_demo/rising_action.it", "openmpt_demo/pocket_rocket.mod", "openmpt_test/songs.it"];
    names = ["Rising Action", "Pocket Rocket", "Two songs"];
    which = -1;
    player = undefined;
    song = 0;
    info = undefined;
    patterns = [];     // pattern number -> rows of cells, read once
    solo = -1;
    tempo = 1; pitch = 1; width = 1; volume = 1;
    subsong = 0;
    shown = [];        // the meters, falling slowly
    levels = buffer_create(256 * 8, buffer_fixed, 4);
    said = "";

    static open = function(_to)
    {
        if (player != undefined) player.destroy();
        player = undefined;
        which = _to;
        song = openmpt_load(files[_to]);
        if (song == 0)
        {
            said = openmpt_last_error();
            return;
        }
        info = openmpt_get_info(song);
        patterns = array_create(info.patterns, undefined);
        shown = array_create(info.channels, 0);
        heads = [];
        for (var _i = 0; _i < info.channels; _i++)
        {
            var _name = openmpt_get_name(song, OpenMPTName.Channel, _i);
            array_push(heads, _name == "" ? "Ch " + string(_i + 1) : _name);
        }
        solo = -1;
        subsong = 0;
        bytes = 0;
        player = new OpenMPTPlayer(song, { loops: -1 });
        openmpt_set_option(song, OpenMPTOption.Tempo, tempo);
        openmpt_set_option(song, OpenMPTOption.Pitch, pitch);
        openmpt_set_option(song, OpenMPTOption.StereoWidth, width);
        player.gain = volume;
        player.play();
    };
    /// The cells of a pattern: an array of rows, each with a text for every channel, "" for an empty one
    static cells = function(_pattern)
    {
        if (_pattern < 0 || _pattern >= array_length(patterns)) return [];
        if (patterns[_pattern] != undefined) return patterns[_pattern];
        var _rows = string_split(openmpt_pattern_text(song, _pattern), "\n", true);
        var _wide = info.channels <= 6;
        for (var _r = 0; _r < array_length(_rows); _r++)
        {
            var _all = string_split(_rows[_r], "\t");
            for (var _c = 0; _c < array_length(_all); _c++)
            {
                if (!_wide) _all[_c] = string_copy(_all[_c], 1, 6);
                if (string_length(string_replace_all(string_replace_all(_all[_c], ".", ""), " ", "")) == 0) _all[_c] = "";
            }
            _rows[_r] = _all;
        }
        patterns[_pattern] = _rows;
        return _rows;
    };
    static step = function(_dt)
    {
        if (player == undefined) return;
        openmpt_get_levels(song, levels);
        buffer_set_used_size(levels, buffer_get_size(levels));
        for (var _i = 0; _i < array_length(shown); _i++)
        {
            var _left = buffer_peek(levels, _i * 8, buffer_f32);
            var _right = buffer_peek(levels, _i * 8 + 4, buffer_f32);
            shown[_i] = max(shown[_i] - _dt * 1.6, player.is_playing() ? max(_left, _right) : 0);
        }
        if (keyboard_check_pressed(vk_space)) toggle();
    };
    static toggle = function()
    {
        if (player.is_playing()) player.pause();
        else player.play();
    };
    static draw = function()
    {
        for (var _i = 0; _i < 3; _i++) if (demo_button(250 + _i * 170, 8, 162, 50, names[_i], which == _i, 22)) open(_i);
        title = "";
        if (player == undefined)
        {
            demo_text(640, 340, said, DEMO_BAD, 28, fa_center);
            return;
        }
        var _s = openmpt_get_state(song);
        demo_text(1268, 6, $"{info.type_long}, {info.channels} channels", DEMO_SOFT, 20, fa_right);
        demo_text(1268, 32, $"{round(_s.bpm)} beats a minute, pattern {_s.pattern}, row {_s.row}", DEMO_SOFT, 20, fa_right);

        // the pattern
        var _n = info.channels, _x0 = 62, _w = (DEMO_W - _x0 - 12) / _n, _top = 128, _h = 24, _lines = 17, _mid = 8;
        demo_box(12, _top, DEMO_W - 24, _lines * _h, DEMO_PANEL);
        demo_box(12, _top + _mid * _h, DEMO_W - 24, _h, #31507a);
        var _rows = cells(_s.pattern);
        draw_set_font(fnt_om_mono);
        for (var _i = 0; _i < _lines; _i++)
        {
            var _r = _s.row - _mid + _i;
            if (_r < 0 || _r >= array_length(_rows)) continue;
            var _y = _top + _i * _h, _cells = _rows[_r];
            if (_i != _mid && _r mod _s.rows_per_beat == 0) demo_box(12, _y, DEMO_W - 24, _h, #222c3f);
            var _c = _r mod _s.rows_per_beat == 0 ? DEMO_TEXT : DEMO_SOFT;
            draw_text_transformed_color(20, _y - 1, (_r < 10 ? "0" : "") + string(_r), 0.8, 0.8, 0, _c, _c, _c, _c, 1);
            for (var _k = 0; _k < min(_n, array_length(_cells)); _k++)
            {
                if (_cells[_k] == "") continue;
                var _color = openmpt_get_channel(song, _k).muted ? #4a566e : (_i == _mid ? c_white : demo_color(_k));
                draw_text_transformed_color(_x0 + _k * _w + 6, _y - 1, _cells[_k], 0.8, 0.8, 0, _color, _color, _color, _color, 1);
            }
        }
        // the channels
        for (var _k = 0; _k < _n; _k++)
        {
            var _x = _x0 + _k * _w, _muted = openmpt_get_channel(song, _k).muted;
            if (_k > 0) demo_box(_x, _top, 1, _lines * _h, DEMO_LINE);
            demo_round(_x + 2, 68, _w - 4, 56, _muted ? #1a202c : #27324a, 8);
            demo_text(_x + _w / 2, 70, heads[_k], _muted ? #5b677f : DEMO_TEXT, _n > 8 ? 18 : 22, fa_center);
            demo_box(_x + 10, 102, _w - 20, 12, #10141c);
            if (shown[_k] > 0.005) demo_box(_x + 10, 102, (_w - 20) * min(1, shown[_k]), 12, _muted ? #4a566e : demo_color(_k));
            if (!obj_om_app.autotest && demo_mouse_in(_x, 64, _w, 64))
            {
                if (mouse_check_button_pressed(mb_left)) openmpt_channel_mute(song, _k, !_muted, 0.05);
                if (mouse_check_button_pressed(mb_right))
                {
                    solo = solo == _k ? -1 : _k;
                    openmpt_solo(song, solo < 0 ? undefined : solo);
                }
            }
        }

        // under it: where it is, and the knobs
        var _y = 546;
        demo_text(12, _y, demo_clock(_s.seconds) + " / " + demo_clock(info.duration), DEMO_TEXT, 22);
        var _to = demo_seek(150, _y + 6, 1118, _s.seconds / max(0.001, info.duration));
        if (_to >= 0) player.seek(_to * info.duration);
        if (demo_button(12, 590, 130, 56, player.is_playing() ? "Pause" : "Play", !player.is_playing())) toggle();
        if (demo_button(150, 590, 100, 56, "Stop")) player.stop();
        if (demo_button(12, 654, 115, 56, "< Order")) player.seek_order(max(0, _s.order - 1));
        if (demo_button(135, 654, 115, 56, "Order >")) player.seek_order((_s.order + 1) mod max(1, info.orders));
        if (info.subsongs > 1 && demo_button(258, 590, 110, 120, "Song\n" + string(subsong + 1) + " of " + string(info.subsongs), false, 22))
        {
            subsong = (subsong + 1) mod info.subsongs;
            player.select_subsong(subsong);
            info = openmpt_get_info(song);
        }
        var _x1 = 400;
        var _v = demo_slider("volume", _x1, 588, 270, "Volume", volume, 0, 1.5);
        if (_v != volume) { volume = _v; player.gain = _v; }
        _v = demo_slider("tempo", _x1, 654, 270, "Tempo", tempo, 0.5, 2);
        if (_v != tempo) { tempo = _v; openmpt_set_option(song, OpenMPTOption.Tempo, _v); }
        _v = demo_slider("pitch", _x1 + 310, 588, 270, "Pitch", pitch, 0.5, 2);
        if (_v != pitch) { pitch = _v; openmpt_set_option(song, OpenMPTOption.Pitch, _v); }
        _v = demo_slider("width", _x1 + 310, 654, 270, "Stereo width", width, 0, 2);
        if (_v != width) { width = _v; openmpt_set_option(song, OpenMPTOption.StereoWidth, _v); }
        demo_text(1268, 592, "Tap a channel's name: mute.\nRight mouse button: solo.", DEMO_SOFT, 18, fa_right);
        demo_text(1268, 660, $"Waiting in the queue: {round(player.waiting * 1000)} ms\nGaps so far: {player.gaps}", DEMO_SOFT, 18, fa_right);
    };
    static clean = function()
    {
        if (player != undefined) player.destroy();
        player = undefined;
        buffer_delete(levels);
    };
    open(_which);
}
/// The bar of the song: the share that was touched now, or -1
function demo_seek(_x, _y, _w, _share)
{
    demo_round(_x, _y + 4, _w, 14, DEMO_LINE, 8);
    demo_round(_x, _y + 4, max(12, _w * clamp(_share, 0, 1)), 14, DEMO_HOT, 8);
    if (obj_om_app.autotest || !mouse_check_button_pressed(mb_left) || !demo_mouse_in(_x, _y - 10, _w, 42)) return -1;
    return clamp((device_mouse_x_to_gui(0) - _x) / _w, 0, 0.999);
}

// ------------------------------------------------------------------------------------------------ the action scene

/// A small shooter that can't be lost. How much is going on decides which channels of the song are heard
/// @param {Bool} _fight starts with the boss (for the autotest's pictures)
function DemoActionPage(_fight) constructor
{
    title = "Action scene";
    song = openmpt_load("openmpt_demo/rising_action.it");
    player = new OpenMPTPlayer(song, { loops: -1, gain: 0.9 });
    level = 0;             // 0 to 4: the layers
    heat = 0;              // what the level follows
    ship_x = 640; ship_tilt = 0;
    enemies = []; shots = []; sparks = []; gems = []; stars = [];
    points = 0;
    time = 0; wave = 0;
    pulse = 0;             // 1 on each beat, then down to 0
    boss = undefined;
    fighting = false;      // the song is in its fight part
    where = "";
    for (var _i = 0; _i < 70; _i++) array_push(stars, [random(DEMO_W), random(DEMO_H), random_range(30, 160)]);
    openmpt_layers(song, DEMO_LAYERS, 0, 0);

    /// The song says when: the ship fires on its rows, the world pulses on its beats
    static heard = function(_event)
    {
        switch (_event.type)
        {
            case OpenMPTEventType.Row:
                if (_event.row mod (level >= 3 ? 1 : 2) == 0 && array_length(enemies) + (boss != undefined) > 0) fire();
                break;
            case OpenMPTEventType.Beat: pulse = 1; break;
            case OpenMPTEventType.Pattern:
                where = openmpt_get_name(song, OpenMPTName.Pattern, _event.pattern);
                fighting = _event.order >= 4;
                break;
        }
    };
    static fire = function()
    {
        array_push(shots, [ship_x - 14, 590, 0], [ship_x + 14, 590, 0]);
    };
    static burst = function(_x, _y, _color, _many)
    {
        for (var _i = 0; _i < _many; _i++)
        {
            var _a = random(360), _v = random_range(60, 320);
            array_push(sparks, [_x, _y, lengthdir_x(_v, _a), lengthdir_y(_v, _a), _color, random_range(0.3, 0.8)]);
        }
    };
    static add_enemies = function(_many)
    {
        for (var _i = 0; _i < _many; _i++) array_push(enemies, { x: random_range(80, 1000), y: random_range(-160, -30), hits: 2, swing: random(6), kind: irandom(2) });
    };
    static call_boss = function()
    {
        if (boss != undefined) return;
        boss = { x: 540, y: -120, hits: 90, flash: 0 };
        openmpt_jump(song, 4, 0, OpenMPTWhen.Measure); // the fight part of the song, with the next measure: no break in the sound
    };
    static end_boss = function()
    {
        burst(boss.x, boss.y, DEMO_HOT, 120);
        boss = undefined;
        points += 50;
        openmpt_jump(song, 0, 0, OpenMPTWhen.Measure);
        for (var _i = 0; _i < 8; _i++) array_push(gems, [random_range(200, 900), random_range(60, 260), 0]);
    };
    static step = function(_dt)
    {
        time += _dt;
        pulse = max(0, pulse - _dt * 4);
        // waves: calm, then more and more, then the boss, and again
        if (time > wave * 5 + 4)
        {
            wave++;
            var _in = wave mod 8;
            if (_in == 7) call_boss();
            else if (boss == undefined) add_enemies(1 + _in * 2);
        }
        var _to = obj_om_app.autotest || !(mouse_check_button(mb_left) || os_type == os_windows || os_type == os_macosx || os_type == os_linux)
            ? target_x() : clamp(device_mouse_x_to_gui(0), 40, 1040);
        ship_tilt = lerp(ship_tilt, clamp((_to - ship_x) / 200, -1, 1), 1 - exp(-_dt * 10));
        ship_x = lerp(ship_x, _to, 1 - exp(-_dt * 9));
        for (var _i = 0; _i < array_length(stars); _i++)
        {
            stars[_i][1] += stars[_i][2] * _dt * (1 + level * 0.8);
            if (stars[_i][1] > DEMO_H) { stars[_i][1] = 0; stars[_i][0] = random(DEMO_W); }
        }
        if (boss != undefined)
        {
            boss.y = min(220, boss.y + 120 * _dt);
            boss.x = 540 + sin(time * 0.9) * 300;
            boss.flash = max(0, boss.flash - _dt * 8);
        }
        for (var _i = array_length(shots) - 1; _i >= 0; _i--)
        {
            var _s = shots[_i];
            _s[1] -= 900 * _dt;
            var _gone = _s[1] < 40;
            for (var _k = array_length(enemies) - 1; _k >= 0 && !_gone; _k--)
            {
                var _e = enemies[_k];
                if (point_distance(_s[0], _s[1], _e.x, _e.y) > 34) continue;
                _gone = true;
                _e.hits--;
                if (_e.hits > 0) continue;
                burst(_e.x, _e.y, demo_color(_e.kind * 3 + 1), 14);
                if (irandom(2) == 0) array_push(gems, [_e.x, _e.y, 0]);
                array_delete(enemies, _k, 1);
                points++;
            }
            if (!_gone && boss != undefined && point_distance(_s[0], _s[1], boss.x, boss.y) < 90)
            {
                _gone = true;
                boss.flash = 1;
                boss.hits--;
                if (boss.hits <= 0) end_boss();
            }
            if (_gone) array_delete(shots, _i, 1);
        }
        for (var _i = array_length(enemies) - 1; _i >= 0; _i--)
        {
            var _e = enemies[_i];
            _e.y += (46 + level * 10) * _dt;
            _e.x += sin(time * 2 + _e.swing) * 60 * _dt;
            if (_e.y > 640) array_delete(enemies, _i, 1); // it flies away: nobody loses here
        }
        for (var _i = array_length(gems) - 1; _i >= 0; _i--)
        {
            var _g = gems[_i];
            _g[2] += _dt;
            _g[1] += 190 * _dt;
            if (point_distance(_g[0], _g[1], ship_x, 610) < 60)
            {
                // a note of the song's own instrument, from the scale of the song: it always fits
                static _scale = [69, 72, 74, 76, 79, 81, 84];
                openmpt_note_play(song, 3, _scale[points mod 7] + 12, 0.9, clamp((ship_x - 540) / 500, -1, 1));
                points++;
                burst(_g[0], _g[1], DEMO_HOT, 8);
                array_delete(gems, _i, 1);
            } else if (_g[1] > 740) array_delete(gems, _i, 1);
        }
        for (var _i = array_length(sparks) - 1; _i >= 0; _i--)
        {
            var _p = sparks[_i];
            _p[0] += _p[2] * _dt;
            _p[1] += _p[3] * _dt;
            _p[5] -= _dt;
            if (_p[5] <= 0) array_delete(sparks, _i, 1);
        }
        // the music follows: up at once with the next beat, down slowly
        var _heat = boss != undefined ? 4 : min(4, array_length(enemies) * 0.55);
        heat = _heat > heat ? _heat : max(_heat, heat - _dt * 0.45);
        if (round(heat) != level)
        {
            var _up = round(heat) > level;
            level = round(heat);
            openmpt_layers(song, DEMO_LAYERS, level, _up ? 0.3 : 2.5, _up ? OpenMPTWhen.Beat : OpenMPTWhen.Now);
        }
    };
    /// Where the ship goes by itself
    static target_x = function()
    {
        if (boss != undefined) return clamp(boss.x, 60, 1020);
        var _best = undefined, _low = -100;
        for (var _i = 0; _i < array_length(enemies); _i++) if (enemies[_i].y > _low) { _low = enemies[_i].y; _best = enemies[_i]; }
        return _best == undefined ? 540 : _best.x;
    };
    static draw = function()
    {
        var _sky = merge_color(#121a33, #3a1430, level / 4);
        draw_rectangle_color(0, 64, 1080, DEMO_H, _sky, _sky, merge_color(_sky, #304a80, 0.6), merge_color(_sky, #304a80, 0.6), false);
        for (var _i = 0; _i < array_length(stars); _i++) demo_box(stars[_i][0] * 0.84, max(64, stars[_i][1]), 2, 2 + stars[_i][2] * 0.02 * (1 + level), merge_color(#56648a, c_white, pulse * 0.6));
        for (var _i = 0; _i < array_length(gems); _i++)
        {
            var _r = 11 + 3 * sin(gems[_i][2] * 8);
            demo_dot(gems[_i][0], gems[_i][1], _r, DEMO_HOT);
            demo_dot(gems[_i][0], gems[_i][1], _r * 0.5, #fff3d0);
        }
        for (var _i = 0; _i < array_length(shots); _i++) if (shots[_i][1] > 66) demo_round(shots[_i][0] - 3, shots[_i][1], 6, 22, #9fe8ff, 6);
        for (var _i = 0; _i < array_length(enemies); _i++)
        {
            var _e = enemies[_i], _c = demo_color(_e.kind * 3 + 1), _r = 24 + pulse * 5;
            if (_e.y < 60) continue;
            demo_triangle(_e.x - _r - 12, _e.y - 12, _e.x - 8, _e.y - 8, _e.x - 8, _e.y + 12, _c, _c, _c);
            demo_triangle(_e.x + _r + 12, _e.y - 12, _e.x + 8, _e.y - 8, _e.x + 8, _e.y + 12, _c, _c, _c);
            demo_dot(_e.x, _e.y, _r * 0.8, merge_color(_c, c_black, 0.25));
            demo_dot(_e.x - 7, _e.y + 3, 5, c_white);
            demo_dot(_e.x + 7, _e.y + 3, 5, c_white);
            demo_dot(_e.x - 7, _e.y + 5, 2, c_black);
            demo_dot(_e.x + 7, _e.y + 5, 2, c_black);
        }
        if (boss != undefined)
        {
            var _c = merge_color(#d0433f, c_white, boss.flash), _r = 84 + pulse * 10;
            for (var _a = 0; _a < 360; _a += 45)
            {
                var _b = _a + time * 50;
                demo_triangle(boss.x + lengthdir_x(_r + 34, _b), boss.y + lengthdir_y(_r + 34, _b), boss.x + lengthdir_x(_r - 6, _b - 14), boss.y + lengthdir_y(_r - 6, _b - 14),
                    boss.x + lengthdir_x(_r - 6, _b + 14), boss.y + lengthdir_y(_r - 6, _b + 14), #ffb454, _c, _c);
            }
            demo_dot(boss.x, boss.y, _r, _c);
            demo_dot(boss.x, boss.y, _r * 0.78, merge_color(_c, c_black, 0.3));
            for (var _k = -1; _k <= 1; _k += 2)
            {
                demo_dot(boss.x + _k * 28, boss.y - 8, 17, c_white);
                demo_dot(boss.x + _k * 28 + clamp((ship_x - boss.x) / 40, -6, 6), boss.y - 2, 8, c_black);
            }
            demo_round(340, 72, 400, 14, #2a1020, 8);
            demo_round(340, 72, max(8, 400 * boss.hits / 90), 14, #ff6a5a, 8);
        }
        for (var _i = 0; _i < array_length(sparks); _i++) demo_dot(sparks[_i][0], sparks[_i][1], 1 + sparks[_i][5] * 7, sparks[_i][4]);
        var _t = ship_tilt * 14;
        demo_triangle(ship_x - 40, 626 + _t, ship_x, 570, ship_x, 620, #3d8fd0, #9fe0ff, #3d8fd0);
        demo_triangle(ship_x + 40, 626 - _t, ship_x, 570, ship_x, 620, #2a6fae, #9fe0ff, #2a6fae);
        demo_triangle(ship_x - 9, 620, ship_x + 9, 620, ship_x - ship_tilt * 10, 646 + pulse * 20, #ffd27a, #ffd27a, #ff7a3a);
        demo_dot(ship_x, 600, 8, #e8fbff);
        demo_text(24, 76, string(points), c_white, 40);

        // the layers
        demo_box(1080, 64, 200, DEMO_H - 64, DEMO_BACK);
        demo_text(1180, 72, "The song now", DEMO_SOFT, 20, fa_center);
        demo_text(1180, 98, where, fighting ? DEMO_BAD : DEMO_TEXT, 24, fa_center);
        var _names = ["Pads", "Bass", "Beat", "Arpeggio", "Melody"], _layers = DEMO_LAYERS;
        for (var _i = 0; _i < 5; _i++)
        {
            var _y = 440 - _i * 74, _on = _i <= level, _loud = 0;
            for (var _k = 0; _k < array_length(_layers[_i]); _k++) _loud = max(_loud, openmpt_channel_level(song, openmpt_find_name(song, OpenMPTName.Channel, _layers[_i][_k])));
            demo_round(1096, _y, 168, 62, _on ? #2c4a66 : DEMO_PANEL);
            demo_text(1110, _y + 5, _names[_i], _on ? c_white : #5b677f, 24);
            demo_box(1110, _y + 42, 140, 8, #10141c);
            if (_loud > 0.005) demo_box(1110, _y + 42, 140 * min(1, _loud), 8, demo_color(_i * 2));
        }
        if (demo_button(1096, 520, 168, 56, "More action")) add_enemies(5);
        if (demo_button(1096, 584, 168, 56, boss == undefined ? "Call the boss" : "Boss!", boss != undefined)) call_boss();
        demo_text(1180, 654, "The ship fires on\nthe song's rows", DEMO_SOFT, 18, fa_center);
    };
    static clean = function() { player.destroy(); };
    openmpt_on_event(song, method(self, heard), OpenMPTEventMask.Row | OpenMPTEventMask.Beat | OpenMPTEventMask.Pattern);
    player.play();
    if (_fight) call_boss();
    if (obj_om_app.autotest && !_fight) add_enemies(7);
}

// ------------------------------------------------------------------------------------------------ the instruments

function DemoKeysPage() constructor
{
    title = "Play the instruments";
    song = openmpt_load("openmpt_demo/rising_action.it");
    info = openmpt_get_info(song);
    player = new OpenMPTPlayer(song, { loops: -1, ahead: 0.1 });
    instrument = 3;
    live = true;             // into the song, or as a sound of its own
    music = true;
    down = array_create(25, 0);   // the note that each key holds
    glow = array_create(25, 0);
    sounds = {};             // "instrument_note" -> OpenMPTSound
    letters = "ZSXDCVGBHNJMQ2W3ER5T6Y7UI";
    names = [];
    for (var _i = 1; _i <= info.instruments; _i++) array_push(names, openmpt_get_name(song, OpenMPTName.Instrument, _i));
    openmpt_layers(song, DEMO_LAYERS, 2, 0);
    player.play();

    static black = function(_key) { return (1 << (_key mod 12)) & 1354; };  // C#, D#, F#, G#, A#
    /// The box of a key: [x, y, width, height]
    static place = function(_key)
    {
        static _white = [0, 0.65, 1, 1.75, 2, 3, 3.6, 4, 4.7, 5, 5.8, 6];
        var _w = 82, _x = 24 + (_white[_key mod 12] + (_key div 12) * 7) * _w;
        return black(_key) != 0 ? [_x, 330, _w * 0.62, 200] : [_x, 330, _w - 4, 330];
    };
    static key_at = function(_x, _y)
    {
        for (var _round = 0; _round < 2; _round++)
            for (var _k = 0; _k < 25; _k++)
            {
                if ((black(_k) != 0) != (_round == 0)) continue;
                var _p = place(_k);
                if (point_in_rectangle(_x, _y, _p[0], _p[1], _p[0] + _p[2], _p[1] + _p[3])) return _k;
            }
        return -1;
    };
    static press = function(_key)
    {
        var _note = 60 + _key;
        glow[_key] = 1;
        if (live)
        {
            down[_key] = openmpt_note_play(song, instrument, _note, 0.9);
            return;
        }
        var _name = $"{instrument}_{_note}";
        if (!variable_struct_exists(sounds, _name)) sounds[$ _name] = openmpt_note_sound(song, instrument, _note, 0.4, 0.9);
        if (sounds[$ _name] != undefined) audio_play_sound(sounds[$ _name].sound, 10, false);
        down[_key] = -1;
    };
    static step = function(_dt)
    {
        var _held = array_create(25, false);
        if (!obj_om_app.autotest) for (var _d = 0; _d < 5; _d++)
        {
            if (!device_mouse_check_button(_d, mb_left)) continue;
            var _k = key_at(device_mouse_x_to_gui(_d), device_mouse_y_to_gui(_d));
            if (_k >= 0) _held[_k] = true;
        }
        for (var _k = 0; _k < 25; _k++)
        {
            if (keyboard_check(string_ord_at(letters, _k + 1))) _held[_k] = true;
            if (obj_om_app.autotest && (obj_om_app.frames div 20) mod 3 == 0 && (_k == 0 || _k == 4 || _k == 7 || _k == 13)) _held[_k] = true;
            if (_held[_k] && down[_k] == 0) press(_k);
            if (!_held[_k] && down[_k] != 0)
            {
                if (down[_k] > 0) openmpt_note_off(song, down[_k]);
                down[_k] = 0;
            }
            glow[_k] = _held[_k] ? 1 : max(0, glow[_k] - _dt * 4);
        }
        if (!player.is_playing()) player.play(); // the notes sound in the song: it has to run
    };
    static draw = function()
    {
        demo_text(24, 74, "The instrument", DEMO_SOFT, 20);
        for (var _i = 0; _i < array_length(names); _i++) if (demo_button(24 + _i * 176, 104, 168, 56, names[_i], instrument == _i + 1, 22)) instrument = _i + 1;
        if (demo_button(24, 180, 344, 56, "Into the song", live)) live = true;
        if (demo_button(376, 180, 344, 56, "As a sound of its own", !live)) live = false;
        if (demo_button(904, 180, 344, 56, music ? "The music plays" : "The music is silent", music))
        {
            music = !music;
            openmpt_channel_mute(song, -1, !music, 0.3);
        }
        demo_text(24, 250, live ? $"It sounds after the {round(player.waiting * 1000)} ms that wait in the queue, and can be bent, faded and let go."
            : "GameMaker plays it at once. It is made when its key is touched for the first time.", DEMO_SOFT, 22);
        demo_text(24, 282, "Touch the keys, with several fingers too, or press Z S X D C ... and Q 2 W 3 E ...", DEMO_SOFT, 22);
        for (var _round = 0; _round < 2; _round++)
            for (var _k = 0; _k < 25; _k++)
            {
                var _b = black(_k) != 0;
                if (_b != (_round == 1)) continue;
                var _p = place(_k);
                demo_round(_p[0], _p[1], _p[2], _p[3], merge_color(_b ? #202838 : #f0f3f8, demo_color(instrument * 2), glow[_k] * 0.85), 10);
                if (!_b) demo_text(_p[0] + _p[2] / 2, _p[1] + _p[3] - 40, openmpt_note_name(60 + _k), #5b677f, 20, fa_center);
            }
    };
    static clean = function()
    {
        var _all = variable_struct_get_names(sounds);
        for (var _i = 0; _i < array_length(_all); _i++) if (sounds[$ _all[_i]] != undefined) sounds[$ _all[_i]].destroy();
        player.destroy();
    };
}

// ------------------------------------------------------------------------------------------------ the tests

function DemoTestsPage() constructor
{
    title = "Self-test";
    om_start();
    static step = function(_dt) { om_step(); };
    static draw = function()
    {
        var _t = global.om_state, _n = array_length(_t.lines), _most = 24;
        demo_text(24, 70, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? DEMO_GOOD : DEMO_BAD, 28);
        for (var _i = max(0, _n - _most); _i < _n; _i++) demo_text(24, 112 + (_i - max(0, _n - _most)) * 24, _t.lines[_i], DEMO_TEXT, 19);
    };
    static clean = function() { om_stop(); };
}

// ------------------------------------------------------------------------------------------------ for measuring (tools/measure)

/// 10 times the same click twice: as a GameMaker sound, and as a note in the song: the time between them is what the queue costs.
/// Then a steady tone, 2 seconds at 60 frames a second and 3 at 15, again and again: as a plain GameMaker sound, to know how good
/// the machine itself is, then from players that fill their queue in pieces of different length. The recording shows every gap
function DemoDelayPage() constructor
{
    title = "Measuring the delay";
    song = openmpt_load("openmpt_test/tone.it");
    player = new OpenMPTPlayer(song, { loops: -1, gain: 0.5 });
    click = openmpt_note_sound(song, 5, 60, 0.1);
    plain = openmpt_load("openmpt_test/tone.it");
    openmpt_solo(plain, 2);
    tone = openmpt_song_sound(plain);
    openmpt_channel_mute(song, -1, true);
    player.play();
    started = undefined;
    next = 0;
    pieces = [-1, 0, 0.05, 0.1];
    part = -1;
    began = 0;
    slow = false;
    playing = -1;
    frames = 0;
    told = "";

    static step = function(_dt)
    {
        if (openmpt_get_state(song).heard < 4800) return; // browsers: before the first press
        started ??= current_time;
        var _t = (current_time - started) / 1000;
        frames++;
        if (next < 10)
        {
            if (_t > 1 + 2 * next)
            {
                next++;
                told += $" {round(player.waiting * 1000)}";
                audio_play_sound(click.sound, 10, false, 0.5);
                openmpt_note_play(song, 5, 60, 1);
                if (next == 10) show_debug_message($"GOM: frames of {round(_t * 1000 / frames)} ms, waiting at the clicks:{told}");
            }
            return;
        }
        if (_t < 21.5) return;
        var _at = _t - 21.5 - 6 * max(part, 0);
        if (part < 0 || _at > 6)
        {
            part++;
            if (part >= array_length(pieces))
            {
                show_debug_message($"GOM: delay page done, rate {openmpt_preferred_rate()}");
                obj_om_app.measuring = false;
                part = -1;
                started = infinity;
                if (os_browser == browser_not_a_browser && os_type != os_ios) game_end();
                return;
            }
            player.stop();
            if (part == 0) playing = audio_play_sound(tone.sound, 10, false, 0.5);
            else
            {
                player.gaps = 0;
                player.__piece = pieces[part];
                openmpt_solo(song, 2);
                player.play();
            }
            began = current_time;
            return;
        }
        if (_at > 2 && _at < 5 && !slow)
        {
            slow = true;
            game_set_speed(15, gamespeed_fps);
        }
        if (_at > 5 && slow)
        {
            slow = false;
            game_set_speed(60, gamespeed_fps);
            if (part == 0) audio_stop_sound(playing);
            if (part == 0) show_debug_message("GOM: tone 0: a plain sound");
            else show_debug_message($"GOM: tone {part}: pieces of {pieces[part]} s, {player.gaps} gaps known, waiting {player.waiting}");
            player.stop();
        }
    };
    static draw = function() { demo_text(640, 340, $"{next} clicks, part {part}", DEMO_TEXT, 30, fa_center); };
    static clean = function()
    {
        click.destroy();
        tone.destroy();
        openmpt_free(plain);
        player.destroy();
    };
}
