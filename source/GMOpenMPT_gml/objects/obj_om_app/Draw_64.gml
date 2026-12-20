draw_clear(DEMO_BACK);
if (page != undefined)
{
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 26, "GMOpenMPT", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 124, "Tracker music for GameMaker: whole songs in a few kilobytes, and every channel in your hands", DEMO_SOFT, 26, fa_center);
var _cards = [
    ["player", "Player", "The pattern as it plays,\nthe level of each channel, and mutes"],
    ["action", "Action scene", "One song whose channels come in\nas the action grows"],
    ["keys", "Play the instruments", "The song's instruments under your fingers"],
    ["tests", "Self-test", "Measures pitch, time, silence and gaps"]];
var _go = "";
for (var _i = 0; _i < 4; _i++)
{
    var _x = 100 + (_i mod 2) * 550, _y = 200 + (_i div 2) * 220;
    var _over = demo_mouse_in(_x, _y, 530, 196);
    demo_round(_x, _y, 530, 196, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 24, 8, 148, demo_color(_i * 2), 6);
    demo_text(_x + 34, _y + 26, _cards[_i][1], c_white, 40);
    demo_text(_x + 34, _y + 92, _cards[_i][2], DEMO_SOFT, 24);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = openmpt_is_ready();
demo_text(DEMO_W / 2, 660, _ready ? $"GMOpenMPT {openmpt_get_version()} with libopenmpt {openmpt_library_version()}. The music was written for this demo." : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
