/// The demo's controller: the menu, one page at a time, and the autotest
page = undefined;
tested = false;
page_w = 0;
page_h = 0;
draw_set_circle_precision(24);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMOPENMPT_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every
// page, then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMOPENMPT_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
// On phones the unattended run is silent, also the player page that stays open after it: everything still plays, at volume 0
if (autotest && (os_type == os_android || os_type == os_ios)) audio_master_gain(0);
// GMOPENMPT_DELAY=1, -delay or ?delay=1: the page that tools/measure records
var _delay = os_browser == browser_not_a_browser && environment_get_variable("GMOPENMPT_DELAY") != "";
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("delay", parameter_string(_i)) > 0) _delay = true;
measuring = _delay;
order = ["tests", "menu", "player", "chip", "action", "fight", "keys"];
turn = -1;
frames = 0;
shot = "";

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "player": page = new DemoPlayerPage(0); break;
        case "chip": page = new DemoPlayerPage(1); break;
        case "action": page = new DemoActionPage(false); break;
        case "fight": page = new DemoActionPage(true); break;
        case "keys": page = new DemoKeysPage(); break;
        case "delay": page = new DemoDelayPage(); break;
        case "tests": page = new DemoTestsPage(); break;
    }
};

if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GOM: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmopenmpt_autotest_log.txt");
        if (variable_global_exists("om_state")) for (var _i = 0; _i < array_length(global.om_state.lines); _i++) file_text_write_string(_f, global.om_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
