/// @desc The page, and the autotest
if (os_browser != browser_not_a_browser && (page_w != browser_width || page_h != browser_height))
{
    // as large as the page allows
    page_w = browser_width;
    page_h = browser_height;
    var _scale = min(page_w / DEMO_W, page_h / DEMO_H);
    window_set_size(floor(DEMO_W * _scale), floor(DEMO_H * _scale));
    window_center();
}
if (!openmpt_is_ready()) exit; // browsers: for a moment after the start
if (measuring && page == undefined) open_page("delay");
if (page != undefined) page.step(min(delta_time / 1000000, 0.1));
if (!autotest)
{
    if (page != undefined && keyboard_check_pressed(vk_escape)) open_page("menu");
    exit;
}

// the autotest: each page for a while, and a picture of it
frames++;
if (turn < 0)
{
    if (frames < 30) exit; // let the window appear
    turn = 0;
    frames = 0;
    open_page(order[0]);
    exit;
}
if (order[turn] == "tests" && !global.om_state.done)
{
    frames = 0;
    exit;
}
var _wait = order[turn] == "action" ? 260 : (order[turn] == "fight" ? 420 : (order[turn] == "menu" || order[turn] == "tests" ? 10 : 250));
if (frames == _wait) shot = order[turn];
if (frames < _wait + (os_browser == browser_not_a_browser ? 3 : 90)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
turn++;
if (turn < array_length(order))
{
    open_page(order[turn]);
    exit;
}
var _t = global.om_state;
var _result = _t.failed == 0 && _t.passed > 200 ? "PASS" : "FAIL";
var _text = $"GMOpenMPT {openmpt_get_version()}, libopenmpt {openmpt_library_version()}, on os {os_type}, browser {os_browser}\n";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
_text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
show_debug_message($"GOM: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
open_page("menu");
autotest = false;
if (os_browser == browser_not_a_browser)
{
    var _f = file_text_open_write("gmopenmpt_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    if (os_type == os_android) open_page("player"); // the emulator's script takes a picture of it
    else if (os_type != os_ios) game_end(); // an iPhone app does not end itself: the log is in the file
}
